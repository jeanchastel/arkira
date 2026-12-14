#!/usr/bin/env bash
# Tests for local-db-audit.sh
set -uo pipefail

plugin_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
audit="$plugin_root/ai-engineering/scripts/local-db-audit.sh"
pass=0
fail=0

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

git_quiet() { git -c user.name=test -c user.email=test@example.invalid "$@" >/dev/null 2>&1; }

# make_repo <dir> <project_id> <api> <db> <shadow> [untracked|ignored]
# An empty port leaves that key out of config.toml.
make_repo() {
  local dir="$1" id="$2" api="$3" db="$4" shadow="$5" mode="${6:-}"
  mkdir -p "$dir/supabase"
  {
    printf 'project_id = "%s"\n\n[api]\nenabled = true\n' "$id"
    [ -n "$api" ] && printf 'port = %s\n' "$api"
    printf '\n[api.tls]\nenabled = false\n\n[db]\n'
    [ -n "$db" ] && printf 'port = %s\n' "$db"
    [ -n "$shadow" ] && printf 'shadow_port = %s\n' "$shadow"
    printf '\n[db.pooler]\nport = 54329\n\n[studio]\nport = 54323\n'
  } > "$dir/supabase/config.toml"
  git_quiet init -q "$dir"
  case "$mode" in
    untracked) git_quiet -C "$dir" commit -q --allow-empty -m init ;;
    ignored)
      printf 'supabase/config.toml\n' > "$dir/.gitignore"
      git_quiet -C "$dir" add .gitignore
      git_quiet -C "$dir" commit -q -m init ;;
    *)
      git_quiet -C "$dir" add supabase/config.toml
      git_quiet -C "$dir" commit -q -m init ;;
  esac
}

# run_case <name> <expected exit> <root> [expected pattern...]
# Each pattern is an extended regex that must match a line of the output.
run_case() {
  local name="$1" want="$2" root="$3"
  shift 3
  local out code ok=1 pattern
  out="$(bash "$audit" "$root" 2>&1)"
  code=$?
  [ "$code" = "$want" ] || ok=0
  for pattern in "$@"; do
    printf '%s\n' "$out" | grep -Eq -- "$pattern" || ok=0
  done
  if [ "$ok" = 1 ]; then
    pass=$((pass + 1))
    echo "PASS: $name"
  else
    fail=$((fail + 1))
    echo "FAIL: $name (exit $code, want $want)"
    printf '%s\n' "$out" | sed 's/^/  | /'
  fi
}

# clean block: two repos, each with its own block and project_id
make_repo "$tmp/clean/alpha" alpha 54521 54522 54520
make_repo "$tmp/clean/beta" beta 54721 54722 54720
run_case "clean blocks pass" 0 "$tmp/clean" \
  "alpha +alpha +54521 +54522 +54520 +ok$" \
  "beta +beta +54721 +54722 +54720 +ok$"

# default ports: a port in 54320-54329, or a missing port the CLI fills in
make_repo "$tmp/default/inblock" inblock 54321 54322 54320
make_repo "$tmp/default/missing" missing 55021 "" 55020
run_case "default ports flagged" 1 "$tmp/default" \
  "inblock .*DEFAULT" \
  "missing +missing +55021 +- +55020 +DEFAULT$"

# port collision across two repos
make_repo "$tmp/port/alpha" alpha 54521 54522 54520
make_repo "$tmp/port/beta" beta 54721 54522 54720
run_case "port collision flagged" 1 "$tmp/port" \
  "alpha .*COLLISION" \
  "beta .*COLLISION"

# project_id collision across two repos
make_repo "$tmp/id/alpha" shared 54521 54522 54520
make_repo "$tmp/id/beta" shared 54721 54722 54720
run_case "project_id collision flagged" 1 "$tmp/id" \
  "alpha +shared .*COLLISION" \
  "beta +shared .*COLLISION"

# two worktrees of one repo count once
make_repo "$tmp/worktree/alpha" alpha 54521 54522 54520
git_quiet -C "$tmp/worktree/alpha" worktree add -q "$tmp/worktree/alpha-feature" -b feature
run_case "worktrees of one repo count once" 0 "$tmp/worktree" \
  "alpha +alpha +54521 +54522 +54520 +ok$"
rows="$(bash "$audit" "$tmp/worktree" | grep -c ' ok$')"
if [ "$rows" = 1 ]; then
  pass=$((pass + 1)); echo "PASS: worktrees print one row"
else
  fail=$((fail + 1)); echo "FAIL: worktrees print one row (got $rows)"
fi

# untracked or gitignored config
make_repo "$tmp/untracked/loose" loose 54521 54522 54520 untracked
make_repo "$tmp/untracked/hidden" hidden 54721 54722 54720 ignored
run_case "untracked and ignored config flagged" 1 "$tmp/untracked" \
  "loose .*UNTRACKED$" \
  "hidden .*UNTRACKED$"

echo "local-db-audit: $pass passed, $fail failed"
[ "$fail" = 0 ]
