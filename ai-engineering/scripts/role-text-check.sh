#!/usr/bin/env bash
# Role-text check. Roles and models come from the harness, so repository
# instructions should not assign them.
# Usage: role-text-check.sh --base <sha> --mode <pr|full>, from the repository root.
#
# Lists each line of AGENTS.md, CLAUDE.md and CODEX.md, at any depth in HEAD,
# that has a role word (Planner, Executor, Verifier, implementation,
# implementer, reviewer) and a model word (Claude, Codex, Opus, Sonnet, Fable,
# Haiku, GPT, Gemini), case-insensitive whole words, as migration.mjs matches
# them. Lines inside <!-- ARKIRA:MANAGED START/END --> regions are skipped.
# Each such line prints as "ROLE TEXT FAIL <file>:<line>: <text>" and the check
# exits 1. pr and full modes behave the same; --base and --mode stay for
# callers that pass them.
# Known limit: a pull request can wrap its own line in managed markers.
set -euo pipefail

die() {
  printf 'role-text-check: %s\n' "$1" >&2
  exit 2
}
usage='usage: role-text-check.sh --base <sha> --mode <pr|full>'
base='' mode=''
while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --base) [[ "$#" -ge 2 ]] || die "$usage"; base=$2; shift 2 ;;
    --mode) [[ "$#" -ge 2 ]] || die "$usage"; mode=$2; shift 2 ;;
    *) die "$usage" ;;
  esac
done
[[ "$mode" == pr || "$mode" == full ]] || die "$usage"
[[ "$base" =~ ^[0-9a-f]{40}$ ]] && git rev-parse -q --verify "$base^{commit}" >/dev/null \
  || die '--base must be a commit in this repository'

failed=0
while IFS= read -r -d '' file; do
  case "/$file" in */AGENTS.md|*/CLAUDE.md|*/CODEX.md) ;; *) continue ;; esac
  git show "HEAD:$file" | FILE="$file" perl -ne '
    if (/^<!-- ARKIRA:MANAGED START\b/) { $in = 1; next }
    if (/^<!-- ARKIRA:MANAGED END\b/) { $in = 0; next }
    next if $in;
    next unless /\b(?:planner|executor|verifier|implementation|implementer|reviewer)\b/i
      && /\b(?:claude|codex|opus|sonnet|fable|haiku|gpt|gemini)\b/i;
    s/\r?\n\z//;
    print "ROLE TEXT FAIL $ENV{FILE}:$.: $_\n";
    $failed = 1;
    END { exit($failed ? 1 : 0) }' || failed=1
done < <(git ls-tree -r -z --name-only HEAD)

if [[ "$failed" -eq 1 ]]; then
  printf 'role-text-check: roles and models come from the harness; remove the lines above\n' >&2
  exit 1
fi
