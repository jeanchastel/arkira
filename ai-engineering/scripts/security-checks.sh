#!/usr/bin/env bash
# Product CI security checks.
# Usage: security-checks.sh <secrets|workflows|deps> --base <sha> --mode <pr|full> --repo <path>
#
# pr mode exits 1 with "SECURITY FAIL <check>: <id> <file>" lines when the
# change adds a finding against --base. full mode reports every finding and
# exits 0. Both append a table to $GITHUB_STEP_SUMMARY when it is set. A
# scanner that fails, logs an error, or writes no valid JSON fails the step in
# both modes (exit 2): a tool that cannot run never reads as clean.
#
# Ignores come only from <base>:.arkira/security-ignores.json, a JSON array of
# {"id", "reason", "expires": "YYYY-MM-DD"}. An entry without a reason or past
# its expiry does not count. The base's .gitleaks.toml applies; the
# candidate's .gitleaks.toml, any .gitleaksignore and inline gitleaks:allow
# comments never do.
#   secrets:   id is <file>:<rule>:<line>. pr mode scans the net diff, the
#              lines HEAD adds compared with --base, so a line restored or
#              typed while resolving a merge counts like any other. full mode
#              scans the whole tree at HEAD. No verification; values are
#              redacted and never printed.
#              Known limit: the id has no commit, so an ignored test value
#              later replaced by a real secret on the same line under the same
#              rule stays ignored until the entry expires.
#   workflows: ships separately; exits 0.
#   deps:      ships separately; exits 0.
set -euo pipefail

die() {
  printf 'security-checks: %s\n' "$1" >&2
  exit 2
}
usage='usage: security-checks.sh <secrets|workflows|deps> --base <sha> --mode <pr|full> --repo <path>'

[[ "$#" -ge 1 ]] || die "$usage"
check=$1
shift
base='' mode='' repo=''
while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --base|--mode|--repo)
      [[ "$#" -ge 2 ]] || die "$usage"
      case "$1" in --base) base=$2 ;; --mode) mode=$2 ;; --repo) repo=$2 ;; esac
      shift 2
      ;;
    *) die "$usage" ;;
  esac
done
case "$check" in secrets|workflows|deps) ;; *) die "$usage" ;; esac
[[ "$mode" == pr || "$mode" == full ]] || die "$usage"
[[ -n "$repo" ]] || die "$usage"
cd -- "$repo" || die "cannot enter $repo"
[[ "$base" =~ ^[0-9a-f]{40}$ ]] && git rev-parse -q --verify "$base^{commit}" >/dev/null \
  || die "--base must be a commit in $repo"

case "$check" in
  workflows) printf 'Workflow lint ships separately; not enabled yet.\n'; exit 0 ;;
  deps) printf 'Dependency audit ships separately; not enabled yet.\n'; exit 0 ;;
esac

work="$(mktemp -d)"
trap 'rm -rf -- "$work"' EXIT

# Active ignore ids from the trusted base, one per line.
ignores="$work/ignores"
: > "$ignores"
if git cat-file -e "$base:.arkira/security-ignores.json" 2>/dev/null; then
  git show "$base:.arkira/security-ignores.json" | jq -r --arg today "$(date -u +%F)" '
    if type == "array" then .[] else error("not an array") end
    | select((.id | type) == "string" and (.reason | type) == "string" and .reason != ""
      and (.expires | type) == "string" and (.expires | test("^[0-9]{4}-[0-9]{2}-[0-9]{2}$"))
      and .expires >= $today)
    | .id' > "$ignores" 2>/dev/null \
    || { printf 'security-checks: .arkira/security-ignores.json at the base is not valid; no ignores apply\n' >&2; : > "$ignores"; }
fi

# Findings, one per line: id, rule, file, line, column, tab separated.
findings="$work/findings"
: > "$findings"

scan_secrets() {
  local config="$work/gitleaks.toml" report="$work/gitleaks.json" objects scratch parent=() args
  if git cat-file -e "$base:.gitleaks.toml" 2>/dev/null; then
    git show "$base:.gitleaks.toml" > "$config"
  else
    printf '[extend]\nuseDefault = true\n' > "$config"
  fi
  # gitleaks also reads <source>/.gitleaksignore and ./.gitleaksignore, so the
  # source is the git directory, which no commit can write to, and the ignore
  # path is an empty file. Ignores apply afterwards, from the base only.
  : > "$work/no-gitleaksignore"
  # One scratch commit holds the tree at HEAD, with --base as its parent in pr
  # mode and no parent in full mode, so gitleaks sees exactly one diff: the
  # net diff, or the whole tree. Scratch objects go to $work; the repository
  # is only read.
  objects="$(git rev-parse --path-format=absolute --git-path objects)"
  export GIT_ALTERNATE_OBJECT_DIRECTORIES="$objects" GIT_OBJECT_DIRECTORY="$work/objects"
  mkdir "$work/objects"
  [[ "$mode" == full ]] || parent=(-p "$base")
  scratch="$(git -c user.name=security-checks -c user.email=security-checks@example.invalid \
    commit-tree --no-gpg-sign "${parent[@]}" -m scan 'HEAD^{tree}')" || die 'could not build the scan commit'
  args=(git --no-banner --no-color --log-level error --redact --ignore-gitleaks-allow --config "$config"
    --gitleaks-ignore-path "$work/no-gitleaksignore"
    --report-format json --report-path "$report" --exit-code 0 "--log-opts=--max-count=1 $scratch")
  # gitleaks logs a git read failure and still writes [] and exits 0. At error
  # level every log line is an error, so any output fails the step.
  if ! gitleaks "${args[@]}" "$(git rev-parse --absolute-git-dir)" > "$work/gitleaks.log" 2>&1 \
    || [[ -s "$work/gitleaks.log" ]]; then
    cat "$work/gitleaks.log" >&2
    die 'gitleaks failed or logged an error'
  fi
  jq -e 'type == "array"' "$report" >/dev/null 2>&1 || die 'gitleaks wrote no valid JSON report'
  jq -r '.[] | [.File + ":" + .RuleID + ":" + (.StartLine | tostring),
      .RuleID, .File, (.StartLine | tostring), (.StartColumn | tostring)] | @tsv' "$report" \
    | sort -u > "$findings" || die 'could not read the gitleaks report'
}

scan_secrets
title='Secret scan'

failed=0 total=0 rows=''
while IFS=$'\t' read -r id rule file line column; do
  [[ -n "$id" ]] || continue
  total=$((total + 1))
  if grep -Fxq -- "$id" "$ignores"; then
    result=ignored
  elif [[ "$mode" == pr ]]; then
    result=fail
    failed=$((failed + 1))
    printf 'SECURITY FAIL %s: %s %s\n' "$check" "$id" "$file"
  else
    result=reported
    printf 'SECURITY REPORT %s: %s %s\n' "$check" "$id" "$file"
  fi
  rows+="| $rule | ${file//|/\\|} | $line | $column | \`${id//|/\\|}\` | $result |"$'\n'
done < "$findings"

if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
  {
    printf '### %s (%s mode)\n\n' "$title" "$mode"
    if [[ "$total" -eq 0 ]]; then
      printf 'No findings.\n\n'
    else
      printf '%s findings, %s failing.\n\n' "$total" "$failed"
      printf '| Rule | File | Line | Column | Ignore id | Result |\n|---|---|---|---|---|---|\n%s\n' "$rows"
    fi
  } >> "$GITHUB_STEP_SUMMARY"
fi
printf '%s: %s findings, %s failing (%s mode).\n' "$title" "$total" "$failed" "$mode"
[[ "$failed" -eq 0 ]]
