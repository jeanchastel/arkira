#!/usr/bin/env bash
# Naming check, report only. The rules are in governance/naming-standard.md.
# Usage: naming-checks.sh --base <sha> --repo <path>, with optional env PR_TITLE.
#
# Reads only what the change adds against --base (the diff <base>...HEAD) and
# prints one line per finding: "NAMING <rule>: <path> <detail>".
#   severity-number: an added line in a changed file under docs/ whose path
#                    contains audit or backlog writes a severity label with a
#                    bare number ("Severity: 2", "**Severity:** 3").
#   title-bracket:   PR_TITLE starts with "[".
#   file-name:       an added path has a segment that is not lowercase
#                    kebab-case and matches no allowed form: uppercase
#                    convention names, Dockerfile, Makefile, _-led names,
#                    dotfiles, PascalCase .tsx and .jsx components, and the
#                    Next.js and Expo route forms. Renamed paths do not count.
#                    Skips node_modules/, dist/, build/, *.generated.*, and
#                    supabase/migrations/.
#   migration-name:  an added supabase/migrations/*.sql is not
#                    <14-digit timestamp>_snake_case.sql.
# A base that is empty or not in the repository prints "NAMING note: base
# unavailable" and skips the file rules. Appends a table to
# $GITHUB_STEP_SUMMARY when it is set. Exits 0 always, 2 on a usage error.
set -uo pipefail
export LC_ALL=C

usage='usage: naming-checks.sh --base <sha> --repo <path>'
die() { printf 'naming-checks: %s\n' "$1" >&2; exit 2; }
base='' repo='' have_base=0
while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --base) [[ "$#" -ge 2 ]] || die "$usage"; base=$2; have_base=1; shift 2 ;;
    --repo) [[ "$#" -ge 2 ]] || die "$usage"; repo=$2; shift 2 ;;
    *) die "$usage" ;;
  esac
done
[[ "$have_base" -eq 1 && -n "$repo" ]] || die "$usage"
[[ -d "$repo" ]] || die "--repo $repo is not a directory"

findings=0 rows='' notes=''
report() {
  printf 'NAMING %s: %s %s\n' "$1" "$2" "$3"
  rows+="| $1 | ${2//|/\\|} | ${3//|/\\|} |"$'\n'
  findings=$((findings + 1))
}
note() { printf 'NAMING note: %s\n' "$1"; notes+="$1"$'\n'; }
gitr() { git -C "$repo" --literal-pathspecs -c core.quotePath=false "$@"; }

if [[ "${PR_TITLE:-}" == \[* ]]; then
  report title-bracket "pull request title" "starts with a [TAG]: $PR_TITLE"
fi

kebab='^[a-z0-9][a-z0-9.-]*(\+api\.[a-z]+)?$'
upper='^[A-Z][A-Z0-9_]*(\.md)?$'
component='^[A-Z][A-Za-z0-9]*(\.[a-z0-9]+)*\.(tsx|jsx)$'
route='^(\[{1,2}(\.\.\.)?[A-Za-z0-9_-]+\]{1,2}(\.[a-z0-9]+)*|\([a-z0-9-]+\)|@[a-z0-9-]+|\+[a-z0-9-]+(\.[a-z0-9]+)*)$'
migration='^[0-9]{14}_[a-z0-9_]+\.sql$'
severity='[Ss]everity[*]*:[*]*[[:space:]]*[0-9]'

segment_ok() {
  case "$1" in
    .*|_*|Dockerfile|Dockerfile.*|Makefile|Gemfile|Gemfile.lock|Podfile|Podfile.lock) return 0 ;;
  esac
  [[ "$1" =~ $kebab || "$1" =~ $upper || "$1" =~ $component || "$1" =~ $route ]]
}

check_name() {
  local path=$1 seg rest
  case "/$path" in
    */node_modules/*|*/dist/*|*/build/*|*.generated.*) return ;;
    */supabase/migrations/*)
      if [[ "$path" == *.sql && ! "${path##*/}" =~ $migration ]]; then
        report migration-name "$path" "is not <14-digit timestamp>_snake_case.sql"
      fi
      return ;;
  esac
  rest=$path
  while [[ -n "$rest" ]]; do
    seg=${rest%%/*}
    [[ "$rest" == */* ]] && rest=${rest#*/} || rest=''
    if ! segment_ok "$seg"; then
      report file-name "$path" "has \"$seg\", not lowercase kebab-case"
      return
    fi
  done
}

check_severity() {
  local path=$1 lower
  lower="$(printf '%s' "$path" | tr '[:upper:]' '[:lower:]')"
  [[ "$lower" == docs/* && ( "$lower" == *audit* || "$lower" == *backlog* ) ]] || return
  while IFS=$'\t' read -r line text; do
    report severity-number "$path:$line" "$text"
  done < <(gitr diff -U0 --no-color "$base...HEAD" -- "$path" | awk -v re="$severity" '
    /^@@/ { split($3, a, ","); n = substr(a[1], 2) + 0; next }
    /^\+\+\+ / { next }
    /^\+/ { if (substr($0, 2) ~ re) print n "\t" substr($0, 2); n++ }')
}

if [[ -z "$base" ]] || ! gitr rev-parse -q --verify "$base^{commit}" >/dev/null 2>&1 \
  || ! gitr merge-base "$base" HEAD >/dev/null 2>&1; then
  note "base unavailable (${base:-empty}), file checks skipped"
else
  while IFS= read -r -d '' path; do
    check_name "$path"
  done < <(gitr diff --name-only -z -M --diff-filter=A "$base...HEAD")
  while IFS= read -r -d '' path; do
    check_severity "$path"
  done < <(gitr diff --name-only -z -M --diff-filter=ACM "$base...HEAD")
fi

if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
  {
    printf '### Naming check (report only)\n\n'
    [[ -z "$notes" ]] || printf '%s\n' "$notes"
    if [[ "$findings" -eq 0 ]]; then
      printf 'No findings.\n\n'
    else
      printf '%s findings. See governance/naming-standard.md.\n\n' "$findings"
      printf '| Rule | Path | Detail |\n|---|---|---|\n%s\n' "$rows"
    fi
  } >> "$GITHUB_STEP_SUMMARY"
fi
printf 'Naming check: %s findings (report only).\n' "$findings"
exit 0
