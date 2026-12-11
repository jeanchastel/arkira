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
# pr mode exits 1 when the net diff from --base adds or edits such a line and
# prints it as "ROLE TEXT FAIL <file>:<line>: <text>"; existing lines report as
# "role text: ..." and pass. full mode reports every line and exits 0.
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
  added=''
  if [[ "$mode" == pr ]]; then
    # With -U0 every new-side line of a hunk is an added or edited line.
    added="$(git diff --no-color --no-ext-diff --no-textconv -U0 "$base" HEAD -- "$file" | perl -ne '
      next unless /^@@ -\S+ \+(\d+)(?:,(\d+))? @@/;
      my ($start, $count) = ($1, defined $2 ? $2 : 1);
      print "$_\n" for $start .. $start + $count - 1;')"
  fi
  git show "HEAD:$file" | ADDED="$added" FILE="$file" perl -ne '
    BEGIN { %added = map { $_ => 1 } split " ", $ENV{ADDED} }
    if (/^<!-- ARKIRA:MANAGED START\b/) { $in = 1; next }
    if (/^<!-- ARKIRA:MANAGED END\b/) { $in = 0; next }
    next if $in;
    next unless /\b(?:planner|executor|verifier|implementation|implementer|reviewer)\b/i
      && /\b(?:claude|codex|opus|sonnet|fable|haiku|gpt|gemini)\b/i;
    s/\r?\n\z//;
    if ($added{$.}) { print "ROLE TEXT FAIL $ENV{FILE}:$.: $_\n"; $failed = 1 }
    else { print "role text: $ENV{FILE}:$.: $_\n" }
    END { exit($failed ? 1 : 0) }' || failed=1
done < <(git ls-tree -r -z --name-only HEAD)

if [[ "$failed" -eq 1 ]]; then
  printf 'role-text-check: roles and models come from the harness; remove the added lines above\n' >&2
  exit 1
fi
