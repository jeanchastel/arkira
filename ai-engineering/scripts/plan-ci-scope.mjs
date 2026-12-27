#!/usr/bin/env node
// Decides which CI groups (standards repo) or lanes (product repos) a change
// needs, from the path map in ci-scope-map.json. Anything in doubt selects the
// full set: a push to main, the full-ci label, a risky or unknown path, an
// empty change set, a malformed override, and any error. A pull request runs
// the full set too, unless every changed path is documentation.
//
// forced is false only when the changed paths or the contract chose the plan.
// A push to main, the full-ci label, an empty change set, and any error set it
// true; product CI then runs the full browser suite instead of the basic one.
//
// usage: plan-ci-scope.mjs --kind standards|product --base <sha> --head <sha>
//          --event pull_request|push --ref <ref> [--labels a,b]
//          [--contract <file>] [--github-output <file>]
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const MAP_FILE = fileURLToPath(new URL('./ci-scope-map.json', import.meta.url));

// matchesGlob never lets a wildcard match a leading dot. Hiding the dot in
// both the path and the glob makes `docs/**` match `docs/.x/a.md` while
// `**/.env*` still matches `.env.example`.
const undot = (value) => value.replace(/(^|\/)\./g, '$1․');
const matches = (file, globs) => globs.some((glob) => path.matchesGlob(undot(file), undot(glob)));

// consumed-markdown is not here: checks and agents read it.
const DOCUMENTATION_CLASSES = new Set(['release', 'release-readme', 'readme', 'release-notes', 'docs', 'markdown']);

// The one validator for a CI contract's scope: product-ci-contract.mjs rejects
// the contract with this error, and planScope turns it into a full run. An
// absent scope is empty; null or any other malformed value throws.
export function readOverride(override, names) {
  if (override === undefined) return { rules: [], alwaysFull: false };
  const bad = (why) => { throw new Error(`malformed scope override: ${why}`); };
  if (!override || typeof override !== 'object' || Array.isArray(override)) bad('it is not an object');
  for (const key of Object.keys(override)) if (key !== 'rules' && key !== 'always_full') bad(`unknown key ${key}`);
  if (Object.hasOwn(override, 'always_full') && typeof override.always_full !== 'boolean') bad('always_full is not a boolean');
  const rules = Object.hasOwn(override, 'rules') ? override.rules : [];
  if (!Array.isArray(rules)) bad('rules is not a list');
  for (const rule of rules) {
    if (!rule || typeof rule !== 'object' || Array.isArray(rule) ||
        Object.keys(rule).some((key) => key !== 'globs' && key !== 'lanes')) {
      bad('a rule has keys other than globs and lanes');
    }
    if (!Array.isArray(rule.globs) || rule.globs.length === 0 || !rule.globs.every((g) => typeof g === 'string' && g)) {
      bad('a rule needs a non-empty globs list');
    }
    if (!Array.isArray(rule.lanes) || rule.lanes.length === 0 || !rule.lanes.every((lane) => names.includes(lane))) {
      bad(`a rule needs lanes from ${names.join(', ')}`);
    }
  }
  return { rules, alwaysFull: override.always_full === true };
}

// Version-only classes come first: a version-only change there is release
// bookkeeping. Any other change to the same file classifies like any path, so
// the release JSON files must also be risky.
function classify({ path: file, versionOnly }, spec, key, rules) {
  const bookkeeping = spec.classes.find((c) => c.versionOnly && matches(file, c.globs));
  if (bookkeeping && versionOnly === true) return { name: bookkeeping.name, needs: bookkeeping[key] };
  if (matches(file, spec.risky)) return { name: 'risky' };
  const known = spec.classes.find((c) => !c.versionOnly && matches(file, c.globs));
  const added = rules.filter((rule) => matches(file, rule.globs)).flatMap((rule) => rule.lanes);
  if (!known && added.length === 0) return { name: 'unknown' };
  return { name: known ? known.name : 'override', needs: [...(known ? known[key] : []), ...added] };
}

export function planScope({ kind, changes, event, ref, labels = [], map, override }) {
  let names = [];
  const full = (reason, paths = [], forced = true) => ({ full: true, forced, reason, selected: [...names], skipped: [], paths });
  try {
    const key = kind === 'product' ? 'lanes' : 'groups';
    const spec = map?.[kind];
    if (!spec || !Array.isArray(spec[key]) || !Array.isArray(spec.risky) || !Array.isArray(spec.classes)) {
      throw new Error(`the map has no valid ${kind} section`);
    }
    names = spec[key];
    for (const c of spec.classes) {
      if (!Array.isArray(c[key]) || !c[key].every((name) => names.includes(name))) {
        throw new Error(`map class ${c.name} names an unknown ${key === 'lanes' ? 'lane' : 'group'}`);
      }
    }
    const { rules, alwaysFull } = readOverride(override, names);
    if (event !== 'pull_request' && event !== 'push') throw new Error(`unsupported event ${event}`);
    if (event === 'push' && ref === 'refs/heads/main') return full('push to main runs everything');
    if (labels.includes('full-ci')) return full('the full-ci label forces a full run');
    if (alwaysFull) return full('the CI contract sets scope.always_full', [], false);
    if (changes instanceof Error) throw changes;
    if (!Array.isArray(changes) || changes.length === 0) return full('no changed paths found');

    const paths = [];
    const needed = new Set();
    let pathReason = '';
    for (const change of changes) {
      const match = classify(change, spec, key, rules);
      paths.push({ path: change.path, class: match.name });
      if (match.needs) match.needs.forEach((name) => needed.add(name));
      else if (!pathReason) pathReason = `${match.name} path ${change.path} forces a full run`;
    }
    if (pathReason) return full(pathReason, paths, false);
    const code = paths.find((p) => !DOCUMENTATION_CLASSES.has(p.class));
    if (event === 'pull_request' && code) {
      return full(`a pull request runs everything: ${code.class} path ${code.path} is not documentation`, paths, false);
    }
    return {
      full: false,
      forced: false,
      reason: `scoped by ${paths.length} changed path(s)`,
      selected: names.filter((name) => needed.has(name)),
      skipped: names.filter((name) => !needed.has(name)).map((name) => ({ name, reason: 'no changed path needs it' })),
      paths,
    };
  } catch (error) {
    return full(`planner error: ${error.message}`);
  }
}

const git = (...args) => execFileSync('git', args, { encoding: 'utf8', maxBuffer: 64 * 1024 * 1024 });

// Each release file may change only the value of its one release field.
// Blanking that value where the key exists, on both sides, and comparing
// catches any other change: a copy of the key elsewhere, or an added or
// removed release key.
const blankJson = (blank) => (text) => {
  const value = JSON.parse(text);
  blank(value);
  return JSON.stringify(value);
};
const blankKey = (object, key) => {
  if (object && Object.hasOwn(object, key)) object[key] = '';
};
const RELEASE_FIELDS = {
  'README.md': (text) => text.replace(/plugin-v\d+\.\d+\.\d+/, 'plugin-v'),
  '.claude-plugin/plugin.json': blankJson((json) => blankKey(json, 'version')),
  '.codex-plugin/plugin.json': blankJson((json) => blankKey(json, 'version')),
  '.arkira/config.json': blankJson((json) => blankKey(json, 'standards_version')),
  '.claude-plugin/marketplace.json': blankJson((json) => {
    blankKey(json, 'version');
    for (const entry of json.plugins) if (entry?.name === 'arkira') blankKey(entry, 'version');
  }),
};

function versionOnly(from, to, file) {
  const blank = RELEASE_FIELDS[file];
  if (!blank) return false;
  try {
    return blank(git('show', `${from}:${file}`)) === blank(git('show', `${to}:${file}`));
  } catch {
    return false;
  }
}

// A pull request compares against the merge base. A push must extend its
// before SHA; a new branch (all zeros) or a force push throws, and planScope
// turns the error into the full set.
function collectChanges({ base, head, event }) {
  if (!base || /^0+$/.test(base)) throw new Error('no base commit (new branch or missing before SHA)');
  let from = base;
  if (event === 'push') {
    try {
      git('merge-base', '--is-ancestor', base, head);
    } catch {
      throw new Error(`push base ${base} is not an ancestor of ${head} (force push)`);
    }
  } else {
    from = git('merge-base', base, head).trim();
  }
  const fields = git('diff', '--name-status', '-M', '-z', from, head).split('\0');
  const changes = [];
  for (let i = 0; i < fields.length - 1;) {
    const status = fields[i++];
    const letter = status[0];
    const files = letter === 'R' || letter === 'C' ? [fields[i++], fields[i++]] : [fields[i++]];
    for (const file of files) {
      changes.push({ path: file, status: letter, versionOnly: letter === 'M' && versionOnly(from, head, file) });
    }
  }
  return changes;
}

function main(argv) {
  const args = {};
  for (let i = 0; i < argv.length; i += 2) {
    if (!argv[i].startsWith('--') || argv[i + 1] === undefined) throw new Error(`bad argument ${argv[i]}`);
    args[argv[i].slice(2)] = argv[i + 1];
  }
  const labels = (args.labels ?? '').split(',').map((label) => label.trim()).filter(Boolean);
  const map = JSON.parse(fs.readFileSync(MAP_FILE, 'utf8'));
  const override = args.contract ? JSON.parse(fs.readFileSync(args.contract, 'utf8')).scope : undefined;
  const mainPush = args.event === 'push' && args.ref === 'refs/heads/main';
  let changes = [];
  try {
    if (!mainPush) changes = collectChanges(args);
  } catch (error) {
    changes = error;
  }
  return planScope({ kind: args.kind, changes, event: args.event, ref: args.ref, labels, map, override });
}

if (process.argv[1] && fs.realpathSync(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const argv = process.argv.slice(2);
  let plan;
  try {
    plan = main(argv);
  } catch (error) {
    plan = { full: true, forced: true, reason: `planner error: ${error.message}`, selected: [], skipped: [], paths: [] };
  }
  const outputIndex = argv.indexOf('--github-output');
  if (outputIndex !== -1 && argv[outputIndex + 1]) {
    const reason = plan.reason.replace(/[\r\n]+/g, ' ');
    fs.appendFileSync(argv[outputIndex + 1], `full=${plan.full}\nselected=${plan.selected.join(' ')}\nreason=${reason}\n`);
  }
  process.stdout.write(`${JSON.stringify(plan, null, 2)}\n`);
}
