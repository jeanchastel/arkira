# RTK (Rust Token Killer) Standard

Status: reference. Not synced to product repos. Operator-global tooling.

RTK is an installed CLI plus a global Claude Code hook. This plugin does not
vendor, bundle, or sync it. This doc records the convention so in-repo agents
know to prefer `rtk` and how to verify it.

The CLI freshness helper reports a Homebrew-managed RTK installation and includes
it in explicit `--apply` runs. Tracking does not make RTK a repository dependency
or install it when absent.

## Daily automation

A launchd agent runs the explicit updater every day at 04:00 local time. Install
it as `DEPENDENCIES.md` describes under "Daily upgrade agent".

The updater refuses to apply updates while an Executor job's owner process is
running. The log is operator-local state and must remain outside the repository.

## What

RTK = Rust Token Killer. A token-optimizing CLI proxy that wraps common dev commands and strips
noise from their output. Resolve it with `command -v rtk`; installation paths are not stable.

## Rule

Prefer `rtk` for token-heavy dev commands.

- **Claude Code:** the global Bash hook command is exactly `rtk hook claude`, so the active PATH
  resolves the binary. It auto-rewrites commands such as `ls -la` to `rtk ls -la`.
- **Codex:** the `rtk hook codex` PreToolUse hook, installed by `rtk init -g --codex` into
  `~/.codex/hooks.json`, rewrites commands the same way. It needs one-time hook trust in Codex
  `/hooks`. Other hooks still receive the original command.
- **Agents without a hook:** call `rtk <cmd>` manually for heavy operations (build, test, grep,
  listing large trees).

## Git is excluded

git is excluded from RTK through `[hooks] exclude_commands = ["git"]` in the operator RTK config
and runs bare. RTK saved 12.7% of git input (0.12% of all RTK savings) while capping `git status`
file lists and blocking Claude Code EnterWorktree. Do not call `rtk git` manually.

## Meta commands (call `rtk` directly)

| Command | Purpose |
|---|---|
| `rtk gain` | Token savings analytics |
| `rtk gain --history` | Command usage history with savings |
| `rtk discover` | Analyze Claude Code history for missed opportunities |
| `rtk bypass <cmd>` | Run a raw command without filtering (debugging); `rtk proxy` remains an alias since RTK 1.0.0 |

## Health verification

Run `ai-engineering/runtime/role-manage.sh doctor`. When RTK is absent, doctor reports it as optional
and unavailable and does not fail the command. It fails when the PATH binary is not Rust Token
Killer, the configured Claude Bash hook hardcodes a stale path, or a live hook probe does not
rewrite the command. `status` reports the resolved path, version, hook health, and measured savings
when `rtk gain` can read the existing ledger.

Never move, delete, recreate, or reset the RTK savings database as a health repair.

## Name collision

If `rtk gain` fails, first verify `rtk --version` and the live hook probe. A ledger read failure is
separate from binary identity and must not trigger database deletion. Another binary named `rtk`
may be reachingforthejack/rtk rather than Rust Token Killer.

## Scope

Operator-global only. There is no per-repo install and no `/arkira-sync`
target. Product repos inherit the behavior through the operator's global
Claude Code hook, not through this plugin.
