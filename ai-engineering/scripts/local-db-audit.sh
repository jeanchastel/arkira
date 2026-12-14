#!/usr/bin/env bash
# Read-only audit of local Supabase port blocks across repos on this machine.
#
# Usage: local-db-audit.sh [root...]   (default root: ~/Workspace/development)
#
# Finds supabase/config.toml under each root and prints one row per repo:
# path, project_id, [api] port, [db] port, [db] shadow_port, findings.
# Worktrees of one repo share a git common dir and count once; the main
# checkout's config wins when it has one.
#
# Findings (exit 1 on any):
#   DEFAULT    a port is missing or inside the CLI default block 54320-54329
#   COLLISION  another repo uses the same port or project_id
#   UNTRACKED  config.toml is not tracked by git, or matches a .gitignore rule
#
# It writes nothing and allocates nothing. Pick the next free block of ten
# from the report by hand.
set -euo pipefail

if [ "$#" -eq 0 ]; then
  set -- "$HOME/Workspace/development"
fi

# Prints: project_id api db shadow (tab-separated, "-" when missing).
read_ports() {
  awk '
    /^[[:space:]]*\[/ { section = $0; gsub(/[][[:space:]]/, "", section); next }
    {
      line = $0; sub(/#.*/, "", line)
      if (!match(line, /^[[:space:]]*[a-z_]+[[:space:]]*=/)) next
      key = line; sub(/[[:space:]]*=.*/, "", key); gsub(/[[:space:]]/, "", key)
      value = line; sub(/^[^=]*=[[:space:]]*/, "", value); gsub(/["[:space:]]/, "", value)
      if (section == "" && key == "project_id") id = value
      else if (section == "api" && key == "port") api = value
      else if (section == "db" && key == "port") db = value
      else if (section == "db" && key == "shadow_port") shadow = value
    }
    END {
      printf "%s\t%s\t%s\t%s\n", (id == "" ? "-" : id), (api == "" ? "-" : api),
        (db == "" ? "-" : db), (shadow == "" ? "-" : shadow)
    }
  ' "$1"
}

# One line per config: common_dir, rank (0 = main checkout), path, tracked, ports.
collect() {
  local root config dir common gitdir rank tracked
  for root in "$@"; do
    [ -d "$root" ] || { echo "local-db-audit: no such directory: $root" >&2; continue; }
    find "$root" -name node_modules -prune -o -path '*/supabase/config.toml' -type f -print
  done | while IFS= read -r config; do
    dir="$(cd "$(dirname "$config")/.." && pwd -P)"
    rank=1
    tracked=no
    if common="$(git -C "$dir" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"; then
      gitdir="$(git -C "$dir" rev-parse --path-format=absolute --git-dir)"
      [ "$gitdir" = "$common" ] && rank=0
      if git -C "$dir" ls-files --error-unmatch supabase/config.toml >/dev/null 2>&1 &&
        ! git -C "$dir" check-ignore -q --no-index supabase/config.toml; then
        tracked=yes
      fi
    else
      common="$dir"
    fi
    printf '%s\t%s\t%s\t%s\t%s\n' "$common" "$rank" "$dir" "$tracked" "$(read_ports "$config")"
  done
}

collect "$@" | sort -t "$(printf '\t')" -k1,1 -k2,2n -k3,3 | awk -F '\t' '
  $1 != last { last = $1; n++; path[n] = $3; tracked[n] = $4; id[n] = $5
               port[n, 1] = $6; port[n, 2] = $7; port[n, 3] = $8 }
  END {
    for (i = 1; i <= n; i++) {
      if (id[i] != "-") ids[id[i]]++
      for (k = 1; k <= 3; k++) {
        p = port[i, k]
        if (p != "-" && !((i, p) in mine)) { mine[i, p] = 1; users[p]++ }
      }
    }
    printf "%-60s %-24s %-6s %-6s %-6s %s\n", "REPO", "PROJECT_ID", "API", "DB", "SHADOW", "FINDINGS"
    for (i = 1; i <= n; i++) {
      deflt = 0; clash = (id[i] != "-" && ids[id[i]] > 1)
      for (k = 1; k <= 3; k++) {
        p = port[i, k]
        if (p == "-" || (p >= 54320 && p <= 54329)) deflt = 1
        else if (users[p] > 1) clash = 1
      }
      found = ""
      if (deflt) found = found " DEFAULT"
      if (clash) found = found " COLLISION"
      if (tracked[i] != "yes") found = found " UNTRACKED"
      if (found == "") found = " ok"; else bad = 1
      printf "%-60s %-24s %-6s %-6s %-6s %s\n", path[i], id[i], port[i, 1], port[i, 2], port[i, 3], substr(found, 2)
    }
    exit bad
  }
'
