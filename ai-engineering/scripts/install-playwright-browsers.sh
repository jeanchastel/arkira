#!/usr/bin/env bash
set -euo pipefail

die() {
  printf 'FAIL: %s\n' "$1" >&2
  exit 1
}

has_playwright_dependency() {
  node - package.json <<'NODE'
const fs = require("fs");
let value;
try { value = JSON.parse(fs.readFileSync(process.argv[2], "utf8")); }
catch { process.exit(1); }
const dependencies = [value.dependencies, value.devDependencies];
process.exit(dependencies.some((group) => group && Object.prototype.hasOwnProperty.call(group, "@playwright/test")) ? 0 : 1);
NODE
}

select_package_manager() {
  local lock_entry lock_path lock_manager lock_count=0 selected_manager=""
  local lockfiles=(
    "pnpm-lock.yaml:pnpm"
    "yarn.lock:yarn"
    "package-lock.json:npm"
    "npm-shrinkwrap.json:npm"
  )

  for lock_entry in "${lockfiles[@]}"; do
    lock_path=${lock_entry%%:*}
    lock_manager=${lock_entry#*:}
    if [[ -e "$lock_path" || -L "$lock_path" ]]; then
      lock_count=$((lock_count + 1))
      selected_manager=$lock_manager
    fi
  done

  [[ "$lock_count" -eq 1 ]] || die "Playwright browser installation requires exactly one supported lockfile."
  printf '%s\n' "$selected_manager"
}

if [[ ! -f package.json ]]; then
  printf 'Skipping Playwright browser installation: package.json is absent.\n'
  exit 0
fi

if ! has_playwright_dependency; then
  printf 'Skipping Playwright browser installation: package.json does not declare @playwright/test.\n'
  exit 0
fi

manager="$(select_package_manager)"
case "$manager" in
  pnpm) playwright=(pnpm exec playwright) ;;
  npm) playwright=(npm exec -- playwright) ;;
  yarn) playwright=(yarn playwright) ;;
  *) die "Unsupported package manager: $manager" ;;
esac

if [[ -n "${PLAYWRIGHT_BROWSERS_PATH:-}" ]]; then
  printf 'Using caller-provided PLAYWRIGHT_BROWSERS_PATH=%s\n' "$PLAYWRIGHT_BROWSERS_PATH"
else
  printf 'Using Playwright default external browser cache.\n'
fi

printf 'Resolved Playwright version: '
"${playwright[@]}" --version

if [[ "$#" -eq 0 ]]; then
  browsers=(chromium)
else
  browsers=("$@")
fi

install_args=(install "${browsers[@]}")
if [[ "${ARKIRA_PLAYWRIGHT_HEADED:-}" != 1 ]]; then
  for browser in "${browsers[@]}"; do
    if [[ "$browser" == chromium ]]; then
      install_args+=(--only-shell)
      break
    fi
  done
fi

# --with-deps runs apt-get update. Linux uses it unless the image already carries the packages
# (ARKIRA_PLAYWRIGHT_DEPS=1, set by the arkira-mac runner image).
add_with_deps() {
  install_args+=(--with-deps)
  if [[ "${GITHUB_ACTIONS:-}" == true ]]; then
    sudo rm -f -- \
      /etc/apt/sources.list.d/google-chrome.list \
      /etc/apt/sources.list.d/google-chrome.list.save
  fi
}

install_with_retry() {
  local attempt
  status=1
  for attempt in 1 2 3; do
    printf 'Playwright browser install attempt %s of 3.\n' "$attempt"
    if "${playwright[@]}" "${install_args[@]}"; then
      status=0
    else
      status=$?
    fi
    printf 'Attempt %s of 3 exited with status %s.\n' "$attempt" "$status"
    [[ "$status" -eq 0 ]] && break
    [[ "$attempt" -eq 3 ]] || sleep 1
  done
}

# Prints the first executable in an installed browser directory that ldd says lacks a library.
# The browser's own directories go on LD_LIBRARY_PATH, as its launcher sets them.
# Known limit: PLAYWRIGHT_BROWSERS_PATH=0 (package-local browsers) finds nothing here and skips; no fleet repo uses it.
missing_library() {
  local root="${PLAYWRIGHT_BROWSERS_PATH:-${XDG_CACHE_HOME:-$HOME/.cache}/ms-playwright}"
  local browser dir libs file out
  for browser in "${browsers[@]}"; do
    for dir in "$root/$browser"*; do
      [[ -d "$dir" ]] || continue
      libs="$(find "$dir" -type d | paste -sd: -)"
      while IFS= read -r file; do
        out="$(LD_LIBRARY_PATH="$libs" ldd "$file" 2>/dev/null || true)"
        if [[ "$out" == *"not found"* ]]; then
          printf '%s\n' "$file"
          return 0
        fi
      done < <(find "$dir" -type f -perm -100)
    done
  done
  return 1
}

deps_baked=0
if [[ "$(uname -s)" == Linux ]]; then
  if [[ "${ARKIRA_PLAYWRIGHT_DEPS:-}" == 1 ]]; then
    deps_baked=1
    printf 'The image carries the system packages (ARKIRA_PLAYWRIGHT_DEPS=1), so no --with-deps.\n'
  else
    add_with_deps
  fi
fi

install_with_retry
[[ "$status" -eq 0 ]] || exit "$status"

if [[ "$deps_baked" -eq 1 ]] && missing="$(missing_library)"; then
  printf 'ldd reports a missing library for %s; installing again with --with-deps.\n' "$missing"
  add_with_deps
  "${playwright[@]}" "${install_args[@]}" || exit $?
fi
printf 'Installed Playwright browsers: %s\n' "${browsers[*]}"
