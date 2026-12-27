#!/usr/bin/env bash
# Product CI security checks.
# Usage: security-checks.sh <secrets|workflows|deps|rls> --base <sha> --mode <pr|full> --repo <path>
#        [--db-url <url> [--save <file> | --baseline <file>]]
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
#   workflows: id is <file>:<rule>:<route>, the route as zizmor names it, for
#              example jobs.fast.steps[3].run. Files are .github/workflows/*.yml
#              and *.yaml, and ai-engineering/distribution/*.yml in the
#              standards repo. pr mode scans the files the net diff from
#              --base adds or changes, and a scanned file fails on any gating
#              finding in it, new or not: high severity, unpinned-uses or
#              template-injection. unpinned-uses does not gate on the harness's
#              own jeanchastel/arkira/...@stable or @<40-hex> references; every
#              other rule still does. dangerous-triggers does not gate, and
#              reports, on .github/workflows/<name> when that file at HEAD is
#              byte-identical to <name> in ai-engineering/github/workflows/ of
#              the harness this script runs from: the harness's own delivery
#              guard and Dependabot auto-merge. An edited or renamed copy
#              still fails, and every other rule still gates on these files.
#              No file is exempt when that harness is the scanned repo or
#              lies inside it, as in the standards repo's own CI.
#              full mode scans every workflow file.
#              zizmor runs as the auditor persona, offline, with no config
#              file and no inline ignores.
#   deps:      id is the GHSA or OSV advisory ID. Lockfiles are
#              package-lock.json, pnpm-lock.yaml and yarn.lock at the root
#              only; a nested lockfile is not audited. pr mode runs only when
#              a root lockfile differs between --base and HEAD, and scans the
#              root lockfiles at both with osv-scanner, copied with the root
#              package.json into a scratch directory, so no osv-scanner.toml
#              from either commit applies.
#              A finding is new when its advisory, package and resolved
#              version (the commit SHA for a git-pinned package) are in the
#              HEAD scan and not the base scan; a new finding fails when
#              it is high, critical, or malware (a MAL- id or alias, or an OSV
#              malicious-packages record). full mode scans HEAD only.
#   rls:       id is the schema-qualified name. Needs --db-url, the local
#              database the lane migrated. rls-coverage.sql lists the tables
#              with row level security off and the SECURITY DEFINER functions
#              with no search_path setting, in the exposed schemas: public
#              plus the [api] schemas in supabase/config.toml at HEAD, or
#              .api.schemas in config.json or config.jsonc (whole-line //
#              comments dropped), one row per function overload. A
#              supabase/ directory with none of the three files fails the
#              step. Every object reports and an
#              ignored one prints as ignored. --save <file> writes the rows to
#              <file> and reports nothing. --baseline <file> takes rows saved
#              that way, from the base schema: in pr mode a row absent from
#              the baseline fails as "SECURITY FAIL rls: <kind> <name>". Rows
#              compare whole, a function's identity arguments included, so a
#              new or replaced overload of an uncovered function fails too;
#              output and ignore ids stay the name. Without --baseline, or in full
#              mode, the check is report only and exits 0 unless psql fails.
set -euo pipefail

die() {
  printf 'security-checks: %s\n' "$1" >&2
  exit 2
}
usage='usage: security-checks.sh <secrets|workflows|deps|rls> --base <sha> --mode <pr|full> --repo <path> [--db-url <url> [--save <file> | --baseline <file>]]'
scripts="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)" || die 'cannot find the script directory'
rls_sql="$scripts/rls-coverage.sql"
templates="$scripts/../github/workflows"

[[ "$#" -ge 1 ]] || die "$usage"
check=$1
shift
base='' mode='' repo='' db_url='' save='' baseline=''
while [[ "$#" -gt 0 ]]; do
  case "$1" in
    --base|--mode|--repo|--db-url|--save|--baseline)
      [[ "$#" -ge 2 ]] || die "$usage"
      case "$1" in
        --base) base=$2 ;; --mode) mode=$2 ;; --repo) repo=$2 ;; --db-url) db_url=$2 ;;
        --save) save=$2 ;; --baseline) baseline=$2 ;;
      esac
      shift 2
      ;;
    *) die "$usage" ;;
  esac
done
case "$check" in secrets|workflows|deps|rls) ;; *) die "$usage" ;; esac
[[ "$mode" == pr || "$mode" == full ]] || die "$usage"
[[ -n "$repo" ]] || die "$usage"
[[ "$check" != rls || -n "$db_url" ]] || die "$usage"
[[ -z "$save$baseline" || ( "$check" == rls && ( -z "$save" || -z "$baseline" ) ) ]] || die "$usage"
[[ -z "$baseline" || -f "$baseline" ]] || die "--baseline $baseline is not a file"
cd -- "$repo" || die "cannot enter $repo"
# A harness inside the scanned repo is the candidate itself: a change to a
# template and its installed copy together would exempt itself.
harness="$(cd -- "$scripts/../.." && pwd -P)" || die 'cannot find the harness root'
[[ "$harness/" != "$(pwd -P)/"* ]] || templates=''
[[ "$base" =~ ^[0-9a-f]{40}$ ]] && git rev-parse -q --verify "$base^{commit}" >/dev/null \
  || die "--base must be a commit in $repo"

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

# Findings, one per line, tab separated: id, rule, file, line, detail (the
# column for secrets, the severity for workflows), and 1 when it gates a pr.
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
  export GIT_ALTERNATE_OBJECT_DIRECTORIES="$objects${GIT_ALTERNATE_OBJECT_DIRECTORIES:+:$GIT_ALTERNATE_OBJECT_DIRECTORIES}" GIT_OBJECT_DIRECTORY="$work/objects"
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
      .RuleID, .File, (.StartLine | tostring), (.StartColumn | tostring), "1"] | @tsv' "$report" \
    | sort -u > "$findings" || die 'could not read the gitleaks report'
}

scan_workflows() {
  local list="$work/workflows" report="$work/zizmor.json" files=() file template shipped=''
  local paths=(':(glob).github/workflows/*.yml' ':(glob).github/workflows/*.yaml' ':(glob)ai-engineering/distribution/*.yml')
  if [[ "$mode" == pr ]]; then
    git diff --no-renames --name-only --diff-filter=d -z "$base" HEAD -- "${paths[@]}" > "$list" \
      || die 'could not list the changed workflow files'
  else
    git ls-files -z -- "${paths[@]}" > "$list" || die 'could not list the workflow files'
  fi
  while IFS= read -r -d '' file; do files+=("$file"); done < "$list"
  [[ "${#files[@]}" -gt 0 ]] || return 0
  # Harness-shipped workflows, unedited, at the path the harness installs them.
  # The glob yields each template's exact spelling, so a case-only rename on a
  # case-insensitive filesystem does not match.
  for template in ${templates:+"$templates"/*}; do
    file=".github/workflows/${template##*/}"
    if [[ -f "$template" ]] && git show "HEAD:$file" 2>/dev/null | cmp -s - "$template"; then
      shipped+="$file"$'\n'
    fi
  done
  # --persona auditor reports every audit's findings; the gate below decides
  # which fail. --no-exit-codes leaves a non-zero exit for a tool failure
  # only; --strict-collection fails on a file zizmor cannot parse instead of
  # skipping it.
  if ! zizmor --persona auditor --offline --no-config --no-ignores --no-exit-codes --no-progress --strict-collection \
    --format json -- "${files[@]}" > "$report" 2> "$work/zizmor.log"; then
    cat "$work/zizmor.log" >&2
    die 'zizmor failed'
  fi
  jq -e 'type == "array"' "$report" >/dev/null 2>&1 || die 'zizmor wrote no valid JSON report'
  jq -r --arg shipped "$shipped" '.[]
    | ((.locations | map(select(.symbolic.kind == "Primary")) | first) // .locations[0]) as $at
    | $at.symbolic.key.Local.verbatim_path as $file
    | ($at.symbolic.route.route
        | map(if has("Index") then "[\(.Index)]" else ".\(.Key)" end) | join("") | ltrimstr(".")) as $route
    | (.ident == "unpinned-uses"
        and ($at.concrete.feature | gsub("^[\"\\x27 ]+|[\"\\x27 ]+$"; "")
          | test("^jeanchastel/arkira/[^@\\s]+@(stable|[0-9a-f]{40})$"))) as $self
    | ((.determinations.severity == "High" or .ident == "unpinned-uses" or .ident == "template-injection")
        and ($self | not)
        and ((.ident == "dangerous-triggers" and ($shipped | split("\n") | any(. == $file))) | not)) as $gates
    | [$file + ":" + .ident + ":" + $route, .ident, $file,
       ($at.concrete.location.start_point.row + 1 | tostring), .determinations.severity,
       (if $gates then "1" else "0" end)] | @tsv' "$report" \
    | sort > "$findings" || die 'could not read the zizmor report'
}

# The audit reads the root package-lock.json, pnpm-lock.yaml and yarn.lock
# only (operator decision, 2026-12-09). Known limit: a separate app with its
# own nested lockfile is not audited.
lockfiles=(package-lock.json pnpm-lock.yaml yarn.lock)

# materialize <rev> <dir>: writes the root lockfiles at <rev>, and the root
# package.json beside them, into <dir>, and lists the lockfiles in <dir>.list.
materialize() {
  local rev=$1 dir=$2 name
  mkdir "$dir"
  : > "$dir.list"
  for name in "${lockfiles[@]}" package.json; do
    git cat-file -e "$rev:$name" 2>/dev/null || continue
    git show "$rev:$name" > "$dir/$name" || die "could not read $name at $rev"
    [[ "$name" == package.json ]] || printf '%s\n' "$name" >> "$dir.list"
  done
}

# scan_lockfiles <dir>: scans what materialize wrote and writes <dir>.json, an
# array of {id, name, version, severity, malware, lockfile}. version is the
# resolved version: the commit SHA of a git-pinned package, else its version.
scan_lockfiles() {
  local dir=$1 args=() path rc
  while IFS= read -r path; do args+=(--lockfile "$dir/$path"); done < "$dir.list"
  printf '[]\n' > "$dir.json"
  [[ "${#args[@]}" -gt 0 ]] || return 0
  # osv-scanner 2.x exits 1 when it finds a vulnerability; any other non-zero
  # exit is an error. What leaves the runner, to the OSV API: each package's
  # name and version, and for a git-pinned dependency the resolved commit SHA.
  # --no-resolve turns off transitive dependency resolution.
  rc=0
  osv-scanner scan source --format json --no-resolve "${args[@]}" \
    > "$dir.osv" 2> "$work/osv-scanner.log" || rc=$?
  if [[ "$rc" -gt 1 ]] || ! jq -e 'type == "object" and ((.results // []) | type) == "array"' "$dir.osv" >/dev/null 2>&1; then
    cat "$work/osv-scanner.log" >&2
    die "osv-scanner failed (exit $rc) or wrote no valid JSON report"
  fi
  jq --arg dir "$dir/" '[.results[]? | (.source.path // "" | ltrimstr($dir)) as $lock
    | .packages[]? | .package as $p | (.groups // []) as $groups | .vulnerabilities[]?
    | .id as $id
    | ([$groups[] | select(any(.ids[]?; . == $id)) | .max_severity | tonumber?] | max // 0) as $score
    | {id: $id, name: $p.name, version: ($p.commit // $p.version), lockfile: $lock,
       severity: ((.database_specific.severity // "") | ascii_upcase
         | if . != "" then . elif $score >= 9 then "CRITICAL" elif $score >= 7 then "HIGH"
           elif $score >= 4 then "MODERATE" elif $score > 0 then "LOW" else "UNKNOWN" end),
       malware: (any(($id, (.aliases // [])[]); startswith("MAL-"))
         or ((.database_specific // {}) | has("malicious-packages-origins")))}]' "$dir.osv" > "$dir.json" \
    || die 'could not read the osv-scanner report'
}

scan_deps() {
  local rc=0
  if [[ "$mode" == pr ]]; then
    git diff --quiet --no-renames "$base" HEAD -- "${lockfiles[@]}" || rc=$?
    [[ "$rc" -le 1 ]] || die 'could not compare the lockfiles with the base'
    if [[ "$rc" -eq 0 ]]; then
      printf 'Dependency audit skipped: no root lockfile changed since the base.\n'
      exit 0
    fi
  fi
  materialize HEAD "$work/candidate"
  scan_lockfiles "$work/candidate"
  if [[ "$mode" == pr ]]; then
    materialize "$base" "$work/base"
    scan_lockfiles "$work/base"
  else
    printf '[]\n' > "$work/base.json"
  fi
  # A finding is new when its advisory, package and version are absent from
  # the base scan. A new one gates when it is high, critical, or malware.
  jq -r --slurpfile base "$work/base.json" '
    ($base[0] | map([.id, .name, .version])) as $old
    | {LOW: 1, MODERATE: 2, HIGH: 3, CRITICAL: 4} as $rank
    | group_by([.id, .name, .version])[]
    | [.[0].id, .[0].name, .[0].version] as $key
    | (map(.severity) | max_by($rank[.] // 0)) as $severity
    | any(.[]; .malware) as $malware
    | ((($old | any(. == $key)) | not) and ($malware or ($rank[$severity] // 0) >= 3)) as $gates
    | [$key[0], $severity, $key[1] + "@" + $key[2], (map(.lockfile) | unique | join(", ")),
       (if $malware then "yes" else "no" end), (if $gates then "1" else "0" end)] | @tsv' "$work/candidate.json" \
    | sort > "$findings" || die 'could not compare the audit reports'
}

scan_rls() {
  local schemas=public name config='' names
  for name in config.toml config.json config.jsonc; do
    if [[ "$(git cat-file -t "HEAD:supabase/$name" 2>/dev/null)" == blob ]]; then
      config=$name
      break
    fi
  done
  # The [api] schemas array, single or multi-line, from the candidate's config.
  if [[ "$config" == config.toml ]]; then
    while IFS= read -r name; do
      [[ ",$schemas," == *",$name,"* ]] || schemas+=",$name"
    done < <(git show HEAD:supabase/config.toml | awk '
      { sub(/#.*/, "") }
      list { print; if (index($0, "]")) list = 0; next }
      /^[[:space:]]*\[/ { header = $0; gsub(/[[:space:]]/, "", header); api = (header == "[api]"); next }
      api && /^[[:space:]]*schemas[[:space:]]*=/ { sub(/^[^=]*=/, ""); print; if (!index($0, "]")) list = 1 }' \
      | grep -oE "\"[^\"]*\"|'[^']*'" | tr -d "\"'")
  elif [[ -n "$config" ]]; then
    # JSON or JSONC: whole-line // comments are dropped; any other comment
    # makes jq fail, and the step fails rather than scan public only.
    names="$(git show "HEAD:supabase/$config" | sed '/^[[:space:]]*\/\//d' | jq -r '.api.schemas // [] | .[]')" \
      || die "cannot read .api.schemas from supabase/$config at HEAD"
    while IFS= read -r name; do
      [[ -z "$name" || ",$schemas," == *",$name,"* ]] || schemas+=",$name"
    done <<< "$names"
  elif git cat-file -e HEAD:supabase 2>/dev/null; then
    die 'supabase/ has no config.toml, config.json, or config.jsonc at HEAD'
  fi
  if ! psql --no-psqlrc --quiet --no-align --tuples-only --field-separator=$'\t' -v ON_ERROR_STOP=1 \
    -v schemas="$schemas" --dbname "$db_url" --file "$rls_sql" > "$work/psql.out" 2> "$work/psql.log"; then
    cat "$work/psql.log" >&2
    die 'psql failed to run the RLS coverage query'
  fi
  if grep -Evq $'^(table|function)\t[^\t.]+\\.[^\t]+(\t[^\t]*)?$' "$work/psql.out"; then
    die 'psql printed a row that is not <kind> <schema>.<name> [<arguments>]'
  fi
  if [[ -n "$save" ]]; then
    cp -- "$work/psql.out" "$save" || die "could not write $save"
    exit 0
  fi
  # A row gates when there is a baseline and no unmatched baseline row equals
  # it. Without a baseline nothing gates.
  awk -F '\t' -v OFS='\t' -v gate="${baseline:+1}" '
    FILENAME == ARGV[1] { held[$0]++; next }
    {
      g = 0
      if (gate) { if (held[$0] > 0) held[$0]--; else g = 1 }
      schema = $2; sub(/\..*/, "", schema)
      print $2, $1, ($1 == "table" ? "RLS off" : "no search_path"), schema, substr($2, length(schema) + 2), g
    }' "${baseline:-/dev/null}" "$work/psql.out" | sort > "$findings" || die 'could not read the RLS coverage rows'
}

if [[ "$check" == secrets ]]; then
  scan_secrets
  title='Secret scan' columns='Rule | File | Line | Column'
elif [[ "$check" == workflows ]]; then
  scan_workflows
  title='Workflow lint' columns='Rule | File | Line | Severity'
elif [[ "$check" == deps ]]; then
  scan_deps
  title='Dependency audit' columns='Severity | Package | Lockfile | Malware'
else
  scan_rls
  title='RLS coverage' columns='Kind | Problem | Schema | Object'
fi

failed=0 total=0 rows=''
while IFS=$'\t' read -r id rule file line value gates; do
  [[ -n "$id" ]] || continue
  total=$((total + 1))
  if grep -Fxq -- "$id" "$ignores"; then
    result=ignored
    [[ "$check" != rls ]] || printf 'SECURITY IGNORED %s: %s %s\n' "$check" "$id" "$file"
  elif [[ "$mode" == pr && "$gates" == 1 ]]; then
    result=fail
    failed=$((failed + 1))
    if [[ "$check" == rls ]]; then
      printf 'SECURITY FAIL rls: %s %s\n' "$rule" "$id"
    else
      printf 'SECURITY FAIL %s: %s %s\n' "$check" "$id" "$file"
    fi
  else
    result=reported
    printf 'SECURITY REPORT %s: %s %s\n' "$check" "$id" "$file"
  fi
  rows+="| $rule | ${file//|/\\|} | $line | $value | \`${id//|/\\|}\` | $result |"$'\n'
done < "$findings"

if [[ -n "${GITHUB_STEP_SUMMARY:-}" ]]; then
  {
    printf '### %s (%s mode)\n\n' "$title" "$mode"
    if [[ "$total" -eq 0 ]]; then
      printf 'No findings.\n\n'
    else
      printf '%s findings, %s failing.\n\n' "$total" "$failed"
      printf '| %s | Ignore id | Result |\n|---|---|---|---|---|---|\n%s\n' "$columns" "$rows"
    fi
  } >> "$GITHUB_STEP_SUMMARY"
fi
printf '%s: %s findings, %s failing (%s mode).\n' "$title" "$total" "$failed" "$mode"
[[ "$failed" -eq 0 ]]
