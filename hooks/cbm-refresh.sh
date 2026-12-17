#!/usr/bin/env bash
# Stop and SessionStart: refresh the codebase-memory-mcp graph for this repo,
# then delete every graph project whose root directory is gone. The work runs
# in a detached background job, so the hook prints nothing, never blocks, and
# always exits 0. This replaces the server's own watcher (auto_watch stays off).
#
# Before it indexes, the job probes the daemon with one list_projects call
# limited to 5 seconds. On a timeout or failure it restarts the daemon once,
# logs the old pid to ${TMPDIR:-/tmp}/arkira-cbm-refresh.log, and probes again.
#
# Test knobs: ARKIRA_CBM_BIN (binary), ARKIRA_CBM_LOCK (lock dir),
# ARKIRA_CBM_FOREGROUND=1 (run the job inline instead of detaching),
# ARKIRA_CBM_DAEMON_MATCH (pgrep -f pattern for the daemon, so a test never
# matches the operator's real daemon).
set -uo pipefail

cbm="${ARKIRA_CBM_BIN:-codebase-memory-mcp}"
command -v "$cbm" >/dev/null 2>&1 || exit 0
command -v jq >/dev/null 2>&1 || exit 0
top="$(git -C "${CLAUDE_PROJECT_DIR:-$PWD}" rev-parse --show-toplevel 2>/dev/null)" || exit 0
[ -n "$top" ] || exit 0

lock="${ARKIRA_CBM_LOCK:-${TMPDIR:-/tmp}/arkira-cbm-refresh.lock}"
# A lock older than 10 minutes belongs to a job that died without cleaning up.
[ -n "$(find "$lock" -maxdepth 0 -mmin +10 2>/dev/null)" ] && rmdir "$lock" 2>/dev/null
mkdir "$lock" 2>/dev/null || exit 0

# list_projects text: unindented `key: ...` lines open a section; indented
# lines are whitespace-separated rows. projects_refs rows are `id prefix`;
# projects rows are `name root_path branch`, and root_path `@N+suffix` means
# ref N's prefix followed by suffix. Prints name<TAB>root for every row whose
# root resolves to an absolute path; anything unresolved is left out, so a
# format change never deletes.
project_roots() {
  awk '
    /^[^ \t]/ { mode = ($1 == "projects_refs:") ? "r" : ($1 == "projects:") ? "p" : ""; next }
    mode == "r" && $1 ~ /^[0-9]+$/ && NF >= 2 { ref[$1 + 0] = $2; next }
    mode == "p" && NF >= 2 { rows++; pname[rows] = $1; proot[rows] = $2 }
    END {
      for (i = 1; i <= rows; i++) {
        r = proot[i]
        if (match(r, /^@[0-9]+\+/)) {
          id = substr(r, 2, RLENGTH - 2) + 0
          if (!(id in ref)) continue
          r = ref[id] substr(r, RLENGTH + 1)
        }
        if (pname[i] != "" && r ~ /^\//) printf "%s\t%s\n", pname[i], r
      }
    }
  '
}

# bounded <seconds> <command...>: run the command and send it TERM when the
# time runs out. macOS ships no timeout(1). Returns the command's exit status.
bounded() {
  local seconds=$1 command_pid timer_pid status
  shift
  "$@" &
  command_pid=$!
  ( sleep "$seconds"; kill "$command_pid" 2>/dev/null ) &
  timer_pid=$!
  wait "$command_pid"
  status=$?
  kill "$timer_pid" 2>/dev/null
  return "$status"
}

probe_daemon() {
  bounded 5 "$cbm" cli --json list_projects >/dev/null 2>&1
}

# Stop only the --cbm-daemon-internal process, never the per-session stdio
# shims, then start a new daemon and record the restart.
restart_daemon() {
  local match="${ARKIRA_CBM_DAEMON_MATCH:---cbm-daemon-internal}"
  local log="${TMPDIR:-/tmp}/arkira-cbm-refresh.log"
  local old_pids pid
  old_pids="$(pgrep -f -- "$match" | tr '\n' ' ')"
  old_pids="${old_pids% }"
  for pid in $old_pids; do
    kill -TERM "$pid" 2>/dev/null
  done
  # Wait up to 3 seconds. Bash kill succeeds while any listed pid is alive.
  for _ in $(seq 1 30); do
    # shellcheck disable=SC2086 # one word per pid
    kill -0 $old_pids 2>/dev/null || break
    sleep 0.1
  done
  "$cbm" daemon start
  printf '%s restarted codebase-memory daemon, old pid %s\n' \
    "$(date '+%Y-%m-%dT%H:%M:%S%z')" "${old_pids:-none}" >> "$log"
  tail -n 200 "$log" > "$log.tmp" && mv "$log.tmp" "$log"
}

refresh() {
  local raw text name root
  if ! probe_daemon; then
    restart_daemon
    probe_daemon || return 0
  fi
  "$cbm" cli --quiet index_repository "$(jq -nc --arg p "$top" '{repo_path:$p}')"
  raw="$("$cbm" cli --json list_projects)" || return 0
  text="$(printf '%s' "$raw" | jq -r '[.. | objects | .text? | strings] | join("\n")' 2>/dev/null)"
  [ -n "$text" ] || text="$raw"
  while IFS=$'\t' read -r name root; do
    [ -d "$root" ] && continue
    "$cbm" cli --quiet delete_project "$(jq -nc --arg n "$name" '{project_name:$n}')"
  done < <(printf '%s\n' "$text" | project_roots)
}

if [ "${ARKIRA_CBM_FOREGROUND:-}" = 1 ]; then
  refresh </dev/null >/dev/null 2>&1
  rmdir "$lock" 2>/dev/null
else
  ( trap 'rmdir "$lock" 2>/dev/null' EXIT; refresh ) </dev/null >/dev/null 2>&1 &
  disown 2>/dev/null
fi
exit 0
