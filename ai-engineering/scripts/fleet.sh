#!/usr/bin/env bash
# Reads the local fleet list and lists, audits or repins its repos.
# The list is local and git-ignored; see portfolio/README.md.
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
usage='usage: fleet.sh list [--json] | fleet.sh audit [--json] | fleet.sh repin'
workspace_root="${ARKIRA_WORKSPACE_ROOT:-$HOME/Workspace}"

die() {
  printf 'ERROR: %s\n' "$*" >&2
  exit 1
}

# Prints the first problem in the manifest on stdin, or nothing when it is valid.
validation_filter='
def entry_problem($index; $prior):
  . as $entry
  | if type != "object" then "repos[\($index)] must be an object"
    else (first(("name", "github", "workspace_path", "package_manager")
          | select(($entry[.] | type) != "string")) // null) as $missing
    | if $missing then "repos[\($index)]: \($missing) is missing"
      elif (.name | endswith("-web")) then "\(.name): static-web repos are not fleet products"
      elif (.github | test("^jeanchastel/[A-Za-z0-9._-]+$") | not)
        then "\(.name): github must be jeanchastel/<repository>"
      elif (.package_manager | IN("pnpm", "npm") | not) then "\(.name): unknown package_manager"
      elif (.workspace_path | startswith("/") or any(split("/")[]; . == ".."))
        then "\(.name): workspace_path must be relative with no .. segment"
      elif any($prior[]; .name == $entry.name) then "\(.name): duplicate name"
      elif any($prior[]; .github == $entry.github) then "\(.github): duplicate github"
      else empty end
    end;
if type != "object" or .schema_version != 1 then "schema_version must be 1"
elif (.repos | type) != "array" or (.repos | length) == 0 then "repos must be a non-empty array"
else first(.repos as $repos | range($repos | length) as $index
  | $repos[$index] | entry_problem($index; $repos[:$index])) // empty
end'

# Finds, validates and prints the manifest with an absolute path per entry.
load_manifest() {
  local candidates=() candidate file='' problem
  [[ -n "${ARKIRA_FLEET_FILE:-}" ]] && candidates+=("$ARKIRA_FLEET_FILE")
  candidates+=("$HOME/.arkira/fleet.json" "$root/portfolio/fleet.json")
  for candidate in "${candidates[@]}"; do
    [[ -f "$candidate" ]] && { file=$candidate; break; }
  done
  if [[ -z "$file" ]]; then
    {
      printf 'ERROR: no fleet list found. Looked in:\n'
      printf '  ARKIRA_FLEET_FILE (%s)\n' "${ARKIRA_FLEET_FILE:-unset}"
      printf '  %s\n' "$HOME/.arkira/fleet.json" "$root/portfolio/fleet.json"
      printf 'Copy %s to %s and fill it in.\n' "$root/portfolio/fleet.example.json" "$HOME/.arkira/fleet.json"
    } >&2
    exit 2
  fi
  problem="$(jq -r "$validation_filter" "$file" 2>/dev/null)" || die "$file: invalid JSON"
  [[ -z "$problem" ]] || die "$file: $problem"
  jq --arg workspace "$workspace_root" \
    '.repos |= map(. + {path: ($workspace + "/" + .workspace_path)})' "$file"
}

list_repos() {
  local manifest
  manifest="$(load_manifest)"
  if [[ "${1:-}" == --json ]]; then
    printf '%s\n' "$manifest"
  else
    jq -r '.repos[] | [.name, .github, .path, .package_manager] | @tsv' <<< "$manifest"
  fi
}

# Prints {critical, high} or {error} for one repo, audited from its default branch.
audit_repo() {
  local github=$1 package_manager=$2 dir=$3 lockfile file report
  lockfile=package-lock.json
  [[ "$package_manager" == pnpm ]] && lockfile=pnpm-lock.yaml
  mkdir -p "$dir"
  for file in package.json "$lockfile"; do
    gh api -H 'Accept: application/vnd.github.raw+json' "repos/$github/contents/$file" \
      > "$dir/$file" 2>/dev/null \
      || { jq -cn --arg error "could not fetch $file" '{error: $error}'; return; }
  done
  if [[ "$package_manager" == pnpm ]]; then
    report="$(cd "$dir" && pnpm audit --prod --json 2>/dev/null)" || true
  else
    report="$(cd "$dir" && npm audit --omit=dev --json 2>/dev/null)" || true
  fi
  jq -ce '.metadata.vulnerabilities | {critical, high} | select(.critical != null and .high != null)' \
    <<< "$report" 2>/dev/null \
    || jq -cn --arg error "$package_manager audit gave no readable report" '{error: $error}'
}

audit_repos() {
  local manifest results='[]' name github package_manager result
  manifest="$(load_manifest)"
  # Global, so the EXIT trap still sees it after this function returns.
  audit_work="$(mktemp -d "${TMPDIR:-/tmp}/arkira-fleet-audit.XXXXXX")"
  trap 'rm -rf -- "$audit_work"' EXIT
  while IFS=$'\t' read -r name github package_manager; do
    result="$(audit_repo "$github" "$package_manager" "$audit_work/$name")"
    results="$(jq -c --arg name "$name" --arg github "$github" --argjson result "$result" \
      '. + [{name: $name, github: $github} + $result]' <<< "$results")"
  done < <(jq -r '.repos[] | [.name, .github, .package_manager] | @tsv' <<< "$manifest")
  if [[ "${1:-}" == --json ]]; then
    printf '%s\n' "$results"
  else
    jq -r '.[] | if .error then "\(.name)\tnot audited: \(.error)"
      else "\(.name)\tcritical=\(.critical)\thigh=\(.high)" end' <<< "$results"
  fi
}

# Prints MERGED, CLOSED, OPENED (state unreadable) or TIMEOUT for the repin PR at a URL.
wait_for_pr() {
  local github=$1 url=$2 state
  local poll="${ARKIRA_FLEET_POLL_SECONDS:-30}" deadline=$((SECONDS + ${ARKIRA_FLEET_WAIT_SECONDS:-2700}))
  while :; do
    state="$(gh pr list --repo "$github" --state all --json url,state,headRefName \
      --jq ".[] | select(.url == \"$url\" and (.headRefName | startswith(\"chore/pin-harness-\"))) | .state" \
      2>/dev/null)" || { printf 'OPENED\n'; return; }
    case "$state" in
      MERGED|CLOSED) printf '%s\n' "$state"; return ;;
      OPEN) ;;
      *) printf 'OPENED\n'; return ;;
    esac
    (( SECONDS < deadline )) || { printf 'TIMEOUT\n'; return; }
    sleep "$poll"
  done
}

# Waits for each open repin PR in the batch and records its outcome.
wait_for_batch() {
  local index
  for index in "${batch[@]}"; do
    outcomes[index]="$(wait_for_pr "${githubs[index]}" "${urls[index]}")"
  done
  batch=()
}

# Repins one repo at a time (repin holds a release lock) and waits once three PRs are open.
repin_fleet() {
  local manifest name github path output index=0
  local -a names=() githubs=() urls=() outcomes=() batch=()
  manifest="$(load_manifest)"
  while IFS=$'\t' read -r name github path; do
    printf '== %s\n' "$name" >&2
    names[index]=$name
    githubs[index]=$github
    if ! output="$("$root/bin/arkira" repin "$path" < /dev/null)"; then
      outcomes[index]=REPIN-FAILED
    elif [[ "$output" == 'already current' ]]; then
      outcomes[index]=CURRENT
    else
      urls[index]="$(tail -n 1 <<< "$output")"
      batch+=("$index")
      (( ${#batch[@]} < 3 )) || wait_for_batch
    fi
    index=$((index + 1))
  done < <(jq -r '.repos[] | [.name, .github, .path] | @tsv' <<< "$manifest")
  (( ${#batch[@]} == 0 )) || wait_for_batch
  for index in "${!names[@]}"; do
    printf '%s\t%s\n' "${names[index]}" "${outcomes[index]}"
  done
}

case "${1:-}" in
  list) [[ $# -le 2 && "${2:---json}" == --json ]] || die "$usage"; list_repos "${2:-}" ;;
  audit) [[ $# -le 2 && "${2:---json}" == --json ]] || die "$usage"; audit_repos "${2:-}" ;;
  repin) [[ $# -eq 1 ]] || die "$usage"; repin_fleet ;;
  *) die "$usage" ;;
esac
