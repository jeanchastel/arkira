// Classifies one Supabase migration for automatic production delivery
// (docs/specs/2026-12-27-migration-delivery-design.md). The class decides what applies
// to production without approval, so the classifier fails closed: a statement it does
// not recognize, or text it cannot scan, is held.

const NEUTRAL = 'neutral';
const RANK = { [NEUTRAL]: -1, additive: 0, 'after-release': 1, held: 2 };
const REASON_LIMIT = 120;
const MARKER = '-- arkira: after-release';
const EMPTY = { class: 'additive', reason: 'no schema change' };

const IDENTIFIER_CHAR = /[A-Za-z0-9_$]/;
const SIMPLE_IDENTIFIER = /^[a-z_][a-z0-9_$]*$/;
const DOLLAR_TAG = /\$(?:[A-Za-z_][A-Za-z0-9_]*)?\$/y;

// Patterns read the code view of a statement: lowercase, single spaces, no space around
// "(" or ",", every string literal as '', simple quoted names unquoted, other quoted
// names as "?", which no name pattern accepts.
const NAME = String.raw`(?:[a-z_][a-z0-9_$]*\.)?[a-z_][a-z0-9_$]*`;
const COLUMN = String.raw`[a-z_][a-z0-9_$]*`;
// A type word is never a constraint keyword, and never a serial type, whose default
// calls nextval and rewrites the table.
const TYPE_WORD = String.raw`(?!(?:default|not|null|collate|constraint|references|unique|primary|check|generated|smallserial|serial|bigserial|serial2|serial4|serial8)\b)[a-z_][a-z0-9_.]*`;
const TYPE = String.raw`${TYPE_WORD}(?: ${TYPE_WORD})*(?:\(\d+(?:,\d+)*\))?(?:\[\])*`;
const LITERAL = String.raw`(?:''|-?\d+(?:\.\d+)?|true|false|null)(?:::${TYPE})?`;

// IF NOT EXISTS is not a new table: on a live table the create does nothing, and row
// level security in the same file would block its reads. It matches no rule and is held.
const CREATE_TABLE = new RegExp(String.raw`^create table (${NAME})\(`);
const ENABLE_RLS = new RegExp(String.raw`^alter table (?:if exists )?(?:only )?(${NAME}) enable row level security$`);
const ALTER_TABLE = new RegExp(String.raw`^alter table (?:if exists )?(?:only )?${NAME} (.+)$`);
const ADD_COLUMN = new RegExp(String.raw`^add column (?:if not exists )?${COLUMN} ${TYPE}((?: not null| null| default ${LITERAL})*)$`);
const DROP_COLUMN = new RegExp(String.raw`^drop column (?:if exists )?${COLUMN}$`);

const STATEMENT_RULES = [
  [/^(?:begin|commit)$/, NEUTRAL],
  [/^set (?:local )?(?:statement_timeout|lock_timeout|search_path) ?(?:=|to )/, NEUTRAL],
  [new RegExp(String.raw`^create index (?!concurrently\b)(?:if not exists )?(?:${NAME} )?on (?:only )?${NAME}(?: using [a-z_]+)?\(`), 'additive'],
  [new RegExp(String.raw`^alter type ${NAME} add value (?:if not exists )?''(?: (?:before|after) '')?$`), 'additive'],
  [/^comment on .+ is (?:''|null)$/, 'additive'],
  [new RegExp(String.raw`^drop (?:table|index|type) (?:if exists )?${NAME}(?:,${NAME})*$`), 'after-release'],
];

/** Splits SQL into statements, comments removed and quoted text kept. Throws on an unterminated quote or comment. */
export function splitStatements(sql) {
  return scan(sql).statements.map((statement) => statement.text);
}

/** Returns the most restrictive class of the migration and the statement that decided it. */
export function classifyMigration(sql) {
  let scanned;
  try {
    scanned = scan(sql);
  } catch (error) {
    return { class: 'held', reason: error.message };
  }
  const tables = collectTables(scanned.statements);
  let deciding = null;
  for (const statement of scanned.statements) {
    const kind = classifyStatement(statement.code, tables);
    if (RANK[kind] > RANK[deciding?.kind ?? NEUTRAL]) deciding = { kind, text: statement.text };
  }
  if (!deciding) return EMPTY;
  const kind = deciding.kind === 'held' && scanned.marker ? 'after-release' : deciding.kind;
  return { class: kind, reason: deciding.text.replace(/\s+/g, ' ').slice(0, REASON_LIMIT) };
}

function classifyStatement(code, { created, secured }) {
  const table = createdTable(code);
  if (table) return secured.has(table) ? 'additive' : 'held';
  const rls = ENABLE_RLS.exec(code);
  // Row level security on an existing table without policies blocks every read.
  if (rls) return created.has(qualify(rls[1])) ? 'additive' : 'held';
  const alter = ALTER_TABLE.exec(code);
  if (alter) return mostRestrictive(splitTopLevel(alter[1]).map(classifyAction));
  return STATEMENT_RULES.find(([pattern]) => pattern.test(code))?.[1] ?? 'held';
}

function classifyAction(action) {
  const add = ADD_COLUMN.exec(action);
  if (add) return add[1].includes('not null') && !add[1].includes('default') ? 'held' : 'additive';
  return DROP_COLUMN.test(action) ? 'after-release' : 'held';
}

function mostRestrictive(kinds) {
  return kinds.reduce((worst, kind) => (RANK[kind] > RANK[worst] ? kind : worst));
}

function collectTables(statements) {
  const created = new Set();
  const secured = new Set();
  for (const { code } of statements) {
    const table = createdTable(code);
    if (table) created.add(table);
    const rls = ENABLE_RLS.exec(code);
    if (rls) secured.add(qualify(rls[1]));
  }
  return { created, secured };
}

// A column list that closes at the end of the statement rules out AS, INHERITS,
// PARTITION OF, PARTITION BY and storage options.
function createdTable(code) {
  const match = CREATE_TABLE.exec(code);
  return match && closesAtEnd(code, match[0].length - 1) ? qualify(match[1]) : null;
}

function closesAtEnd(code, open) {
  let depth = 0;
  for (let at = open; at < code.length; at++) {
    if (code[at] === '(') depth++;
    if (code[at] === ')') depth--;
    if (depth === 0) return at === code.length - 1;
  }
  return false;
}

function qualify(name) {
  return name.includes('.') ? name : `public.${name}`;
}

function splitTopLevel(code) {
  const parts = [''];
  let depth = 0;
  for (const char of code) {
    if (char === '(') depth++;
    if (char === ')') depth--;
    if (char === ',' && depth === 0) parts.push('');
    else parts[parts.length - 1] += char;
  }
  return parts;
}

// Walks the SQL once. Each statement keeps its text (comments removed, quotes kept) and
// a code view in which quoted text can no longer look like a keyword or a ";".
function scan(sql) {
  const statements = [];
  let marker = false;
  let text = '';
  let code = '';
  const close = () => {
    if (text.trim()) statements.push({ text: text.trim(), code: codeView(code) });
    text = '';
    code = '';
  };
  for (let at = 0; at < sql.length;) {
    const token = readToken(sql, at);
    if (token.kind === 'semicolon') close();
    if (token.kind === 'comment' && token.raw.trim() === MARKER) marker = true;
    text += token.text;
    code += token.code;
    at = token.end;
  }
  close();
  return { statements, marker };
}

function codeView(code) {
  return code.replace(/\s+/g, ' ').replace(/ ?\( ?/g, '(').replace(/ \)/g, ')')
    .replace(/ ?, ?/g, ',').trim().toLowerCase();
}

function readToken(sql, at) {
  const char = sql[at];
  const next = sql[at + 1];
  if (char === ';') return { kind: 'semicolon', end: at + 1, text: '', code: '' };
  if (char === '-' && next === '-') return lineComment(sql, at);
  if (char === '/' && next === '*') return blockComment(sql, at);
  if (char === "'") return stringLiteral(sql, at);
  if (char === '"') return quotedIdentifier(sql, at);
  const dollar = char === '$' && !IDENTIFIER_CHAR.test(sql[at - 1] ?? '') ? dollarQuoted(sql, at) : null;
  return dollar ?? { kind: 'text', end: at + 1, text: char, code: char };
}

function lineComment(sql, at) {
  const newline = sql.indexOf('\n', at);
  const end = newline === -1 ? sql.length : newline;
  return { kind: 'comment', end, raw: sql.slice(at, end), text: ' ', code: ' ' };
}

// PostgreSQL block comments nest.
function blockComment(sql, at) {
  let depth = 0;
  for (let index = at; index < sql.length - 1; index++) {
    if (sql.startsWith('/*', index)) {
      depth++;
      index++;
    } else if (sql.startsWith('*/', index)) {
      depth--;
      index++;
      if (depth === 0) return { kind: 'comment', end: index + 1, raw: '', text: ' ', code: ' ' };
    }
  }
  throw new Error('unterminated block comment');
}

// An E'...' string also ends a backslash escape.
function stringLiteral(sql, at) {
  const backslash = /[eE]/.test(sql[at - 1] ?? '') && !IDENTIFIER_CHAR.test(sql[at - 2] ?? '');
  for (let index = at + 1; index < sql.length; index++) {
    if (backslash && sql[index] === '\\') index++;
    else if (sql[index] === "'" && sql[index + 1] === "'") index++;
    else if (sql[index] === "'") return { kind: 'text', end: index + 1, text: sql.slice(at, index + 1), code: "''" };
  }
  throw new Error('unterminated quoted string');
}

function quotedIdentifier(sql, at) {
  for (let index = at + 1; index < sql.length; index++) {
    if (sql[index] === '"' && sql[index + 1] === '"') index++;
    else if (sql[index] === '"') {
      const raw = sql.slice(at, index + 1);
      const name = raw.slice(1, -1);
      return { kind: 'text', end: index + 1, text: raw, code: SIMPLE_IDENTIFIER.test(name) ? name : '"?"' };
    }
  }
  throw new Error('unterminated quoted identifier');
}

function dollarQuoted(sql, at) {
  DOLLAR_TAG.lastIndex = at;
  const tag = DOLLAR_TAG.exec(sql)?.[0];
  if (!tag) return null;
  const closing = sql.indexOf(tag, at + tag.length);
  if (closing === -1) throw new Error('unterminated dollar-quoted text');
  const end = closing + tag.length;
  return { kind: 'text', end, text: sql.slice(at, end), code: "''" };
}
