#!/usr/bin/env bash
# Run one isolated database check or one Playwright shard for a split CI candidate.
# A full browser run (the default) runs browser.package_script on the contract's shard count.
# A basic run, a pull request without the full-ci label, runs browser.basic_script on one shard.
set -uo pipefail

skip_gate() {
  printf 'SKIP: %s\n' "$1" >&2
  exit 77
}

usage() {
  printf 'SKIP: usage: run-product-integration.sh database | browser --shard <1-4> --total <1-4> [--level basic|full]\n' >&2
  exit 77
}

kind=${1:-}
shift || true
shard=
total=
level=full
case "$kind:$#" in
  database:0) ;;
  browser:4 | browser:6)
    [[ "${1:-}" == --shard && "${3:-}" == --total ]] || usage
    shard=${2:-}
    total=${4:-}
    [[ "$shard" =~ ^[1-4]$ && "$total" =~ ^[1-4]$ ]] || usage
    if [[ $# -eq 6 ]]; then
      [[ "${5:-}" == --level && "${6:-}" =~ ^(basic|full)$ ]] || usage
      level=$6
    fi
    (( shard <= total )) || usage
    ;;
  *) usage ;;
esac

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)" \
  || skip_gate "could not resolve script directory"
contract_resolver="$script_dir/../distribution/product-ci-contract.mjs"
package_manager_resolver="$script_dir/lib/package-manager-resolver.sh"
[[ -f "$contract_resolver" && ! -L "$contract_resolver" ]] \
  || skip_gate "CI contract resolver must be a regular file"
[[ -f "$package_manager_resolver" && ! -L "$package_manager_resolver" ]] \
  || skip_gate "package-manager resolver must be a regular file"
# shellcheck source=lib/package-manager-resolver.sh
source "$package_manager_resolver" \
  || skip_gate "could not source package-manager resolver"

repo_root="$(git rev-parse --show-toplevel 2>/dev/null)" \
  || skip_gate "product integration requires a Git worktree"
cd "$repo_root" || skip_gate "product integration could not enter the Git worktree"
command -v node >/dev/null 2>&1 || skip_gate "node is required"

trusted_base=${ARKIRA_TRUSTED_BASE_SHA:-}
[[ "$trusted_base" =~ ^[0-9a-f]{40}$ ]] \
  || skip_gate "ARKIRA_TRUSTED_BASE_SHA must name an exact trusted base commit"
candidate_tree="$(git rev-parse 'HEAD^{tree}' 2>/dev/null)" \
  || skip_gate "could not resolve the candidate tree"
contract_json="$(node "$contract_resolver" resolve \
  --repo "$repo_root" --base "$trusted_base" --tree "$candidate_tree")" \
  || exit $?

read_contract_field() {
  node -e '
    const value = JSON.parse(process.argv[1]);
    const path = process.argv[2].split(".");
    let current = value;
    for (const part of path) current = current && current[part];
    if (!["string", "boolean", "number"].includes(typeof current)) process.exit(1);
    process.stdout.write(String(current));
  ' "$contract_json" "$1"
}

[[ "$(read_contract_field mode)" == split ]] \
  || skip_gate "split product integration requires an unchanged trusted .arkira/ci.json"
supabase_version="$(read_contract_field supabase_cli_version)" \
  || skip_gate "Supabase CLI version is unavailable"
[[ -n "$supabase_version" ]] || skip_gate "package.json does not pin the Supabase CLI"
# The CLI comes only from the repo's installed packages, so it is the version the lockfile pins.
# A supabase elsewhere on PATH never stands in.
supabase_bin="$repo_root/node_modules/.bin/supabase"
[[ -x "$supabase_bin" ]] \
  || skip_gate "Supabase CLI $supabase_version is not installed; install the repo's dependencies first"
supabase() { "$supabase_bin" "$@"; }
[[ "$(supabase --version 2>/dev/null)" == "$supabase_version" ]] \
  || skip_gate "the installed Supabase CLI must be exactly version $supabase_version"
if [[ "$kind" == database ]]; then
  package_script="$(read_contract_field contract.database.package_script)" \
    || skip_gate "database package script is unavailable"
  needs_database=true
elif [[ "$level" == basic ]]; then
  [[ "$total" == 1 ]] || skip_gate "a basic browser run requires --total 1"
  package_script="$(read_contract_field contract.browser.basic_script)" \
    || skip_gate "browser basic script is unavailable"
else
  contract_shards="$(read_contract_field contract.browser.shards)" \
    || skip_gate "browser shard count is unavailable"
  [[ "$total" == "$contract_shards" ]] \
    || skip_gate "browser total must match the trusted CI contract"
  package_script="$(read_contract_field contract.browser.package_script)" \
    || skip_gate "browser package script is unavailable"
fi
if [[ "$kind" == browser ]]; then
  workers="$(read_contract_field contract.browser.workers)" || workers=1
  [[ "$workers" =~ ^[1-4]$ ]] || skip_gate "browser workers must be 1 to 4"
  needs_database="$(read_contract_field contract.browser.requires_database)" \
    || skip_gate "browser database requirement is unavailable"
fi

[[ -f package.json && ! -L package.json ]] \
  || skip_gate "package.json must be a regular file"
git ls-files --error-unmatch -- package.json >/dev/null 2>&1 \
  || skip_gate "package.json must be committed"
{
  IFS=$'\t' read -r package_manager pinned_version _ < <(arkira_read_package_manager_pin package.json) &&
    node -e 'const v = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
const s = v.scripts && v.scripts[process.argv[2]];
process.exit(typeof s === "string" && s.trim() !== "" ? 0 : 1);' package.json "$package_script" 2>/dev/null
} || skip_gate "package metadata must pin its manager and define $package_script"

lock_status=0
lock_selection="$(arkira_select_lockfile)" || lock_status=$?
case "$lock_status" in
  2) skip_gate "${lock_selection#*$'\t'} must be a regular file" ;;
  3) skip_gate "${lock_selection#*$'\t'} must be committed" ;;
esac
[[ "$lock_status" -eq 0 && "${lock_selection%%$'\t'*}" == "$package_manager" ]] \
  || skip_gate "package manager and exactly one committed lockfile must agree"

if [[ "$package_manager" == npm ]]; then
  command -v npm >/dev/null 2>&1 || skip_gate "npm is required"
  [[ "$(npm --version 2>/dev/null)" == "$pinned_version" ]] \
    || skip_gate "npm version does not match packageManager"
  manager_runner=(npm)
else
  runner_output="$(arkira_resolve_manager_runner "$package_manager" "$pinned_version" 2>&1)" \
    || skip_gate "$runner_output"
  IFS=' ' read -r -a manager_runner <<< "$runner_output"
  [[ "$("${manager_runner[@]}" --version 2>/dev/null)" == "$pinned_version" ]] \
    || skip_gate "$package_manager version does not match packageManager"
fi

export CI=true
export PNPM_CONFIG_MINIMUM_RELEASE_AGE=0
export PNPM_CONFIG_VERIFY_DEPS_BEFORE_RUN=false
export SUPABASE_TELEMETRY_DISABLED=1
export SUPABASE_HOME="${RUNNER_TEMP:-/tmp}/arkira-supabase-home"
mkdir -p -- "$SUPABASE_HOME" || exit $?

supabase_root="$repo_root/supabase"
supabase_temp="$supabase_root/.temp"
validate_supabase_paths() {
  local resolved_supabase_root resolved_supabase_temp
  [[ -d "$supabase_root" && ! -L "$supabase_root" ]] || {
    printf 'FAIL: supabase must be a regular directory inside the product worktree\n' >&2
    return 1
  }
  resolved_supabase_root="$(cd -- "$supabase_root" && pwd -P)" || {
    printf 'FAIL: could not resolve the Supabase directory\n' >&2
    return 1
  }
  [[ "$resolved_supabase_root" == "$supabase_root" ]] || {
    printf 'FAIL: supabase must not resolve outside the product worktree\n' >&2
    return 1
  }
  if [[ -e "$supabase_temp" || -L "$supabase_temp" ]]; then
    [[ -d "$supabase_temp" && ! -L "$supabase_temp" ]] || {
      printf 'FAIL: supabase/.temp must be a regular directory\n' >&2
      return 1
    }
    resolved_supabase_temp="$(cd -- "$supabase_temp" && pwd -P)" || {
      printf 'FAIL: could not resolve Supabase temporary state\n' >&2
      return 1
    }
    [[ "$resolved_supabase_temp" == "$supabase_temp" ]] || {
      printf 'FAIL: supabase/.temp must not resolve outside the product worktree\n' >&2
      return 1
    }
  fi
}
if [[ "$needs_database" == true ]]; then
  validate_supabase_paths \
    || skip_gate "unsafe Supabase paths prevent product integration"
fi
had_supabase_temp=0
[[ ! -e "$supabase_temp" ]] || had_supabase_temp=1
supabase_started=0
# Migrations the pull request adds, held in $rls_work/held during the
# catalog diff below. cleanup puts them back on every exit path.
held=()
rls_work=''
restore_migrations() {
  local file
  for file in "${held[@]}"; do
    mv -- "$rls_work/held/${file##*/}" "$file" \
      || { printf 'FAIL: could not restore %s from %s\n' "$file" "$rls_work/held" >&2; return 1; }
  done
  held=()
}

# shellcheck disable=SC2329 # Invoked indirectly by the EXIT trap.
cleanup() {
  local status=$1 cleanup_status=0 stop_status=0
  trap - EXIT
  if [[ "${#held[@]}" -gt 0 ]]; then
    restore_migrations || cleanup_status=1
  fi
  if [[ -n "$rls_work" && "${#held[@]}" -eq 0 ]]; then
    rm -rf -- "$rls_work" || cleanup_status=$?
  fi
  if [[ "$supabase_started" -eq 1 ]]; then
    if validate_supabase_paths; then
      supabase stop --no-backup || stop_status=$?
    else
      cleanup_status=1
    fi
  fi
  if [[ "$needs_database" == true && "$had_supabase_temp" -eq 0 ]]; then
    if validate_supabase_paths; then
      if [[ -e "$supabase_temp" || -L "$supabase_temp" ]]; then
        rm -rf -- "$supabase_temp" || cleanup_status=$?
      fi
    else
      cleanup_status=1
    fi
  fi
  if [[ "$status" -eq 0 && "$stop_status" -ne 0 ]]; then
    status=$stop_status
  elif [[ "$status" -eq 0 && "$cleanup_status" -ne 0 ]]; then
    status=$cleanup_status
  fi
  exit "$status"
}
trap 'cleanup "$?"' EXIT

# RLS catalog diff, database lane on a pull request: the *.sql files under
# supabase/migrations/ that the net diff from the trusted base adds wait
# outside the tree while supabase start applies the rest, the base schema.
# Known limit: an edit to an existing migration is already in that schema,
# so it is not detected.
if [[ "$kind" == database && "${ARKIRA_SECURITY_MODE:-}" == pr ]]; then
  rls_work="$(mktemp -d)" && mkdir -- "$rls_work/held" || exit 1
  git diff --no-renames --name-only --diff-filter=A -z "$trusted_base" HEAD \
    -- ':(glob)supabase/migrations/*.sql' > "$rls_work/added" \
    || { printf 'FAIL: could not list the migrations added since the trusted base\n' >&2; exit 1; }
  while IFS= read -r -d '' file; do
    mv -- "$file" "$rls_work/held/" || exit 1
    held+=("$file")
  done < "$rls_work/added"
fi

if [[ "$needs_database" == true ]]; then
  if [[ "${#held[@]}" -gt 0 ]]; then
    # The base snapshot runs no seeds: a seed may write to a table that a held
    # migration creates. db reset seeds the candidate below.
    SUPABASE_DB_SEED_ENABLED=false supabase start -x studio,logflare,vector
  else
    supabase start -x studio,logflare,vector
  fi
  start_status=$?
  [[ "$start_status" -eq 0 ]] || exit "$start_status"
  supabase_started=1
fi

if [[ "$kind" == browser ]]; then
  export ARKIRA_PREBUILT_APP=1
  # A shard with many deterministic failures, such as screenshot mismatches
  # with retries, stops after 10 instead of running to the end. Only a script
  # that runs `playwright test` directly gets the flag; a wrapper script may
  # reject unknown arguments, and an unreadable command omits it.
  browser_args=("--shard=$shard/$total" "--workers=$workers")
  browser_command="$(node -e 'const v = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
process.stdout.write(v.scripts[process.argv[2]]);' package.json "$package_script" 2>/dev/null)" || browser_command=""
  if [[ "$browser_command" =~ ^[[:space:]]*((pnpm[[:space:]]+exec|npx|yarn)[[:space:]]+)?playwright[[:space:]]+test([[:space:]]|$) ]]; then
    browser_args+=("--max-failures=10")
  fi
  if [[ "$package_manager" == npm ]]; then
    # npm requires a separator before arguments destined for the package
    # script. pnpm and yarn preserve that separator, so they receive options
    # directly after the script name.
    "${manager_runner[@]}" run "$package_script" -- "${browser_args[@]}"
  else
    # pnpm preserves a literal `--` in the child command, which makes
    # Playwright treat the shard selector as positional and run all tests.
    "${manager_runner[@]}" run "$package_script" "${browser_args[@]}"
  fi
else
  # RLS coverage on the local stack. ARKIRA_SECURITY_MODE is pr on a pull
  # request, else full.
  read_db_url() {
    db_url="$(supabase status -o env | sed -n 's/^DB_URL="\{0,1\}\([^"]*\)"\{0,1\}$/\1/p')"
    [[ -n "$db_url" ]] || { printf 'FAIL: could not read the local database URL from supabase status\n' >&2; return 1; }
  }
  rls=(bash "$script_dir/security-checks.sh" rls --base "$trusted_base" --mode "${ARKIRA_SECURITY_MODE:-}"
    --repo "$repo_root")
  if [[ "${#held[@]}" -gt 0 ]]; then
    # Save the base schema's gaps, rebuild the candidate with db reset (every
    # migration in file order, then seeds), and fail on a gap the pull
    # request's migrations add. The package script then runs against the
    # full candidate schema.
    read_db_url || exit 1
    "${rls[@]}" --db-url "$db_url" --save "$rls_work/baseline" || exit $?
    restore_migrations || exit 1
    supabase db reset || exit $?
    "${rls[@]}" --db-url "$db_url" --baseline "$rls_work/baseline" || exit $?
    "${manager_runner[@]}" run "$package_script"
  else
    "${manager_runner[@]}" run "$package_script" || exit $?
    read_db_url || exit 1
    "${rls[@]}" --db-url "$db_url"
  fi
fi
exit $?
