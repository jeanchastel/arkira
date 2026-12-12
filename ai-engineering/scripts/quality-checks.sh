#!/usr/bin/env bash
# Code quality check, report only. The rules are in
# governance/code-quality-standard.md.
# Usage: quality-checks.sh --base <sha> --repo <path> [--biome <path>]
#
# Reads only the code files the change adds or edits against --base (the diff
# <base>...HEAD) and prints one line per finding on an added line:
# "QUALITY <rule>: <path>:<line> <detail>".
#   <biome rule>: Biome, run with quality-biome.json beside this script, over
#                 copies of the changed .ts .tsx .js .jsx .mjs .cjs files. The
#                 copies sit outside the repository, so a product biome.json or
#                 ESLint config never applies. A finding counts when its line
#                 is an added line.
#                 shortcut: the concise reporter gives a start line only, and
#                 a function finding sits on the function's first line, so an
#                 edit deep inside a long function does not report that
#                 function; upgrade if the report shows it matters.
#   file-length:  a changed code file is over 300 lines.
# Skips node_modules/, dist/, build/, *.generated.*, supabase/migrations/,
# and *.d.ts. Renamed-only and deleted files are not read. --biome defaults to
# biome on PATH. A base that is empty or not in the repository, or a biome that
# is missing or fails, prints "QUALITY note: <reason>". Appends a table to
# $GITHUB_STEP_SUMMARY when it is set. Exits 0 always, 2 on a usage error.
set -uo pipefail
export LC_ALL=C

usage='usage: quality-checks.sh --base <sha> --repo <path> [--biome <path>]'
die() { printf 'quality-checks: %s\n' "$1" >&2; exit 2; }
base='' repo='' biome=biome have_base=0
while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --base) [[ "$#" -ge 2 ]] || die "$usage"; base=$2; have_base=1; shift 2 ;;
    --repo) [[ "$#" -ge 2 ]] || die "$usage"; repo=$2; shift 2 ;;
    --biome) [[ "$#" -ge 2 ]] || die "$usage"; biome=$2; shift 2 ;;
    *) die "$usage" ;;
  esac
done
[[ "$have_base" -eq 1 && -n "$repo" ]] || die "$usage"
[[ -d "$repo" ]] || die "--repo $repo is not a directory"
config="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)/quality-biome.json"
max_lines=300

findings=0 rows='' notes=''
report() {
  printf 'QUALITY %s: %s:%s %s\n' "$1" "$2" "$3" "$4"
  rows+="| $1 | ${2//|/\\|}:$3 | ${4//|/\\|} |"$'\n'
  findings=$((findings + 1))
}
note() { printf 'QUALITY note: %s\n' "$1"; notes+="$1"$'\n'; }
gitr() { git -C "$repo" --literal-pathspecs -c core.quotePath=false "$@"; }

is_code() {
  case "/$1" in
    */node_modules/*|*/dist/*|*/build/*|*.generated.*|*/supabase/migrations/*|*.d.ts) return 1 ;;
    *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs) return 0 ;;
  esac
  return 1
}

# Lines "<path>\t<first>\t<last>" for each added hunk. Renames pair with their
# source, so a renamed-only file has no hunk.
added_ranges() {
  gitr diff -U0 --no-color -M "$base...HEAD" | awk '
    /^\+\+\+ / { path = substr($0, 5); sub(/\t$/, "", path); path = (path ~ /^b\//) ? substr(path, 3) : ""; next }
    /^@@/ && path != "" {
      split($3, a, ","); first = substr(a[1], 2) + 0; count = (2 in a) ? a[2] + 0 : 1
      if (count > 0) print path "\t" first "\t" (first + count - 1)
    }'
}

# Biome over copies of the files, keeping findings on an added line. The
# concise reporter prints "<sign> <path>:<line>:<col>: lint/<group>/<rule>:
# <message>" per finding, then a summary footer.
run_biome() {
  local work=$1 ranges=$2 out rc
  shift 2
  if ! command -v -- "$biome" >/dev/null 2>&1; then
    note "biome unavailable ($biome), lint rules skipped"
    return
  fi
  cp -- "$config" "$work/src/biome.json"
  out="$(cd -- "$work/src" && "$biome" lint --config-path "$work/src" --reporter=concise \
    --max-diagnostics=200 "$@" 2>&1)"
  rc=$?
  if [[ "$rc" -gt 1 ]] || { [[ "$rc" -ne 0 ]] && ! grep -q ': lint/' <<<"$out"; }; then
    note "biome failed (exit $rc) $(head -n 1 <<<"$out")"
    return
  fi
  while IFS=$'\t' read -r rule path line detail; do
    report "$rule" "$path" "$line" "$detail"
  done < <(printf '%s\n' "$out" | awk -F'\t' -v root="$work/src/" '
    FNR == NR { lo[$1] = lo[$1] " " $2; hi[$1] = hi[$1] " " $3; next }
    {
      cut = index($0, ": lint/")
      if (cut == 0) next
      head = substr($0, 1, cut - 1); tail = substr($0, cut + 7)
      if (!sub(/^[^ ]+ /, "", head) || !match(head, /:[0-9]+:[0-9]+$/)) next
      file = substr(head, 1, RSTART - 1); pos = substr(head, RSTART + 1)
      line = substr(pos, 1, index(pos, ":") - 1) + 0
      sub(/^\.\//, "", file); if (index(file, root) == 1) file = substr(file, length(root) + 1)
      sep = index(tail, ": "); if (sep == 0) next
      rule = substr(tail, 1, sep - 1); sub(/.*\//, "", rule); msg = substr(tail, sep + 2)
      if (!(file in lo)) next
      split(lo[file], l, " "); m = split(hi[file], h, " ")
      for (i = 1; i <= m; i++) if (line >= l[i] + 0 && line <= h[i] + 0) { print rule "\t" file "\t" line "\t" msg; break }
    }' "$ranges" -)
}

if [[ -z "$base" ]] || ! gitr rev-parse -q --verify "$base^{commit}" >/dev/null 2>&1 \
  || ! gitr merge-base "$base" HEAD >/dev/null 2>&1; then
  note "base unavailable (${base:-empty}), checks skipped"
else
  work="$(mktemp -d)"
  trap 'rm -rf -- "$work"' EXIT
  mkdir -p "$work/src"
  added_ranges > "$work/ranges"
  # Added or modified files, plus renamed files with added lines, so a change
  # that only deletes lines still gets the file-length check.
  files=()
  while IFS= read -r path; do
    [[ -f "$repo/$path" ]] && is_code "$path" || continue
    mkdir -p "$work/src/$(dirname -- "$path")"
    cp -- "$repo/$path" "$work/src/$path"
    files+=("$path")
  done < <({ gitr diff --name-only --no-color --diff-filter=AM -M "$base...HEAD"; cut -f1 "$work/ranges"; } \
    | awk '!seen[$0]++')
  for path in "${files[@]+"${files[@]}"}"; do
    count="$(awk 'END { print NR }' "$repo/$path")"
    [[ "$count" -le "$max_lines" ]] || report file-length "$path" 1 "$count lines, limit $max_lines"
  done
  [[ "${#files[@]}" -eq 0 ]] || run_biome "$work" "$work/ranges" "${files[@]}"
fi

if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
  {
    printf '### Quality check (report only)\n\n'
    [[ -z "$notes" ]] || printf '%s\n' "$notes"
    if [[ "$findings" -eq 0 ]]; then
      printf 'No findings.\n\n'
    else
      printf '%s findings. See governance/code-quality-standard.md.\n\n' "$findings"
      printf '| Rule | Location | Detail |\n|---|---|---|\n%s\n' "$rows"
    fi
  } >> "$GITHUB_STEP_SUMMARY"
fi
printf 'Quality check: %s findings (report only).\n' "$findings"
exit 0
