---
description: Inspect, test, or change Arkira role providers
argument-hint: status|doctor|test|set|reset (set and reset need the user flag)
allowed-tools: Bash
---

# Arkira role management

Run `${CLAUDE_PLUGIN_ROOT}/ai-engineering/runtime/role-manage.sh` with the exact user arguments.
`status`, `doctor`, and `test` are read-only. Status reports configured provider, model, effort,
authentication, RTK path, automatic Claude-hook health, and measured savings when the RTK ledger is
readable. Doctor fails when a configured RTK hook cannot resolve the PATH binary. When RTK is not
installed, status and doctor report it as optional and unavailable and still succeed.
The harness owns roles and models. The only override is per machine: `~/.arkira/roles.json`.
`set --user <role> <provider> [model]` validates the full role configuration before writing. Omit
the model or pass `default` to use the adapter or provider default. Before `set --user` replaces a
malformed file, it keeps one copy as `~/.arkira/roles.json.corrupt`. `reset --user` removes the file
so the catalog applies. `set` or `reset` without `--user` fails. The harness does not read a
repository `.arkira/roles.json`. Status, doctor, and dispatch fail and name that file until you
delete it.
Status begins with the active source: `user` or `catalog`. Show the script output verbatim and do not invoke a provider prompt.
