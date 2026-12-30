#!/usr/bin/env bash
# Tests arkira fleet list|audit and arkira repin --fleet with stubbed gh, pnpm, npm and repin.
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
tmp="$(cd -- "$(mktemp -d)" && pwd -P)"
trap 'rm -rf -- "$tmp"' EXIT

# A copy of the launcher whose repin.sh is a stub, so the checkout lookup and repin stay inside $tmp.
fake="$tmp/standards"
mkdir -p "$fake/bin" "$fake/ai-engineering/scripts" "$fake/portfolio" "$tmp/operator/.arkira" "$tmp/stubs" "$tmp/work"
cp "$root/bin/arkira" "$fake/bin/arkira"
cp "$root/ai-engineering/scripts/fleet.sh" "$fake/ai-engineering/scripts/fleet.sh"
events="$tmp/events"
: > "$events"
export TEST_EVENTS="$events" TEST_STATE="$tmp/state" HOME="$tmp/operator" TMPDIR="$tmp/work"
export ARKIRA_WORKSPACE_ROOT="$tmp/workspace"
mkdir -p "$TEST_STATE"
unset ARKIRA_FLEET_FILE

cat > "$fake/ai-engineering/scripts/repin.sh" <<'SH'
#!/usr/bin/env bash
name="$(basename "$1")"
printf 'repin %s\n' "$name" >> "$TEST_EVENTS"
case "$name" in
  example-broken) exit 1 ;;
  example-current) printf 'already current\n' ;;
  *) printf 'cloning\nhttps://github.com/jeanchastel/%s/pull/7\n' "$name" ;;
esac
SH

cat > "$tmp/stubs/gh" <<'SH'
#!/usr/bin/env bash
if [[ "$1" == api ]]; then
  path="${*: -1}"
  [[ "$path" == repos/jeanchastel/example-broken/* ]] && exit 1
  printf '{"name":"fixture"}\n'
  exit 0
fi
[[ "$1 $2" == 'pr list' ]] || exit 1
while [[ $# -gt 0 ]]; do
  case "$1" in --repo) repo=$2; shift ;; --jq) expression=$2; shift ;; esac
  shift
done
name="${repo#jeanchastel/}"
printf 'pr %s\n' "$name" >> "$TEST_EVENTS"
count_file="$TEST_STATE/$name"
count=$(( $(cat "$count_file" 2>/dev/null || printf 0) + 1 ))
printf '%s' "$count" > "$count_file"
case "$name" in
  example-app) state=OPEN; [[ $count -ge 2 ]] && state=MERGED ;;
  example-api) state=CLOSED ;;
  example-crm) state=MERGED ;;
  *) state=OPEN ;;
esac
jq -cn --arg url "https://github.com/$repo/pull/7" --arg state "$state" \
  '[{url: "https://github.com/jeanchastel/unrelated/pull/1", state: "OPEN", headRefName: "main"},
    {url: $url, state: $state, headRefName: "chore/pin-harness-9.9.9"}]' | jq -r "$expression"
SH

cat > "$tmp/stubs/pnpm" <<'SH'
#!/usr/bin/env bash
[[ "$*" == 'audit --prod --json' && -s package.json && -s pnpm-lock.yaml && "$PWD" == "$TMPDIR"/* ]] || exit 9
printf '{"advisories":{},"metadata":{"vulnerabilities":{"info":0,"low":4,"moderate":0,"high":2,"critical":1}}}\n'
exit 1
SH

cat > "$tmp/stubs/npm" <<'SH'
#!/usr/bin/env bash
[[ "$*" == 'audit --omit=dev --json' && -s package.json && -s package-lock.json && "$PWD" == "$TMPDIR"/* ]] || exit 9
[[ "$(basename "$PWD")" == example-garbled ]] && { printf 'not json\n'; exit 1; }
printf '{"vulnerabilities":{},"metadata":{"vulnerabilities":{"critical":0,"high":3,"total":3}}}\n'
SH
chmod +x "$fake/ai-engineering/scripts/repin.sh" "$tmp/stubs/gh" "$tmp/stubs/pnpm" "$tmp/stubs/npm"
export PATH="$tmp/stubs:$PATH"

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

pass() {
  printf 'PASS: %s\n' "$*"
}

# Writes a one-entry-per-name manifest; each argument is name[:package_manager].
write_manifest() {
  local file=$1 spec repos='[]'
  shift
  for spec in "$@"; do
    repos="$(jq -c --arg name "${spec%%:*}" --arg pm "${spec#*:}" \
      '. + [{name: $name, github: "jeanchastel/\($name)",
             workspace_path: "development/example/\($name)",
             package_manager: (if $pm == $name then "pnpm" else $pm end)}]' <<< "$repos")"
  done
  jq -n --argjson repos "$repos" '{schema_version: 1, repos: $repos}' > "$file"
}

arkira() {
  "$fake/bin/arkira" "$@"
}

# Lookup order: ARKIRA_FLEET_FILE, then $HOME/.arkira/fleet.json, then the checkout portfolio/fleet.json.
write_manifest "$tmp/env-fleet.json" example-env
write_manifest "$HOME/.arkira/fleet.json" example-home
write_manifest "$fake/portfolio/fleet.json" example-checkout
[[ "$(ARKIRA_FLEET_FILE="$tmp/env-fleet.json" arkira fleet list | cut -f1)" == example-env ]] \
  || fail 'ARKIRA_FLEET_FILE is not read first'
[[ "$(arkira fleet list | cut -f1)" == example-home ]] || fail 'HOME fleet list is not read second'
rm "$HOME/.arkira/fleet.json"
[[ "$(arkira fleet list | cut -f1)" == example-checkout ]] || fail 'checkout fleet list is not read third'
pass 'lookup order is ARKIRA_FLEET_FILE, then HOME, then the checkout'

rm "$fake/portfolio/fleet.json"
set +e
output="$(arkira fleet list 2>&1)"
status=$?
set -e
[[ $status -eq 2 && "$output" == *'ARKIRA_FLEET_FILE'* && "$output" == *"$HOME/.arkira/fleet.json"* \
  && "$output" == *"$fake/portfolio/fleet.json"* \
  && "$output" == *"Copy $fake/portfolio/fleet.example.json to $HOME/.arkira/fleet.json"* ]] \
  || fail "missing manifest: status $status, output: $output"
pass 'a missing manifest exits 2 and names the three places and the example to copy'

# The shape of portfolio/fleet.example.json, inline because the public plugin does not ship that file.
example="$tmp/example.json"
cat > "$example" <<'JSON'
{
  "schema_version": 1,
  "repos": [
    {"name": "example-app", "github": "jeanchastel/example-app",
     "workspace_path": "development/companies/example/products/example-app", "package_manager": "pnpm"},
    {"name": "example-crm", "github": "jeanchastel/example-crm",
     "workspace_path": "development/companies/example/products/example-crm", "package_manager": "npm"},
    {"name": "example-api", "github": "jeanchastel/example-api",
     "workspace_path": "development/companies/example/products/example-api", "package_manager": "pnpm"}
  ]
}
JSON
export ARKIRA_FLEET_FILE="$tmp/fleet.json"
cp "$example" "$ARKIRA_FLEET_FILE"
expected="example-app	jeanchastel/example-app	$tmp/workspace/development/companies/example/products/example-app	pnpm"
[[ "$(arkira fleet list | head -n 1)" == "$expected" ]] || fail "list line: $(arkira fleet list | head -n 1)"
[[ "$(arkira fleet list --json | jq -r '.schema_version, (.repos | length), .repos[1].path')" \
  == $'1\n3\n'"$tmp/workspace/development/companies/example/products/example-crm" ]] \
  || fail 'list --json does not print the file with an absolute path per entry'
pass 'list prints one line per repo and --json adds the absolute path'

expect_invalid() {
  local label=$1 problem=$2 output status
  set +e
  output="$(arkira fleet list 2>&1)"
  status=$?
  set -e
  [[ $status -eq 1 && "$output" == *"$problem"* ]] || fail "$label: status $status, output: $output"
  pass "rejects $label"
}

# Rewrites the example manifest with a jq filter.
example_with() {
  jq "$1" "$example" > "$ARKIRA_FLEET_FILE"
}

printf '{ "schema_version": 1, ' > "$ARKIRA_FLEET_FILE"
expect_invalid 'invalid JSON' 'invalid JSON'
example_with '.schema_version = 2'
expect_invalid 'another schema_version' 'schema_version must be 1'
example_with '.repos = []'
expect_invalid 'empty repos' 'repos must be a non-empty array'
example_with 'del(.repos[0].workspace_path)'
expect_invalid 'a missing field' 'repos[0]: workspace_path is missing'
example_with '.repos[1] = .repos[0]'
expect_invalid 'a duplicate name' 'example-app: duplicate name'
example_with '.repos[1].github = "jeanchastel/example-app"'
expect_invalid 'a duplicate github value' 'jeanchastel/example-app: duplicate github'
example_with '.repos[0].package_manager = "yarn"'
expect_invalid 'an unknown package_manager' 'example-app: unknown package_manager'
example_with '.repos[0].workspace_path = "/srv/example-app"'
expect_invalid 'an absolute workspace_path' 'example-app: workspace_path must be relative'
example_with '.repos[0].workspace_path = "../example-app"'
expect_invalid 'a parent-relative workspace_path' 'example-app: workspace_path must be relative'
example_with '.repos[0].workspace_path = "development/../../example-app"'
expect_invalid 'an inner .. segment' 'example-app: workspace_path must be relative'
example_with '.repos[0].name = "example-web" | .repos[0].github = "jeanchastel/example-web"'
expect_invalid 'a name ending in -web' 'example-web: static-web repos are not fleet products'
example_with '.repos[0].github = "someone-else/example-app"'
expect_invalid 'a github value outside jeanchastel/' 'example-app: github must be jeanchastel/<repository>'
example_with '.repos[0].name = "example-old" | .repos[0].github = "jeanchastel/example-new"'
[[ "$(arkira fleet list | head -n 1 | cut -f 1,2)" == $'example-old\tjeanchastel/example-new' ]] \
  || fail "renamed repository: $(arkira fleet list 2>&1)"
pass 'accepts a renamed repository whose github differs from its name'

# Audit: counts per repo, a fetch failure and an unreadable report do not stop the others.
write_manifest "$ARKIRA_FLEET_FILE" example-app example-broken example-crm:npm example-garbled:npm
output="$(arkira fleet audit)" || fail 'audit exited non-zero after a repo failed'
expected="example-app	critical=1	high=2
example-broken	not audited: could not fetch package.json
example-crm	critical=0	high=3
example-garbled	not audited: npm audit gave no readable report"
[[ "$output" == "$expected" ]] || fail "audit output: $output"
[[ -z "$(ls -A "$TMPDIR")" ]] || fail 'audit left its temporary directory behind'
pass 'audit reports critical and high per repo, continues past failures and cleans up'
[[ "$(arkira fleet audit --json | jq -c '[.[] | [.name, .critical, .high, .error]]')" \
  == '[["example-app",1,2,null],["example-broken",null,null,"could not fetch package.json"],["example-crm",0,3,null],["example-garbled",null,null,"npm audit gave no readable report"]]' ]] \
  || fail 'audit --json'
pass 'audit --json prints one object per repo'

# Repin: repins in order, waits once three PRs are open and for the last partial batch.
# Current and failed repos do not count toward the three; failures do not stop the others.
write_manifest "$ARKIRA_FLEET_FILE" example-app example-broken example-current example-api example-stuck example-crm
: > "$events"
output="$(ARKIRA_FLEET_POLL_SECONDS=1 ARKIRA_FLEET_WAIT_SECONDS=3 arkira repin --fleet 2>/dev/null)" \
  || fail 'repin --fleet exited non-zero'
expected="example-app	MERGED
example-broken	REPIN-FAILED
example-current	CURRENT
example-api	CLOSED
example-stuck	TIMEOUT
example-crm	MERGED"
[[ "$output" == "$expected" ]] || fail "repin summary: $output"
[[ "$(uniq "$events")" == $'repin example-app\nrepin example-broken\nrepin example-current\nrepin example-api\nrepin example-stuck\npr example-app\npr example-api\npr example-stuck\nrepin example-crm\npr example-crm' ]] \
  || fail "repin order: $(cat "$events")"
[[ "$(grep -c '^pr example-app$' "$events")" -eq 2 ]] || fail 'repin did not poll the open PR until it merged'
pass 'repin --fleet repins three PRs before it waits, waits for the last batch, continues after a failure and reports TIMEOUT'

# Usage.
for args in 'fleet' 'fleet repin' 'fleet list --yaml' 'repin'; do
  # shellcheck disable=SC2086
  if arkira $args > /dev/null 2>&1; then fail "arkira $args succeeded"; fi
done
pass 'bad fleet and repin arguments print usage'
