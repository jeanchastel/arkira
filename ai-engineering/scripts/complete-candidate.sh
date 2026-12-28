#!/usr/bin/env bash
# Commit and publish an already certified candidate without operator handoffs.
set -euo pipefail

die() { printf 'complete-candidate: %s\n' "$*" >&2; exit 1; }
usage() {
  printf 'usage: complete-candidate.sh --branch <branch> (--message <text> | --message-file <path>) [--base <branch>] [--supersedes <PR-number>]... [--no-auto-merge] [--full-ci]\n' >&2
  exit 2
}

branch="" message="" message_file="" base="main" has_message=0 has_message_file=0 no_auto_merge=0 full_ci=0
supersedes=()
while [ "$#" -gt 0 ]; do
  case "$1" in
    --branch) branch=${2:-}; shift 2 ;;
    --message) message=${2:-}; has_message=1; shift 2 ;;
    --message-file) message_file=${2:-}; has_message_file=1; shift 2 ;;
    --base) base=${2:-}; shift 2 ;;
    --supersedes) supersedes+=("${2:-}"); shift 2 ;;
    --no-auto-merge) no_auto_merge=1; shift ;;
    --full-ci) full_ci=1; shift ;;
    *) usage ;;
  esac
done
[[ "$branch" =~ ^[A-Za-z0-9][A-Za-z0-9._/-]*$ && "$branch" != *..* ]] || die 'branch is invalid'
# Presence decides, so an empty value cannot slip one option past the other.
[ "$has_message$has_message_file" != 11 ] || die '--message and --message-file are mutually exclusive'
if [ "$has_message_file" = 1 ]; then
  [ -f "$message_file" ] && [ -s "$message_file" ] || die "message file is missing or empty: $message_file"
  [[ "$message_file" == /* ]] || message_file="$PWD/$message_file"
  commit_args=(-F "$message_file")
else
  [ -n "$message" ] || die 'message is required'
  # A path passed as --message once became a commit title on main.
  if [[ "$message" != *$'\n'* && ( -f "$message" || "$message" == /* ) ]]; then
    die "--message looks like a file path: $message; pass the file with --message-file"
  fi
  commit_args=(-m "$message")
fi
[[ "$base" =~ ^[A-Za-z0-9][A-Za-z0-9._/-]*$ && "$base" != *..* ]] || die 'base is invalid'
# The ${a[@]+...} form keeps an empty array legal under set -u in macOS bash 3.2.
for source_pr in ${supersedes[@]+"${supersedes[@]}"}; do
  [[ "$source_pr" =~ ^[1-9][0-9]*$ ]] || die 'supersedes value must be a positive pull request number'
done

repo="$(git rev-parse --show-toplevel 2>/dev/null)" || die 'not inside a Git repository'
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
publisher="$script_dir/create-pr.sh"
[ -x "$publisher" ] && [ ! -L "$publisher" ] || die 'create-pr helper is missing or unsafe'
git -C "$repo" diff-files --quiet || die 'unstaged changes block automatic publication'
[ -z "$(git -C "$repo" ls-files --others --exclude-standard)" ] || die 'untracked files block automatic publication'
[ -n "$(git -C "$repo" diff --cached --name-only)" ] || die 'no staged candidate to publish'

publisher_args=(--base "$base")
for source_pr in ${supersedes[@]+"${supersedes[@]}"}; do
  publisher_args+=(--supersedes "$source_pr")
done

bash "$publisher" --verify-staged "${publisher_args[@]}"
current_branch="$(git -C "$repo" branch --show-current)"
if [ "$current_branch" = "$base" ]; then
  git -C "$repo" switch -c "$branch"
elif [ "$current_branch" != "$branch" ]; then
  die "current branch '$current_branch' is not '$base' or '$branch'"
fi

git -C "$repo" commit "${commit_args[@]}"
# Only the publish call opens a pull request, so only it takes these flags.
[ "$no_auto_merge" = 0 ] || publisher_args+=(--no-auto-merge)
[ "$full_ci" = 0 ] || publisher_args+=(--full-ci)
exec bash "$publisher" "${publisher_args[@]}"
