#!/usr/bin/env bash
# Block a bare vercel, supabase, clerk, or manifest tools command in a repository that has
# .arkira/client.json, so the command runs through `arkira client exec` with the client account.
# This prevents mistakes; it is not a boundary against a hostile agent.
set -uo pipefail

IFS= read -r -d '' payload || true
case "$payload" in
  *vercel*|*supabase*|*clerk*|*\\u*) ;;
  *)
    # A tools command can carry any name, so look for a manifest above the cwd before parsing.
    cwd_pattern='"cwd"[[:space:]]*:[[:space:]]*"(/[^"\\]*)"'
    [[ "$payload" =~ $cwd_pattern ]] || exit 0
    dir="${BASH_REMATCH[1]}"
    until [ -f "$dir/.arkira/client.json" ]; do
      [ -n "$dir" ] || exit 0
      dir="${dir%/*}"
    done
    ;;
esac
command -v node >/dev/null 2>&1 || exit 0

printf '%s' "$payload" | node -e '
const { execFileSync } = require("node:child_process");
const { readFileSync } = require("node:fs");
const { basename, join } = require("node:path");

const PROVIDER_CLIS = ["vercel", "supabase", "clerk"];
const PREFIX_WORDS = new Set(["rtk", "command", "env", "exec", "time", "nohup"]);
const PACKAGE_RUNNERS = new Set(["npx", "bunx", "pnpm", "yarn"]);
const RUNNER_SUBCOMMANDS = new Set(["exec", "dlx"]);
const ASSIGNMENT = /^[A-Za-z_][A-Za-z0-9_]*=/;

function skipFlags(words, start) {
  let index = start;
  while (words[index]?.startsWith("-")) index += 1;
  return index;
}

// The guarded name of one shell segment, after prefixes and assignments. After npx, bunx, pnpm or
// yarn, with or without exec or dlx, it is the next word that is not a flag, so `pnpm vercel`
// reads as vercel, the same rule as client.mjs.
function commandName(segment) {
  const words = segment.replace(/["\x27\\]/g, "").split(/\s+/).filter(Boolean);
  let index = 0;
  while (index < words.length && (ASSIGNMENT.test(words[index]) || PREFIX_WORDS.has(words[index]))) index += 1;
  if (PACKAGE_RUNNERS.has(basename(words[index] ?? ""))) {
    index = skipFlags(words, index + 1);
    if (RUNNER_SUBCOMMANDS.has(words[index])) index = skipFlags(words, index + 1);
  }
  return basename(words[index] ?? "").replace(/(?<=.)@.*$/, "");
}

const SINGLE_QUOTE = "\x27";
const SEPARATOR = /[;&|\n()`]/;
const SUBSTITUTION = /[()`]/;

// Split on shell separators outside quotes. Single quotes hide every separator. Double quotes
// hide all but "(", ")" and the backtick, which can still start a command substitution.
function segments(command) {
  const parts = [];
  let current = "";
  let quote = "";
  for (let position = 0; position < command.length; position += 1) {
    const char = command[position];
    const splits = quote === "" ? SEPARATOR.test(char) : quote === "\"" && SUBSTITUTION.test(char);
    if (splits) {
      parts.push(current);
      current = "";
      continue;
    }
    if (char === "\\" && quote !== SINGLE_QUOTE) {
      current += char + (command[position + 1] ?? "");
      position += 1;
      continue;
    }
    if (quote === "" && (char === SINGLE_QUOTE || char === "\"")) quote = char;
    else if (char === quote) quote = "";
    current += char;
  }
  return [...parts, current];
}

function block(reason) {
  process.stdout.write(JSON.stringify({ decision: "block", reason }));
}

let input = "";
process.stdin.on("data", (chunk) => { input += chunk; }).on("end", () => {
  let payload;
  try { payload = JSON.parse(input); } catch { return; } // malformed payloads pass, as in every hook
  const command = payload?.tool_input?.command;
  if (payload?.tool_name !== "Bash" || typeof command !== "string" || !payload.cwd) return;
  let root;
  let text;
  try {
    root = execFileSync("git", ["-C", payload.cwd, "rev-parse", "--show-toplevel"], { encoding: "utf8", stdio: ["ignore", "pipe", "ignore"] }).trim();
    text = readFileSync(join(root, ".arkira", "client.json"), "utf8");
  } catch { return; } // no Git repository or no manifest: not a client repository
  let manifest;
  try { manifest = JSON.parse(text); } catch { manifest = undefined; } // a broken manifest still guards the three CLIs, below
  const guarded = new Set([...PROVIDER_CLIS, ...Object.keys(manifest?.tools ?? {})]);
  const name = segments(command).map(commandName).find((word) => guarded.has(word));
  if (name === undefined) return;
  // Name only the command: its arguments can hold a token.
  if (manifest === undefined) {
    block(`This repository has a client manifest that does not parse, so ${name} has no client account. Please repair .arkira/client.json, then run ${name} through arkira client exec.`);
    return;
  }
  block(`This repository uses client accounts (.arkira/client.json). Run ${name} through the client wrapper: arkira client exec ${root} -- ${name} <args>`);
});
'
exit 0
