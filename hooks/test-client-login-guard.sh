#!/usr/bin/env bash
set -uo pipefail

plugin_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
hook="$plugin_root/hooks/client-login-guard.sh"
tmp="$(cd -- "$(mktemp -d)" && pwd -P)"
trap 'rm -rf -- "$tmp"' EXIT

pass=0
fail=0

client_repo="$tmp/client"
plain_repo="$tmp/plain"
for repo in "$client_repo" "$plain_repo"; do
  mkdir -p "$repo/sub"
  git -C "$repo" init -q
done
mkdir -p "$client_repo/.arkira"
printf '{"client":"example-client","tools":{"sentry-cli":["SENTRY_AUTH_TOKEN"]}}\n' \
  > "$client_repo/.arkira/client.json"

run_hook() {
  local cwd=$1 command=$2 tool=${3:-Bash}
  jq -cn --arg cwd "$cwd" --arg command "$command" --arg tool "$tool" \
    '{tool_name:$tool,tool_input:{command:$command},cwd:$cwd}' \
    | bash "$hook" 2>/dev/null
}

assert_blocked() {
  local command=$1 cwd=${2:-$client_repo} output
  output="$(run_hook "$cwd" "$command")"
  if jq -e '.decision == "block" and (.reason | contains("arkira client exec"))' <<< "$output" >/dev/null 2>&1; then
    printf 'PASS block %s\n' "$command"
    pass=$((pass + 1))
  else
    printf 'FAIL block %s: got %s\n' "$command" "$output"
    fail=$((fail + 1))
  fi
}

assert_silent() {
  local command=$1 cwd=${2:-$client_repo} tool=${3:-Bash} output
  output="$(run_hook "$cwd" "$command" "$tool")"
  if [ -z "$output" ]; then
    printf 'PASS pass %s\n' "$command"
    pass=$((pass + 1))
  else
    printf 'FAIL pass %s: got %s\n' "$command" "$output"
    fail=$((fail + 1))
  fi
}

assert_blocked 'vercel ls'
assert_blocked 'supabase db push'
assert_blocked 'clerk apps list'
assert_blocked 'npx vercel --prod'
assert_blocked 'npx vercel@latest ls'
assert_blocked 'pnpm dlx supabase link'
assert_blocked 'pnpm exec supabase@2 db push'
assert_blocked 'rtk vercel ls'
assert_blocked 'pnpm clerk ls'
assert_blocked 'pnpm vercel ls'
assert_blocked 'pnpm -w supabase db push'
assert_blocked 'yarn vercel ls'
assert_blocked 'bunx supabase@latest db push'
assert_blocked 'pnpm sentry-cli releases list'
assert_blocked '/opt/homebrew/bin/vercel ls'
assert_blocked 'arkira client exec . -- vercel ls && vercel ls'
assert_blocked 'git status; supabase db push'
assert_blocked 'echo x | clerk apps list'
assert_blocked 'echo $(vercel whoami)'
assert_blocked 'VERCEL_ORG_ID=x vercel ls'
assert_blocked 'sentry-cli releases list'
assert_blocked 'vercel ls' "$client_repo/sub"
assert_blocked "$(printf 'git status\nvercel ls')"

assert_blocked 'git log --grep="vercel|supabase" | vercel ls'

assert_silent 'git log --grep="vercel|supabase"'
assert_silent "git log --grep='vercel; supabase db push'"
assert_silent 'arkira client exec . -- vercel ls'
assert_silent 'bin/arkira client exec . -- npx supabase@latest db push'
assert_silent 'git log --grep vercel'
assert_silent 'ls supabase/migrations'
assert_silent 'git status'
assert_silent 'pnpm run build'
assert_silent 'pnpm install'
assert_silent 'yarn install'
assert_silent 'vercel ls' "$plain_repo"
assert_silent 'vercel ls' "$client_repo" Read

token_output="$(run_hook "$client_repo" 'vercel deploy --token placeholder-secret-123')"
if jq -e '.decision == "block"' <<< "$token_output" >/dev/null 2>&1 \
  && [[ "$token_output" != *placeholder-secret-123* ]]; then
  printf 'PASS block reason omits arguments\n'; pass=$((pass + 1))
else
  printf 'FAIL block reason omits arguments: %s\n' "$token_output"; fail=$((fail + 1))
fi

broken_repo="$tmp/broken"
mkdir -p "$broken_repo/.arkira"
git -C "$broken_repo" init -q
printf '{not json\n' > "$broken_repo/.arkira/client.json"
broken_output="$(run_hook "$broken_repo" 'supabase db push')"
if jq -e '.decision == "block" and (.reason | contains("repair .arkira/client.json"))' <<< "$broken_output" >/dev/null 2>&1; then
  printf 'PASS broken manifest blocks\n'; pass=$((pass + 1))
else
  printf 'FAIL broken manifest blocks: %s\n' "$broken_output"; fail=$((fail + 1))
fi
assert_silent 'git status' "$broken_repo"

for manifest in hooks.json codex-hooks.json; do
  count="$(jq -r '
    [.hooks.PreToolUse[]? | select(.matcher == "Bash") | .hooks[]? |
      select(.command == "bash \"${CLAUDE_PLUGIN_ROOT}/hooks/client-login-guard.sh\"" and .timeout == 10)]
    | length' "$plugin_root/hooks/$manifest" 2>/dev/null)"
  if [ "$count" = 1 ]; then
    printf 'PASS %s registers the guard\n' "$manifest"; pass=$((pass + 1))
  else
    printf 'FAIL %s registers the guard: %s\n' "$manifest" "${count:-unreadable}"; fail=$((fail + 1))
  fi
done

malformed_output="$(printf 'not json' | bash "$hook" 2>/dev/null)"
if [ -z "$malformed_output" ]; then
  printf 'PASS malformed payload\n'; pass=$((pass + 1))
else
  printf 'FAIL malformed payload: %s\n' "$malformed_output"; fail=$((fail + 1))
fi

printf '\nclient login guard: %d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
