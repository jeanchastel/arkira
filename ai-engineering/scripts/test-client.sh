#!/usr/bin/env bash
# Tests arkira client sync|check|exec with stub op, vercel, supabase, clerk, npx, pnpm and sentry-cli.
set -uo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
tmp="$(cd -- "$(mktemp -d)" && pwd -P)"
trap 'rm -rf -- "$tmp"' EXIT

pass=0
fail=0
ok() { printf 'PASS %s\n' "$1"; pass=$((pass + 1)); }
bad() { printf 'FAIL %s: %s\n' "$1" "$2"; fail=$((fail + 1)); }

export HOME="$tmp/home" TEST_LOG="$tmp/stub.log" TEST_VAULT="$tmp/vault"
mkdir -p "$HOME" "$TEST_VAULT" "$tmp/stubs"
export PATH="$tmp/stubs:$PATH"
unset $(compgen -v | grep -E '^(VERCEL|SUPABASE|CLERK|SENTRY)_') 2>/dev/null

# op read op://vault/item/NAME prints the vault file NAME, or fails when it is absent.
cat > "$tmp/stubs/op" <<'SH'
#!/usr/bin/env bash
[[ "$1" == read && -z "${TEST_OP_FAIL:-}" ]] || exit 1
name="${*: -1}"; name="${name##*/}"
[[ -f "$TEST_VAULT/$name" ]] || { printf 'no field %s\n' "$name" >&2; exit 1; }
cat "$TEST_VAULT/$name"
SH
# Provider stubs log argv and environment, then answer the check calls.
for cli in vercel supabase clerk sentry-cli npx pnpm yarn bunx; do
  cat > "$tmp/stubs/$cli" <<'SH'
#!/usr/bin/env bash
{ printf 'argv %s %s\n' "${0##*/}" "$*"; printf 'cwd %s\n' "$PWD"; env | sed 's/^/env /'; } >> "$TEST_LOG"
case "${0##*/} $*" in
  # A team-limited token sees only its own team: another teamId exits 1.
  vercel*' api /v9/projects?teamId='*'&limit=1 --raw')
    [[ "$*" == *"teamId=${TEST_TEAM:-team_example}&"* ]] || exit 1
    if [[ -n "${TEST_NO_PROJECTS:-}" ]]; then printf '{"error":{}}\n'; else printf '{"projects":[]}\n'; fi ;;
  'supabase projects list -o json') printf '[{"id":"refexample"}]\n' ;;
esac
exit "${TEST_STATUS:-0}"
SH
done
chmod +x "$tmp/stubs/"*

repo="$tmp/client-repo"
mkdir -p "$repo/.arkira"
cat > "$repo/.arkira/client.json" <<'JSON'
{
  "client": "example-client",
  "op_item": "op://Example/Accounts",
  "vercel_team_id": "team_example",
  "supabase_project_refs": ["refexample"],
  "tools": { "sentry-cli": ["SENTRY_AUTH_TOKEN"] }
}
JSON
printf 'secret-vercel-1' > "$TEST_VAULT/VERCEL_TOKEN"
printf 'secret-supabase-2' > "$TEST_VAULT/SUPABASE_ACCESS_TOKEN"
printf 'secret-clerk-3' > "$TEST_VAULT/CLERK_PLATFORM_API_KEY"
printf 'secret-sentry-4' > "$TEST_VAULT/SENTRY_AUTH_TOKEN"
secrets='secret-vercel-1|secret-supabase-2|secret-clerk-3|secret-sentry-4'
client_dir="$HOME/.config/clients/example-client"
env_file="$client_dir/env"

client() { bash "$root/bin/arkira" client "$@" > "$tmp/out" 2>&1; }
reset_log() { : > "$TEST_LOG"; }
mode_of() { stat -c '%a' "$1" 2>/dev/null || stat -f '%Lp' "$1"; }
no_secret_in() { ! grep -Eq "$secrets" "$@"; }
argv_has_no_secret() { ! grep '^argv' "$TEST_LOG" | grep -Eq "$secrets"; }
# expect_refused <name> <command words...>: status 2, nothing ran.
expect_refused() {
  local name=$1; shift
  reset_log
  client exec "$repo" -- "$@"
  local status=$?
  if [[ $status -eq 2 && ! -s "$TEST_LOG" ]]; then ok "$name"; else bad "$name" "status $status, log $(head -c 200 "$TEST_LOG")"; fi
}
write_env() { printf '%s\n' "$@" > "$env_file"; }
full_env=(VERCEL_TOKEN=secret-vercel-1 SUPABASE_ACCESS_TOKEN=secret-supabase-2 CLERK_PLATFORM_API_KEY=secret-clerk-3 SENTRY_AUTH_TOKEN=secret-sentry-4)

# sync writes 0600
client sync "$repo"; status=$?
if [[ $status -eq 0 && "$(mode_of "$env_file")" == 600 && "$(mode_of "$client_dir")" == 700 ]] \
  && grep -qx 'VERCEL_TOKEN=secret-vercel-1' "$env_file" && grep -qx 'SENTRY_AUTH_TOKEN=secret-sentry-4' "$env_file" \
  && no_secret_in "$tmp/out"; then
  ok 'sync writes 0600'
else
  bad 'sync writes 0600' "status $status, modes $(mode_of "$env_file") $(mode_of "$client_dir"), out $(cat "$tmp/out")"
fi

# sync keeps the old file when op fails
before="$(cat "$env_file")"
TEST_OP_FAIL=1 client sync "$repo"; status=$?
[[ $status -eq 2 && "$(cat "$env_file")" == "$before" ]] && ok 'sync keeps the old file when op fails' \
  || bad 'sync keeps the old file when op fails' "status $status"
mv "$TEST_VAULT/SENTRY_AUTH_TOKEN" "$tmp/sentry.saved"
client sync "$repo"; status=$?
[[ $status -eq 2 && "$(cat "$env_file")" == "$before" ]] && grep -q SENTRY_AUTH_TOKEN "$tmp/out" \
  && ok 'sync needs every tools name' || bad 'sync needs every tools name' "status $status"
mv "$tmp/sentry.saved" "$TEST_VAULT/SENTRY_AUTH_TOKEN"

# the Clerk key is optional: sync skips an absent field
mv "$TEST_VAULT/CLERK_PLATFORM_API_KEY" "$tmp/clerk.saved"
client sync "$repo"; status=$?
[[ $status -eq 0 ]] && ! grep -q CLERK_PLATFORM_API_KEY "$env_file" && grep -qx 'VERCEL_TOKEN=secret-vercel-1' "$env_file" \
  && ok 'sync skips an absent Clerk key' || bad 'sync skips an absent Clerk key' "status $status $(cat "$tmp/out")"
mv "$tmp/clerk.saved" "$TEST_VAULT/CLERK_PLATFORM_API_KEY"
client sync "$repo"
grep -qx 'CLERK_PLATFORM_API_KEY=secret-clerk-3' "$env_file" && ok 'sync writes a present Clerk key' || bad 'sync writes a present Clerk key' "$(cat "$tmp/out")"

# exec without the needed token
for pair in vercel:VERCEL_TOKEN supabase:SUPABASE_ACCESS_TOKEN clerk:CLERK_PLATFORM_API_KEY sentry-cli:SENTRY_AUTH_TOKEN; do
  cli="${pair%%:*}" name="${pair#*:}"
  write_env $(printf '%s\n' "${full_env[@]}" | grep -v "^$name=")
  expect_refused "exec $cli without $name" "$cli" ls
  grep -q "$name" "$tmp/out" && ok "exec $cli names $name" || bad "exec $cli names $name" "$(cat "$tmp/out")"
done

# exec of another command needs the Vercel and Supabase tokens, not the Clerk key
for name in VERCEL_TOKEN SUPABASE_ACCESS_TOKEN; do
  write_env $(printf '%s\n' "${full_env[@]}" | grep -v "^$name=")
  expect_refused "other command without $name" pnpm run deploy
done
write_env $(printf '%s\n' "${full_env[@]}" | grep -v '^CLERK_PLATFORM_API_KEY=')
reset_log
client exec "$repo" -- pnpm run deploy; status=$?
[[ $status -eq 0 && -s "$TEST_LOG" ]] && ok 'other command without the Clerk key' || bad 'other command without the Clerk key' "status $status $(cat "$tmp/out")"
for form in 'npx clerk@latest apps list' 'pnpm exec clerk apps list' 'pnpm dlx clerk apps list' 'pnpm clerk apps list' 'pnpm -w clerk apps list' 'yarn clerk apps list' 'bunx clerk apps list'; do
  read -ra words <<< "$form"
  expect_refused "$form without the Clerk key" "${words[@]}"
  grep -q CLERK_PLATFORM_API_KEY "$tmp/out" && ok "$form names the Clerk key" || bad "$form names the Clerk key" "$(cat "$tmp/out")"
done
reset_log
client check "$repo"; status=$?
[[ $status -eq 0 ]] && ! grep -q '^argv clerk' "$TEST_LOG" && grep -qi 'clerk.*skipped' "$tmp/out" \
  && ok 'check skips Clerk without the key' || bad 'check skips Clerk without the key' "status $status $(cat "$tmp/out")"
write_env "${full_env[@]}"
reset_log
client exec "$repo" -- pnpm run deploy; status=$?
[[ $status -eq 0 ]] && grep -q '^env VERCEL_TOKEN=secret-vercel-1$' "$TEST_LOG" && ok 'other command with all tokens' \
  || bad 'other command with all tokens' "status $status $(cat "$tmp/out")"

# vercel gets its own global config directory, and the token stays out of argv
reset_log
client exec "$repo" -- vercel ls; status=$?
if [[ $status -eq 0 ]] && grep -q "^argv vercel -Q $client_dir/vercel ls\$" "$TEST_LOG" \
  && grep -q "^env CLERK_CONFIG_DIR=$client_dir/clerk\$" "$TEST_LOG" && argv_has_no_secret && no_secret_in "$tmp/out"; then
  ok 'exec vercel runs with -Q and no token in argv'
else
  bad 'exec vercel runs with -Q and no token in argv' "status $status $(grep '^argv' "$TEST_LOG")"
fi

# exec clears inherited variables
reset_log
VERCEL_ORG_ID=team_other VERCEL_PROJECT_ID=prj_other SUPABASE_PROJECT_ID=other SUPABASE_PROFILE=other \
  CLERK_SECRET_KEY=sk_other VERCEL_TOKEN=inherited SENTRY_AUTH_TOKEN=inherited \
  client exec "$repo" -- supabase projects list; status=$?
if [[ $status -eq 0 ]] && ! grep -Eq '^env (VERCEL_ORG_ID|VERCEL_PROJECT_ID|SUPABASE_PROJECT_ID|SUPABASE_PROFILE|CLERK_SECRET_KEY)=|inherited' "$TEST_LOG" \
  && grep -q '^env SUPABASE_ACCESS_TOKEN=secret-supabase-2$' "$TEST_LOG" && grep -q '^env SENTRY_AUTH_TOKEN=secret-sentry-4$' "$TEST_LOG"; then
  ok 'exec clears inherited variables'
else
  bad 'exec clears inherited variables' "status $status"
fi

# exec refuses override flags
for flag in --token --scope --team -Q --global-config --profile --db-url; do
  expect_refused "refuses $flag v" vercel ls "$flag" value
  expect_refused "refuses $flag=v" supabase db push "$flag=value"
done
expect_refused 'refuses -t on vercel' vercel ls -t value
expect_refused 'refuses --project-ref outside the manifest' supabase link --project-ref refother
expect_refused 'refuses --project-ref= outside the manifest' supabase link --project-ref=refother
reset_log
client exec "$repo" -- supabase link --project-ref refexample; status=$?
[[ $status -eq 0 && -s "$TEST_LOG" ]] && ok 'allows --project-ref in the manifest' || bad 'allows --project-ref in the manifest' "status $status"

# exec refuses a wrong link
mkdir -p "$repo/.vercel" "$repo/supabase/.temp"
printf '{"orgId":"team_other","projectId":"prj_x"}\n' > "$repo/.vercel/project.json"
expect_refused 'refuses a wrong vercel link' vercel ls
printf '{"orgId":"team_example","projectId":"prj_x"}\n' > "$repo/.vercel/project.json"
printf 'refother\n' > "$repo/supabase/.temp/project-ref"
expect_refused 'refuses a wrong supabase link' supabase db push
printf 'refexample\n' > "$repo/supabase/.temp/project-ref"
reset_log
client exec "$repo" -- supabase db push; status=$?
[[ $status -eq 0 && -s "$TEST_LOG" ]] && ok 'runs with the right links' || bad 'runs with the right links' "status $status $(cat "$tmp/out")"

# exec runs the command in the repository, not the caller's directory
reset_log
(cd "$tmp" && client exec ./client-repo -- vercel ls); status=$?
[[ $status -eq 0 ]] && grep -qx "cwd $repo" "$TEST_LOG" && ok 'exec runs in the repository' \
  || bad 'exec runs in the repository' "status $status $(grep '^cwd' "$TEST_LOG")"

# a built-in command also needs the names that tools declares for it
tools_repo="$tmp/tools-repo"
mkdir -p "$tools_repo/.arkira" "$HOME/.config/clients/example-tools"
printf '{"client":"example-tools","op_item":"op://Example/Accounts","vercel_team_id":"team_example","supabase_project_refs":["refexample"],"tools":{"supabase":["SUPABASE_DB_PASSWORD"]}}\n' \
  > "$tools_repo/.arkira/client.json"
printf 'SUPABASE_ACCESS_TOKEN=secret-supabase-2\n' > "$HOME/.config/clients/example-tools/env"
reset_log
client exec "$tools_repo" -- supabase db push; status=$?
[[ $status -eq 2 && ! -s "$TEST_LOG" ]] && grep -q SUPABASE_DB_PASSWORD "$tmp/out" \
  && ok 'built-in needs its tools names' || bad 'built-in needs its tools names' "status $status $(cat "$tmp/out")"

# exec passes the command status through
TEST_STATUS=7 client exec "$repo" -- clerk apps list; status=$?
[[ $status -eq 7 ]] && ok 'exec passes the command status through' || bad 'exec passes the command status through' "status $status"

# package runner
expect_refused 'npx vercel@latest --token refused' npx vercel@latest ls --token x
expect_refused 'pnpm dlx supabase@2 --db-url refused' pnpm dlx supabase@2 db push --db-url x
write_env $(printf '%s\n' "${full_env[@]}" | grep -v '^SUPABASE_ACCESS_TOKEN=')
expect_refused 'npx supabase@latest needs the supabase token' npx supabase@latest db push
write_env $(printf '%s\n' "${full_env[@]}" | grep -v '^VERCEL_TOKEN=')
reset_log
client exec "$repo" -- npx supabase@latest db push; status=$?
[[ $status -eq 0 ]] && grep -q '^argv npx supabase@latest db push$' "$TEST_LOG" \
  && ok 'npx supabase@latest needs only the supabase token' || bad 'npx supabase@latest needs only the supabase token' "status $status $(cat "$tmp/out")"
write_env "${full_env[@]}"
reset_log
client exec "$repo" -- pnpm exec vercel ls; status=$?
[[ $status -eq 0 ]] && grep -q "^argv pnpm exec vercel -Q $client_dir/vercel ls\$" "$TEST_LOG" \
  && ok 'pnpm exec vercel gets -Q' || bad 'pnpm exec vercel gets -Q' "$(grep '^argv' "$TEST_LOG")"

# the pnpm, yarn and bunx shorthand reads as the CLI it names
for runner in pnpm yarn bunx; do
  reset_log
  client exec "$repo" -- "$runner" vercel ls; status=$?
  [[ $status -eq 0 ]] && grep -q "^argv $runner vercel -Q $client_dir/vercel ls\$" "$TEST_LOG" \
    && ok "$runner vercel gets -Q" || bad "$runner vercel gets -Q" "status $status $(grep '^argv' "$TEST_LOG")"
  expect_refused "$runner vercel --token refused" "$runner" vercel ls --token x
done
reset_log
client exec "$repo" -- pnpm run build; status=$?
[[ $status -eq 0 ]] && grep -q '^argv pnpm run build$' "$TEST_LOG" && ok 'pnpm run build runs' || bad 'pnpm run build runs' "status $status $(cat "$tmp/out")"

# check confirms the team, the refs and the clerk key
reset_log
client check "$repo"; status=$?
[[ $status -eq 0 ]] && no_secret_in "$tmp/out" && argv_has_no_secret && grep -q '^argv clerk apps list$' "$TEST_LOG" && ok 'check passes' || bad 'check passes' "status $status $(cat "$tmp/out")"
grep -qx "argv vercel -Q $client_dir/vercel api /v9/projects?teamId=team_example&limit=1 --raw" "$TEST_LOG" && ! grep -q 'teams ls' "$TEST_LOG" \
  && ok 'check asks for the team projects, not teams ls' || bad 'check asks for the team projects, not teams ls' "$(grep '^argv vercel' "$TEST_LOG")"
TEST_TEAM=team_other client check "$repo"; status=$?
[[ $status -eq 2 ]] && grep -q team_example "$tmp/out" && ok 'check refuses a failed team call' || bad 'check refuses a failed team call' "status $status $(cat "$tmp/out")"
TEST_NO_PROJECTS=1 client check "$repo"; status=$?
[[ $status -eq 2 ]] && grep -q team_example "$tmp/out" && ok 'check refuses a reply without projects' || bad 'check refuses a reply without projects' "status $status $(cat "$tmp/out")"
TEST_STATUS=1 client check "$repo"; status=$?
[[ $status -eq 2 ]] && no_secret_in "$tmp/out" && ok 'check refuses a failed cli' || bad 'check refuses a failed cli' "status $status"

# usage and manifest errors
client exec "$repo" vercel ls; [[ $? -eq 2 ]] && ok 'exec without -- is a usage error' || bad 'exec without --' "$(cat "$tmp/out")"
client exec "$tmp" -- vercel ls; [[ $? -eq 2 ]] && ok 'missing manifest' || bad 'missing manifest' "$(cat "$tmp/out")"
mkdir -p "$tmp/bad/.arkira"
printf '{"client":"../x","op_item":"op://a/b","vercel_team_id":"t","supabase_project_refs":["r"]}\n' > "$tmp/bad/.arkira/client.json"
client sync "$tmp/bad"; [[ $? -eq 2 ]] && ok 'bad slug' || bad 'bad slug' "$(cat "$tmp/out")"

printf '\nclient logins: %d passed, %d failed\n' "$pass" "$fail"
[[ $fail -eq 0 ]]
