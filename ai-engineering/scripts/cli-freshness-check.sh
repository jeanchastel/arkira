#!/usr/bin/env bash
# Detect and report first-party CLI updates. Applies upgrades only in --apply mode.
#
# Modes:
#   --report    read-only: prints full table and warns on stale apply history.
#   --apply     installs tracked updates and records apply attempts.
#
# Gated by the cli_version_freshness switch (default true).
set -uo pipefail

# --- skip knob (tests) -------------------------------------------------
[ -n "${ARKIRA_CLI_FRESHNESS_SKIP:-}" ] && exit 0

MODE="report"
case "${1:-}" in
  ''|--report) MODE="report" ;;
  --apply) MODE="apply" ;;
  *) printf 'usage: cli-freshness-check.sh [--report|--apply]\n' >&2; exit 2 ;;
esac

HOME_DIR="${ARKIRA_CLI_FRESHNESS_HOME:-$HOME}"
NOW_OVERRIDE="${ARKIRA_CLI_FRESHNESS_NOW:-}"
[ -n "${ARKIRA_CLI_FRESHNESS_PATH_BIN:-}" ] && PATH="$ARKIRA_CLI_FRESHNESS_PATH_BIN:$PATH"

PROBE_TIMEOUT_SECONDS=30
MUTATE_TIMEOUT_SECONDS=180

command -v jq >/dev/null 2>&1 || exit 0

# shellcheck disable=SC1091  # Resolved relative to this script at execution.
. "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)/../runtime/role-runtime.sh"

run_with_timeout() {  # run_with_timeout <seconds> <command...>; prints stdout on success
  local timeout_seconds=$1 stdout_path stderr_path status
  shift
  stdout_path="$(mktemp "${TMPDIR:-/tmp}/arkira-hook.out.XXXXXX")" || return 1
  stderr_path="$(mktemp "${TMPDIR:-/tmp}/arkira-hook.err.XXXXXX")" || { rm -f -- "$stdout_path"; return 1; }
  arkira_run_with_timeout "$stdout_path" "$stderr_path" "$timeout_seconds" /dev/null "$@"
  status=$?
  [ "$status" -ne 0 ] || cat "$stdout_path"
  rm -f -- "$stdout_path" "$stderr_path"
  return "$status"
}
run_keep_output() {  # run_keep_output <seconds> <command...>; prints stdout and stderr whatever the status
  local timeout_seconds=$1 stdout_path stderr_path status
  shift
  stdout_path="$(mktemp "${TMPDIR:-/tmp}/arkira-hook.out.XXXXXX")" || return 1
  stderr_path="$(mktemp "${TMPDIR:-/tmp}/arkira-hook.err.XXXXXX")" || { rm -f -- "$stdout_path"; return 1; }
  arkira_run_with_timeout "$stdout_path" "$stderr_path" "$timeout_seconds" /dev/null "$@"
  status=$?
  cat "$stdout_path" "$stderr_path"
  rm -f -- "$stdout_path" "$stderr_path"
  return "$status"
}

now_epoch() { [ -n "$NOW_OVERRIDE" ] && { echo "$NOW_OVERRIDE"; return; }; date +%s; }
now_iso() {
  local e; e="$(now_epoch)"
  date -u -r "$e" +%Y-%m-%dT%H:%M:%SZ 2>/dev/null \
    || date -u -d "@$e" +%Y-%m-%dT%H:%M:%SZ 2>/dev/null \
    || date -u +%Y-%m-%dT%H:%M:%SZ
}
iso_to_epoch() {  # iso_to_epoch <iso>; prints epoch or 0
  [ -n "$1" ] || { echo 0; return; }
  date -u -j -f '%Y-%m-%dT%H:%M:%SZ' "$1" +%s 2>/dev/null \
    || date -u -d "$1" +%s 2>/dev/null \
    || echo 0
}

# --- switch gate -------------------------------------------------------
project_dir="${CLAUDE_PROJECT_DIR:-$PWD}"
cfg=""
[ -f "$project_dir/.arkira/config.json" ] && cfg="$project_dir/.arkira/config.json"
[ -z "$cfg" ] && [ -f "$HOME_DIR/.arkira/config.json" ] && cfg="$HOME_DIR/.arkira/config.json"
if [ -n "$cfg" ]; then
  val="$(jq -r 'if (.switches | type == "object") and (.switches | has("cli_version_freshness")) then .switches.cli_version_freshness else "unset" end' "$cfg" 2>/dev/null || echo unset)"
  [ "$val" = "false" ] && exit 0
fi
# unset / no config -> default true -> proceed

cache_dir="$HOME_DIR/.arkira"

# --- tracked tools -----------------------------------------------------
# Each row: tool|channel|package
#   npm     -> installed via `<tool> --version`, latest via `npm view`
#   native  -> a tool with its own installer that also publishes to npm: the
#              npm registry is the version oracle, but the resolved binary may
#              be owned by either installer and must be upgraded by its own
#   brew    -> latest via `brew` probes; upgrades only when its formula owns the binary
#   script  -> a binary its own install.sh updates (codebase-memory-mcp): latest
#              is the newest GitHub release of <package>; owned only when that
#              install.sh sits beside the resolved binary
#   system  -> report only, no latest probe (e.g. Apple git)
#   absent  -> report only
# Apply mode upgrades a row only when the declared channel's package manager
# owns the resolved executable (see declared_owner) and the gap is same-major
# ("safe"). A tool the declared manager does not own, or that needs a major
# bump, reports as "manual" and is never mutated automatically.
TOOLS=(
  "vercel|npm"
  "supabase|brew|supabase/tap/supabase"
  "claude|native|@anthropic-ai/claude-code"
  "codex|npm|@openai/codex"
  "gh|brew"
  "node|brew"
  "rtk|brew"
  "kubectl|brew|kubernetes-cli"
  "pnpm|npm"
  "git|system"
  "bun|absent"
  "wrangler|npm"
  "codebase-memory-mcp|script|DeusData/codebase-memory-mcp"
)

# --- brew outdated snapshot ---------------------------------------------
brew_outdated_json=""
brew_available() { command -v brew >/dev/null 2>&1; }
load_brew_outdated() {
  brew_available || { brew_outdated_json='{"formulae":[]}' ; return; }
  brew_outdated_json="$(run_with_timeout "$PROBE_TIMEOUT_SECONDS" brew outdated --json=v2 --formula 2>/dev/null || echo '{"formulae":[]}')"
}
brew_latest() {  # brew_latest <formula>; prints current_version or empty
  local v
  v="$(printf '%s' "$brew_outdated_json" \
    | jq -r --arg n "$1" '.formulae[]? | select(.name==$n or .full_name==$n) | .current_version // empty' 2>/dev/null \
    | head -1)"
  [ -n "$v" ] && { printf '%s' "$v"; return; }
  # brew outdated lists nothing for a formula that is already current, which is
  # why a current tool previously reported unknown.
  brew_available || return 0
  run_with_timeout "$PROBE_TIMEOUT_SECONDS" brew info --json=v2 --formula "$1" 2>/dev/null \
    | jq -r '.formulae[0].versions.stable // empty' 2>/dev/null | head -1
}

# --- version helpers ---------------------------------------------------
clean_ver() {  # strip a leading v and any trailing junk; first dotted number
  printf '%s' "$1" | tr -d ' \t\r' | sed 's/^v//' | grep -Eo '[0-9]+(\.[0-9]+)*' | head -1
}
semver() {  # semver <raw>; like clean_ver but keeps a -prerelease suffix
  printf '%s' "$1" | tr -d ' \t\r' | sed 's/^v//' | grep -Eo '[0-9]+(\.[0-9]+)*(-[0-9A-Za-z.-]+)?' | head -1
}
pre_lt() {  # pre_lt <a> <b>; true when SemVer prerelease a ranks below b
  local IFS=. LC_ALL=C a b n i x y
  read -ra a <<< "$1"; read -ra b <<< "$2"
  n=${#a[@]}; [ "${#b[@]}" -lt "$n" ] && n=${#b[@]}
  for ((i = 0; i < n; i++)); do
    x="${a[i]}"; y="${b[i]}"; [ "$x" = "$y" ] && continue
    case "$x" in ''|*[!0-9]*) ;; *) case "$y" in ''|*[!0-9]*) return 0 ;; *) [ "${#x}" -ne "${#y}" ] && { [ "${#x}" -lt "${#y}" ]; return; }; [[ "$x" < "$y" ]]; return ;; esac ;; esac
    case "$y" in ''|*[!0-9]*) ;; *) return 1 ;; esac
    [[ "$x" < "$y" ]]; return
  done
  [ "${#a[@]}" -lt "${#b[@]}" ]
}
ver_gap() {  # ver_gap <installed> <latest>; prints current|safe|major|unknown
  # A -prerelease suffix ranks below its release, so 1.2.0-beta.1 -> 1.2.0 is safe.
  local i l ic lc ip lp im lm; i="$1"; l="$2"
  { [ -n "$i" ] && [ -n "$l" ]; } || { echo unknown; return; }
  [ "$i" = "$l" ] && { echo current; return; }
  ic="${i%%-*}"; lc="${l%%-*}"; ip="${i#"$ic"}"; lp="${l#"$lc"}"
  im="${ic%%.*}"; lm="${lc%%.*}"
  case "$im" in ''|*[!0-9]*) echo unknown; return ;; esac
  case "$lm" in ''|*[!0-9]*) echo unknown; return ;; esac
  if [ "$lm" -gt "$im" ]; then echo major; return; fi
  if [ "$lm" -lt "$im" ]; then echo current; return; fi
  if [ "$ic" = "$lc" ]; then
    if [ -z "$lp" ]; then echo safe; return; fi
    if [ -z "$ip" ]; then echo current; return; fi
    if pre_lt "${ip#-}" "${lp#-}"; then echo safe; else echo current; fi
    return
  fi
  if [ "$(printf '%s\n%s\n' "$ic" "$lc" | sort -V | tail -1)" = "$lc" ]; then
    echo safe
  else
    echo current
  fi
}

installed_ver() {  # installed_ver <tool>; prints cleaned version or empty
  command -v "$1" >/dev/null 2>&1 || return 0
  local raw
  case "$1" in
    kubectl)
      raw="$("$1" version --client -o json 2>/dev/null \
        | jq -r '.clientVersion.gitVersion // empty' 2>/dev/null || true)"
      ;;
    *) raw="$($1 --version 2>/dev/null | head -1 || true)" ;;
  esac
  clean_ver "$raw"
}

latest_ver() {  # latest_ver <tool> <channel>; prints cleaned version or empty
  case "$2" in
    npm|absent|native)
      command -v npm >/dev/null 2>&1 || return 0
      clean_ver "$(run_with_timeout "$PROBE_TIMEOUT_SECONDS" npm view "$1" version 2>/dev/null || true)"
      ;;
    brew)
      clean_ver "$(brew_latest "$1")"
      ;;
    script)
      command -v gh >/dev/null 2>&1 || return 0
      clean_ver "$(run_with_timeout "$PROBE_TIMEOUT_SECONDS" gh api "repos/$1/releases/latest" --jq .tag_name 2>/dev/null || true)"
      ;;
    system) : ;;
  esac
}

# --- ownership verification ---------------------------------------------
# A binary resolving on PATH is not proof that its declared package manager
# owns it: gh, node, and others are commonly installed by user-local or
# version-manager tooling instead. Apply mode must confirm the declared
# manager actually installed the resolved executable before mutating it, or
# it can create a shadow copy alongside the real one.
canonical_path() {  # canonical_path <path>; prints the resolved real path or empty
  perl -MCwd=abs_path -e 'my $path = abs_path($ARGV[0]); print $path if defined $path' -- "$1" 2>/dev/null
}

resolved_package() {  # resolved_package <tool> <channel> <package> <installed>
  local tool="$1" channel="$2" package="$3" installed="$4" major
  if [ "$tool" = "node" ] && [ "$channel" = "brew" ]; then
    # Homebrew pins node to a major-versioned formula (node@24, not node).
    # Resolving against the generic "node" formula would let a same-major
    # apply become a major jump the next time Homebrew's default bumps.
    major="${installed%%.*}"
    case "$major" in ''|*[!0-9]*) return 1 ;; esac
    printf 'node@%s' "$major"
    return 0
  fi
  printf '%s' "$package"
}

npm_owns_tool() {  # npm_owns_tool <tool> <package>
  local executable npm_root package_root
  command -v npm >/dev/null 2>&1 || return 1
  executable="$(canonical_path "$(command -v "$1")")"
  npm_root="$(run_with_timeout "$PROBE_TIMEOUT_SECONDS" npm root -g 2>/dev/null || true)"
  package_root="$(canonical_path "$npm_root/$2")"
  [ -n "$executable" ] && [ -n "$package_root" ] || return 1
  case "$executable" in "$package_root"/*) return 0 ;; esac
  return 1
}

brew_owns_tool() {  # brew_owns_tool <tool> <formula>
  local executable listed listed_path
  brew_available || return 1
  executable="$(canonical_path "$(command -v "$1")")"
  [ -n "$executable" ] || return 1
  listed="$(run_with_timeout "$PROBE_TIMEOUT_SECONDS" brew list --formula "$2" 2>/dev/null || true)"
  while IFS= read -r listed_path; do
    [ -n "$listed_path" ] || continue
    [ "$(canonical_path "$listed_path")" = "$executable" ] && return 0
  done <<< "$listed"
  return 1
}

native_owns_tool() {  # native_owns_tool <tool>
  local executable home
  executable="$(canonical_path "$(command -v "$1")")"
  home="$(canonical_path "$HOME_DIR")"
  [ -n "$executable" ] && [ -n "$home" ] || return 1
  case "$executable" in "$home"/.local/share/"$1"/versions/*) return 0 ;; esac
  return 1
}

script_dir() {  # script_dir <tool>; prints the resolved binary's dir when install.sh sits beside it
  local executable dir
  executable="$(canonical_path "$(command -v "$1")")"
  [ -n "$executable" ] || return 1
  dir="$(dirname -- "$executable")"
  [ -f "$dir/install.sh" ] || return 1
  printf '%s' "$dir"
}

declared_owner() {  # declared_owner <tool> <channel> <package>
  case "$2" in
    npm) npm_owns_tool "$1" "$3" ;;
    brew) brew_owns_tool "$1" "$3" ;;
    # A native-channel tool ships both ways. Either installer owning the
    # resolved binary is proof enough to upgrade it in place.
    native) native_owns_tool "$1" || npm_owns_tool "$1" "$3" ;;
    script) script_dir "$1" >/dev/null ;;
    *) return 1 ;;
  esac
}

# --- Claude Code plugins ------------------------------------------------
# Enabled user-scope plugins, compared against the marketplace manifests that
# `claude plugin marketplace update` refreshes. Codex plugins are left alone:
# Codex refreshes its own marketplaces.
plugin_latest() {  # plugin_latest <name> <marketplace>; prints version or empty
  local manifest="$HOME_DIR/.claude/plugins/marketplaces/$2/.claude-plugin/marketplace.json" entry v src repo ref
  [ -f "$manifest" ] || return 0
  entry="$(jq -c --arg n "$1" '[.plugins[]? | select(.name==$n)][0] // empty' "$manifest" 2>/dev/null)"
  [ -n "$entry" ] || return 0
  v="$(jq -r '.version // empty' <<< "$entry")"
  if [ -z "$v" ]; then
    src="$(jq -r '.source | strings' <<< "$entry")"
    if [ -n "$src" ]; then
      v="$(jq -r '.version // empty' \
        "$HOME_DIR/.claude/plugins/marketplaces/$2/$src/.claude-plugin/plugin.json" 2>/dev/null)"
    else
      # External source: read plugin.json from a GitHub repo (github or a
      # github.com url source). Any other source stays unknown.
      repo="$(jq -r '.source | objects | if .source == "github" then .repo
        elif .source == "url" then (.url // "" | capture("^(https?://(www\\.)?|ssh://git@|git@)github\\.com[/:](?<r>[^/]+/[^/]+?)(\\.git)?/?$").r)
        else empty end // empty' <<< "$entry" 2>/dev/null)"
      # A sha pin wins over ref: updating reinstalls the pinned commit.
      ref="$(jq -r '.source | objects | .sha // .ref // empty' <<< "$entry")"
      if [ -n "$repo" ] && command -v gh >/dev/null 2>&1; then
        v="$(run_with_timeout "$PROBE_TIMEOUT_SECONDS" gh api \
          "repos/$repo/contents/.claude-plugin/plugin.json${ref:+?ref=$ref}" \
          -H 'Accept: application/vnd.github.raw' 2>/dev/null | jq -r '.version // empty' 2>/dev/null)"
      fi
    fi
  fi
  semver "$v"
}

plugin_rows() {  # prints id|installed|latest|gap per enabled user plugin; returns 1 after one skip line
  local list id inst latest
  command -v claude >/dev/null 2>&1 || { printf 'Claude Code plugins: claude not found; skipped.\n'; return 1; }
  run_with_timeout "$MUTATE_TIMEOUT_SECONDS" claude plugin marketplace update >/dev/null 2>&1 \
    || { printf 'Claude Code plugins: marketplace update failed or timed out; skipped.\n'; return 1; }
  list="$(run_with_timeout "$PROBE_TIMEOUT_SECONDS" claude plugin list 2>/dev/null)" \
    || { printf 'Claude Code plugins: plugin list failed or timed out; skipped.\n'; return 1; }
  while IFS='|' read -r id inst; do
    [ -n "$id" ] || continue
    inst="$(semver "$inst")"
    latest="$(plugin_latest "${id%@*}" "${id#*@}")"
    printf '%s|%s|%s|%s\n' "$id" "${inst:--}" "${latest:-?}" "$(ver_gap "$inst" "$latest")"
  done < <(printf '%s\n' "$list" | awk '
    function flush() { if (id != "" && scope == "user" && status == "enabled") print id "|" ver; id = "" }
    $1 == "❯" { flush(); id = $2; ver = ""; scope = ""; status = ""; next }
    $1 == "Version:" { ver = $2 }
    $1 == "Scope:" { scope = $2 }
    $1 == "Status:" { status = $NF }
    END { flush() }')
}

# --- collect -----------------------------------------------------------
load_brew_outdated

if [ "$MODE" = "apply" ]; then
  runtime_root="${ARKIRA_RUNTIME_HOME:-${ARKIRA_ROLE_HOME:-$HOME_DIR}/.arkira/runtime}"
  # A marker blocks only while its job's owner runs; one left by a dead job would block forever.
  # shellcheck disable=SC1091  # Resolved relative to this script at execution.
  . "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)/../runtime/job-control.sh"
  for marker in "$runtime_root/active/"*.job; do
    [ -f "$marker" ] || continue
    if ARKIRA_RUNTIME_HOME="$runtime_root" job_workspace_owner_is_live "$(tr -d '[:space:]' < "$marker")"; then
      printf 'cli-freshness: an Executor job is active; not upgrading.\n' >&2
      exit 1
    fi
  done

  history="$cache_dir/cli-apply-history.jsonl"
  mkdir -p "$cache_dir" 2>/dev/null || true
  failed=0
  brew_formulas=()
  upgrade=()

  record_apply() {  # record_apply <tool> <from>
    # -c keeps the history one object per line, which is what .jsonl promises
    # and what any line-oriented reader of this file expects.
    jq -nc --arg ts "$(now_iso)" --arg t "$1" --arg f "${2:-none}" \
      '{applied_at:$ts, tool:$t, from:$f}' >> "$history" 2>/dev/null || true
  }

  for row in "${TOOLS[@]}"; do
    IFS='|' read -r tool chan pkg <<< "$row"
    [ -n "${pkg:-}" ] || pkg="$tool"
    inst="$(installed_ver "$tool")"
    [ -n "$inst" ] || continue
    case "$chan" in system|absent) continue ;; esac

    pkg="$(resolved_package "$tool" "$chan" "$pkg" "$inst" 2>/dev/null || true)"
    [ -n "$pkg" ] || continue
    declared_owner "$tool" "$chan" "$pkg" || continue
    latest="$(latest_ver "$pkg" "$chan")"
    [ "$(ver_gap "$inst" "$latest")" = "safe" ] || continue

    case "$chan" in
      npm|native)
        record_apply "$tool" "$inst"
        if [ "$chan" = native ] && native_owns_tool "$tool"; then
          # npm would install a second copy beside the native build instead of
          # upgrading the binary that PATH actually resolves.
          upgrade=("$tool" install latest)
        else
          # npm 12 skips global install scripts by default, leaving a launcher
          # in place of the native binary; allow them for this package only.
          upgrade=(npm i -g --allow-scripts="$pkg" "$pkg@latest")
        fi
        if ! run_with_timeout "$MUTATE_TIMEOUT_SECONDS" "${upgrade[@]}" >/dev/null 2>&1; then
          printf 'cli-freshness: %s upgrade failed\n' "$tool" >&2
          failed=1
        fi
        ;;
      brew)
        record_apply "$tool" "$inst"
        brew_formulas+=("$pkg")
        ;;
      script)
        record_apply "$tool" "$inst"
        # `codebase-memory-mcp update` runs this same install.sh without
        # --skip-config, which rewrites every client's MCP entries, hooks, and
        # agents. Run the installer directly so only the binary is replaced.
        dir="$(script_dir "$tool")"
        if ! run_with_timeout "$MUTATE_TIMEOUT_SECONDS" bash "$dir/install.sh" --skip-config "--dir=$dir" >/dev/null 2>&1; then
          printf 'cli-freshness: %s upgrade failed\n' "$tool" >&2
          failed=1
        fi
        ;;
      *) : ;;
    esac
  done

  # One formula per call: a batched upgrade aborts on the first failure, so one
  # stuck formula left the rest stale and the error never named it.
  if [ "${#brew_formulas[@]}" -gt 0 ] && brew_available; then
    for formula in "${brew_formulas[@]}"; do
      if ! run_with_timeout "$MUTATE_TIMEOUT_SECONDS" brew upgrade "$formula" >/dev/null 2>&1; then
        printf 'cli-freshness: brew upgrade %s failed\n' "$formula" >&2
        failed=1
      fi
    done
  fi

  if rows="$(plugin_rows)"; then
    updated=0
    while IFS='|' read -r id inst latest gap; do
      case "$gap" in safe|major) ;; *) continue ;; esac
      record_apply "plugin:$id" "$inst"
      if run_with_timeout "$MUTATE_TIMEOUT_SECONDS" claude plugin update "$id" >/dev/null 2>&1; then
        updated=1
      else
        printf 'cli-freshness: plugin %s update failed\n' "$id" >&2
        failed=1
      fi
    done <<< "$rows"
    [ "$updated" -eq 1 ] && printf 'Claude Code plugins updated; restart Claude Code to load them.\n'
  else
    printf '%s\n' "$rows"
  fi

  # skills.sh global skills. A failure here is reported, never counted against the CLI rows.
  if ! command -v npx >/dev/null 2>&1; then
    printf 'skills.sh: npx not found; skipped.\n'
  elif run_with_timeout "$MUTATE_TIMEOUT_SECONDS" npx -y skills update -g >/dev/null 2>&1; then
    printf 'skills.sh: global skills updated.\n'
  else
    printf 'skills.sh: global skills update failed or timed out.\n' >&2
  fi

  # With the CLIs current, look for a newer model and test it after its wait.
  if ! "${ARKIRA_MODEL_ADOPTION:-$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)/../runtime/model-adoption.sh}" run; then
    printf 'cli-freshness: model adoption failed\n' >&2
    failed=1
  fi

  exit "$failed"
fi

report_rows=""      # tool\tinstalled\tlatest\tgap\taction
available_safe=()   # "tool inst->latest"
held_major=()       # "tool inst->latest"

for row in "${TOOLS[@]}"; do
  IFS='|' read -r tool chan pkg <<< "$row"
  [ -n "${pkg:-}" ] || pkg="$tool"
  inst="$(installed_ver "$tool")"

  if [ -z "$inst" ]; then
    report_rows+="$tool\t-\t-\tabsent\treported\n"
    continue
  fi

  if [ "$chan" = "system" ]; then
    report_rows+="$tool\t$inst\tn/a\tcurrent\tnone\n"
    continue
  fi

  if [ "$chan" = "absent" ]; then
    latest="$(latest_ver "$pkg" "$chan")"
    [ -n "$latest" ] || latest="?"
    report_rows+="$tool\t$inst\t$latest\tmanual\tnone\n"
    continue
  fi

  pkg="$(resolved_package "$tool" "$chan" "$pkg" "$inst" 2>/dev/null || true)"
  if [ -z "$pkg" ]; then
    report_rows+="$tool\t$inst\t?\tmanual\tnone\n"
    continue
  fi

  latest="$(latest_ver "$pkg" "$chan")"
  if ! declared_owner "$tool" "$chan" "$pkg"; then
    [ -n "$latest" ] || latest="?"
    report_rows+="$tool\t$inst\t$latest\tmanual\tnone\n"
    continue
  fi

  if [ -z "$latest" ]; then
    report_rows+="$tool\t$inst\t?\tunknown\tnone\n"
    continue
  fi

  gap="$(ver_gap "$inst" "$latest")"
  action="none"

  if [ "$gap" = "safe" ]; then
    action="available"
    available_safe+=("$tool $inst->$latest")
  elif [ "$gap" = "major" ]; then
    action="available-major"
    held_major+=("$tool $inst->$latest")
  fi

  report_rows+="$tool\t$inst\t$latest\t$gap\t$action\n"
done

# --- output ------------------------------------------------------------
printf 'Arkira CLI freshness (tracked tools):\n'
printf '%b' "$report_rows" | awk -F'\t' 'NF>=4 {printf "  %-10s %-12s -> %-12s [%s]\n",$1,$2,$3,$4}'
any=0
printf '%b' "$report_rows" | grep -qE '\t(safe|major|manual)\t' && any=1
if [ "$any" -eq 0 ]; then
  printf 'All tracked CLIs current.\n'
fi

# Slurped, not tail -1: history written before the -c fix above is pretty
# printed, so the last line of those rows is a bare brace that parses as
# nothing and silently reports every run as stale.
last_apply="$(jq -s -r '[.[] | .applied_at? // empty] | last // empty' \
  "$cache_dir/cli-apply-history.jsonl" 2>/dev/null || true)"
last_epoch="$(iso_to_epoch "$last_apply")"
if [ "$last_epoch" -eq 0 ] || [ "$(( $(now_epoch) - last_epoch ))" -gt 604800 ]; then
  printf 'no CLI upgrade has been applied in over 7 days; run cli-freshness-check.sh --apply (or install the daily launchd agent in DEPENDENCIES.md).\n'
fi

# Report mode refreshes marketplace manifests only; plugin installs are untouched.
if rows="$(plugin_rows)"; then
  printf 'Claude Code plugins (enabled, user scope):\n'
  [ -n "$rows" ] || printf '  none\n'
  printf '%s\n' "$rows" | awk -F'|' 'NF>=4 {
    g = ($4 == "safe" || $4 == "major") ? "stale" : $4
    printf "  %-32s %-12s -> %-12s [%s]\n", $1, $2, $3, g }'
else
  printf '%s\n' "$rows"
fi
# skills.sh: read-only probe only. Report never runs `skills update`.
if ! command -v npx >/dev/null 2>&1; then
  printf 'skills.sh: npx not found; skipped.\n'
else
  # skills 1.9.0 omits check from --help, and exits 1 when skills can be updated.
  skills_out="$(run_keep_output "$PROBE_TIMEOUT_SECONDS" npx -y skills check -g 2>/dev/null)"; skills_rc=$?
  if grep -qi 'can be updated' <<< "$skills_out"; then
    printf 'skills.sh: global skills stale; run --apply.\n'
  elif [ "$skills_rc" -eq 0 ] && ! grep -qi 'failed to check' <<< "$skills_out"; then
    printf 'skills.sh: global skills current.\n'
  else
    printf 'skills.sh: global skills unknown (check failed or timed out).\n'
  fi
fi

exit 0
