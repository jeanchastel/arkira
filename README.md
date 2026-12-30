# Arkira Orchestrator

Shared engineering context, governed task execution, and reusable CI validation for
Claude Code and Codex.

## TL;DR

Arkira Orchestrator is one versioned repository of shared rules, scripts, and CI. Product
repositories do not copy any of it. They call it at the protected `stable` tag, so every
product runs the same verified release and an upgrade is a tag move, not a sync.

You reach it through two surfaces:

- A local CLI. `arkira context <repo>` loads the shared instructions into your agent session
  and returns a session ID. `arkira task` and `arkira goal` run the work under those rules.
- A GitHub Actions caller. One small workflow in the product calls the shared `validate.yml`
  from the same release and publishes a single `validate` check on the pull request.

Both surfaces resolve `stable` to an exact commit and verify every payload file against a
SHA-256 inventory before anything runs. A failed verification stops the run.

The product keeps its own code, instructions, settings, product checks, and deployment
scripts. Arkira Orchestrator keeps the shared implementation, and none of it lands in the
product tree.

First day on a repository:

```sh
arkira migrate /path/to/product           # preview the exact file changes
arkira migrate /path/to/product --apply   # install the caller, retire legacy controls
arkira context /path/to/product           # start a session, read the shared context
```

Every day after that: run `arkira context`, keep the session ID, and drive work with
`arkira task` or `arkira goal`. CI validates the pull request from the same release.

This repository is a generated release distribution. Authoring history, fleet reports,
and operator state stay private and are not published here.

## Requirements

Git, Bash, jq, Node.js, and the agent client you work in. The central CI jobs run Node 26.

## Install

```sh
git clone --branch stable --single-branch https://github.com/jeanchastel/arkira.git arkira
```

Add the checkout's `bin` directory to your PATH. The launcher resolves and verifies the
public release before it runs anything. A failed verification blocks execution. Installing
the plugin inside an agent client is a separate step.

Never download or run harness scripts from a URL supplied by a caller.

## Start a session

```sh
arkira context /path/to/product
```

The command prints the release version, the resolved harness root, and a session ID. Pass
that ID to every later command in the same unit of work:

```sh
arkira --session <session-id> task /path/to/product status
```

Delegated work uses the same session. Do not open a new context in the middle of a unit.

## Onboard a repository

Start from a clean committed repository. Preview first, read the listed paths, then apply:

```sh
arkira migrate /path/to/product
arkira migrate /path/to/product --apply
arkira context /path/to/product
```

Apply requires online verification of the public release before it writes anything. Migration
accepts only a fresh repository or one already on the central harness; an unowned control file
or drift blocks the whole migration.

Migration writes these files in the product:

- `.arkira/config.json`, set to the `stable` channel of this repository.
- `AGENTS.md`, with a short pointer to `arkira context`. A fresh repository also gets pointer-only
  `CLAUDE.md` and `CODEX.md`; their earlier content moves into `AGENTS.md`.
- `.github/workflows/arkira-ci.yml`, the thin caller that runs validation on pull requests.
- `.github/workflows/arkira-release-candidate.yml`, a path filtered cache warm on trusted main.
- `.github/workflows/arkira-auto-merge-guard.yml`, the delivery authorization check.
- `.github/workflows/arkira-migrations.yml`, the production migrations caller. Only a repository
  with `supabase/migrations` gets it. See "Production migrations" below.

Migration never commits, pushes, or merges. Commit the result on a branch, then review and merge
the pull request through the existing acceptance gate. Migration does not deploy the product.

To move an onboarded repository to the current release later, run `arkira repin <repo>`. It
applies the migration in a fresh clone, certifies it, and opens a pull request.

### Fleet list

`arkira fleet` and `arkira repin --fleet` read a local JSON list of your repositories. Keep it
out of Git. The launcher reads the first file it finds: the path in `ARKIRA_FLEET_FILE`, then
`$HOME/.arkira/fleet.json`, then `portfolio/fleet.json` next to the launcher. The file holds
`schema_version` 1 and a `repos` array. Each entry has `name`, `github`, `workspace_path`
(relative to `ARKIRA_WORKSPACE_ROOT`, default `$HOME/Workspace`), and `package_manager` (`pnpm` or
`npm`). With no file, the command exits 2 and names the three places it searched.

`arkira fleet audit` fetches each repository's `package.json` and lockfile from its default
branch into a temporary directory and runs the package manager's audit there. It installs
nothing. `arkira repin --fleet` runs `arkira repin` on each repository in turn. Once three pull
requests are open, it waits for each of them to merge or close before it starts the next
repository. It also waits for the last batch. A repository that is current or fails does not
count toward the three.

Verify the required check names on the first migration pull request. The caller publishes a
check named `validate`. The auto merge guard publishes `arkira-delivery-authorization`. Do
not disable product checks to merge.

### Production migrations

The migrations caller runs on each push to `main`. It applies additive Supabase migrations to
production and holds every other migration for operator approval. The job is off until the
repository opts in. While it is off, the check passes with a notice and reads no secret.

The job runs on a GitHub-hosted runner. This is the exception to local-first CI. The Mac runner
also runs pull request code, so it must not hold the production connection string.

To opt in a repository, do these steps in order:

1. In GitHub, create the environment `production-db` and limit its deployment branches to `main`.
2. Add the secret `SUPABASE_DB_URL` to that environment. The operator enters the value.
3. Pin the Supabase CLI to an exact version in `package.json` `devDependencies.supabase`.
4. Set the repository variable `ARKIRA_MIGRATIONS` to `managed`.
5. In the Vercel project, add the `migrations` check to Deployment Checks.

After opt-in, a missing secret fails the check.

The job classifies each pending migration. Each class has its own result:

- **Additive**: the job applies it and the check passes.
- **After release**: a drop of a table, column, index or type. The check passes, so the code
  releases. The migration waits for approval.
- **Held**: every other change, such as a policy, grant, function or constraint. The check fails,
  so Vercel holds the release.

A second job, `awaiting-approval`, fails while any migration waits. GitHub then sends its normal
failed run notification.

Some held changes must follow the code, such as `REVOKE` or a new constraint. Before you merge
one, add the line comment `-- arkira: after-release` to its file. The marker changes only the
timing. The migration still waits for approval. Do not merge an after-release migration with a
later migration that the new code needs. Split them into two releases.

To approve, read the job summary first. It names each pending migration, its class and the
statement that decided it. Then dispatch the workflow with the newest version to apply. After that
run finishes, rerun the failed run.

```sh
gh workflow run arkira-migrations.yml -f through=<version>
gh run rerun <run-id> --failed
```

The dispatched run applies every pending migration through that version and nothing newer. For a
held migration, the rerun finds nothing pending and passes, so Vercel releases the deployment.

For an after-release migration, the release already happened and only `awaiting-approval` failed.
A `--failed` rerun reuses the old result of the migrations job and fails again. Rerun the whole
run instead.

```sh
gh run rerun <run-id>
```

An agent runs these commands only when the operator approves that version.

### Undo a migration

The apply output names a private recovery receipt written outside the product:

```sh
arkira rollback-migration /path/to/product /absolute/path/to/receipt.json
```

Rollback refuses to run if the target changed after apply. It does not rewrite Git history
and does not move public tags. The receipt contains original product file contents, so never
commit or upload it. Keep it until you accept the migration.

## Client accounts

Some repositories belong to a client with its own Vercel, Supabase, and Clerk accounts. Add
`.arkira/client.json` to such a repository. It holds no secrets:

```json
{
  "client": "example-client",
  "op_item": "op://Example Vault/Example Accounts",
  "vercel_team_id": "team_example",
  "supabase_project_refs": ["exampleref"],
  "tools": { "sentry-cli": ["SENTRY_AUTH_TOKEN"] }
}
```

`client` is the slug of the credential directory and matches `^[a-z0-9][a-z0-9-]{0,63}$`.
`tools` is optional. Each entry names a command and the variables it needs.

The 1Password item holds the master copy of each token, and its field names are the variable
names. It must hold `VERCEL_TOKEN`, `SUPABASE_ACCESS_TOKEN`, and each name in `tools`. It can
also hold `CLERK_PLATFORM_API_KEY` and `SUPABASE_DB_PASSWORD`. The Clerk key is optional. The Clerk
Platform API is in private beta, so an account can lack it.

- `arkira client sync <repo>` reads the item with the 1Password CLI and writes
  `~/.config/clients/<client>/env` with mode 0600. It never prints a value. If a read fails, the
  old file stays.
- `arkira client check <repo>` confirms that the tokens see the team and the project refs in the
  manifest. With the Clerk key, it confirms that the key can list apps. Without it, `check`
  skips Clerk and says so.
- `arkira client exec <repo> -- <command> [args...]` runs one command with the client tokens,
  in the `<repo>` directory.

`exec` stops with status 2 and runs nothing when the command's token is absent. `vercel`,
`supabase`, and `clerk` each need their own token plus any names that `tools` lists for them. Another
`tools` command needs its names. Any other command needs the Vercel and Supabase tokens but not
the Clerk key. A `clerk` command without the key stops, so a stored login is never the fallback. `exec` removes
inherited `VERCEL_*`, `SUPABASE_*`, `CLERK_*`, and `tools` variables. Then it sets the file values
and per-client Vercel and Clerk configuration directories. It refuses a flag that changes the
account, such as `--token` or `--scope`, and a `--project-ref` outside the manifest. It also
refuses a `.vercel/project.json` or `supabase/.temp/project-ref` link to another team or project. It reads
through `npx`, `bunx`, `pnpm`, and `yarn`, with or without `exec` or `dlx`, and ignores a version
suffix, so `pnpm clerk` counts as `clerk`. Otherwise it returns
the status of the command.

In a repository with the manifest, a `PreToolUse` hook blocks a bare `vercel`, `supabase`,
`clerk`, or `tools` command and shows the `exec` form with the command name only. A separator
inside quotes does not split the command. If the manifest does not parse, the hook still blocks
the three CLIs and asks for a repair. The hook has three limits:

- It does not cover commands that the operator types in a terminal.
- It does not see a CLI that a package script starts. Put `arkira client exec` around the CLI
  call inside the script, for example `arkira client exec . -- clerk apps list`. Then `exec`
  checks the token for that CLI. A wrapped script gets only the Vercel and Supabase check.
- It does not cover MCP servers, which have their own logins.

## How a change flows

1. `arkira goal <repo> prepare` binds one outcome to a Task contract, a plan, the branch, and the
   verified harness snapshot.
2. An Executor agent writes the change and runs one focused check.
3. A Verifier agent from a different provider reviews the exact candidate diff.
4. `arkira gate <repo> certify` classifies the staged tree, runs the checks its tier needs, and
   records authorization for that exact tree.
5. The publication helper opens the pull request. CI runs `validate` from the same release.
6. A human accepts and merges. The rules are in `commands/goal.md` and
   `governance/candidate-gate-standard.md`.

## Commands

A command with missing arguments prints its usage.

| Command | Purpose |
| --- | --- |
| `arkira context <repo>` | Load the shared instructions and print a session ID |
| `arkira migrate <repo> [--apply]` | Preview, then apply, onboarding |
| `arkira rollback-migration <repo> <receipt>` | Undo a migration from its private receipt |
| `arkira repin <repo>` | Open a pull request that moves the repository to the current release |
| `arkira repin --fleet` | Repin every repository in the fleet list in batches of three pull requests, and print a result per repository |
| `arkira fleet list\|audit [--json]` | Print the fleet list, or report critical and high advisories per repository |
| `arkira client sync\|check <repo>` | Load or confirm the client credentials for a client repository |
| `arkira client exec <repo> -- <command>` | Run one command with the client account, or stop |
| `arkira task <repo> dispatch\|status\|recover\|watch` | Run and track one unit of work |
| `arkira task <repo> checks [<pr>] [--watch]` | Report pull request check state, read-only |
| `arkira goal\|swarm\|preview <repo> <command>` | Run the larger delivery operators |
| `arkira transform <repo> -- <command>` | Run a networked or generator command and record its output |
| `arkira gate <repo> <command>` | Run the candidate gate, for example `certify` |
| `arkira run <script> <repo>` | Run a release script against the repository |
| `arkira status [--root <path>]` | Print, read-only, what needs the operator across local repositories |
| `arkira secret-scan working-tree\|history` | Scan for committed secrets |
| `arkira bug-report create\|update\|list` | File and triage local harness bug reports |
| `arkira harness capture\|resolve\|gc` | Manage the local release store |

`arkira --session <id> <command>` binds a command to the session that `context` returned.
The runtime details are in `ai-engineering/runtime/README.md`.

## Validation in CI

The caller invokes `jeanchastel/arkira/.github/workflows/validate.yml@stable`. Each job that
touches product code checks out the pinned harness commit and verifies the release first.

A plan job resolves the trusted base and classifies the change into one shape:

- `report-only` for documentation: added or modified Markdown under `reports/` or `docs/`, or a
  root `BACKLOG.md`, `README.md`, or `CHANGELOG.md`. It runs the documentation gate and nothing
  else. Agent instruction files (`AGENTS.md`, `CLAUDE.md`, `CODEX.md`, `SKILL.md`) take the
  full gate at any path.
- `behavioral` for everything else.

A behavioral change runs in one of two modes. Split mode needs a trusted `.arkira/ci.json`
that is byte identical in the base and the candidate. Any other state falls back to legacy
validation, which runs the full release inventory for a Dependabot or Renovate pull request.

In split mode:

- The fast job installs immutable dependencies and builds the candidate once.
- A Dependabot or Renovate pull request also runs the fast checks there, because no local certification covers it.
  A Renovate pull request never gets the live product secrets; see the secret slots below.
- That job uploads the build as an artifact keyed to the exact candidate commit.
- The database job runs when changed files match a declared `database.risk_paths` entry, or
  when the candidate changes the `supabase` pin in `package.json`.
- The browser matrix downloads that exact build and runs the declared number of isolated Playwright shards.

A repo with a `supabase/` folder pins the Supabase CLI as an exact `x.y.z` `supabase`
devDependency in `package.json`. There is no harness default: the plan job fails without the
pin and names the fix. The jobs run the CLI from the repo's installed packages.

`database.risk_paths` must cover every source folder that the database tests import. A test that
imports `src/` needs `src/**` in the list, or a source-only change skips the database job. CI
does not check this rule.

`.arkira/ci.json` accepts `schema_version` 1 or 2. Version 1 stays valid and unchanged, so an
existing contract needs no migration. Version 2 can declare `build_artifact.directory` and
`browser.shards`. The build directory must be relative, contain no `..` segment, and have
`.next` as its basename. The shard count must be an integer from 1 to 4. A version 2 contract may
still name the retired `supabase_cli_version`; the plan ignores its value. A pull request that only
deletes that field keeps split mode, so the repin in the same pull request still runs the
database job.

Version 2 also declares `browser.risk_paths`. In split mode a database or browser lane runs when
the CI scope planner selects it, when a changed file matches that lane's `risk_paths`, or when the
plan is full. It skips only when none of these applies. Version 1 keeps the existing behavior and
runs the browser matrix for every split candidate. Legacy mode runs only the fast lane.

Version 2 `browser.browsers` lists the Playwright browsers to install: any of `chromium`,
`firefox`, and `webkit`, each at most once. Version 1 requires exactly `["chromium"]`. The
optional `browser.artifacts` lists up to 4 repo-relative paths, each optionally ending in `/**`.
Each shard uploads them, pass or fail, as `arkira-browser-<shard>-<candidate commit>`, kept for 7
days. A missing file uploads nothing and does not fail the job, so a product that needs the
evidence fails its own script. List test output only, never a secret or the full Playwright report.

The version-2 `environment` block declares 0 to 4 names in `environment.secrets` and 0 to 4
names in `environment.variables`. Names are pattern checked and denylisted because the jobs write
them into the central job environment. Secrets arrive through four generic slots mapped from the
repository secrets `ARKIRA_PRODUCT_SECRET_1` through `ARKIRA_PRODUCT_SECRET_4`. For a pull request
from `arkira-renovate[bot]`, the caller maps `ARKIRA_RENOVATE_PRODUCT_SECRET_1` through
`ARKIRA_RENOVATE_PRODUCT_SECRET_4` instead. A missing Renovate secret gives an empty value, never the
live one. A repository that declares secrets needs one Renovate secret for each declared name, or the
export step fails. Set test keys there, never production values. Variables arrive
through four generic slots mapped from the repository variables `ARKIRA_PRODUCT_VARIABLE_1`
through `ARKIRA_PRODUCT_VARIABLE_4`. The contract order assigns both kinds. The fast, database,
and browser jobs export the declared names. The fast job exports them before the build. Next.js
inlines only `NEXT_PUBLIC_` names into client code. A page that reads a secret while it
prerenders still bakes the value into the uploaded build, so read secrets at request time.

### How CI chooses lanes

The plan job runs the CI scope planner, `plan-ci-scope.mjs`, against the change. It diffs the merge
base against the head and maps each path to the `fast`, `database`, and `browser` lanes through
`ci-scope-map.json`. Documentation (`docs/` and Markdown) selects none. The fast lane always runs.
In split mode the database and browser lanes follow the `risk_paths` rule above. Legacy mode runs
only the fast lane. The plan writes its reason, selection, and skips to the job summary.

The plan is full, and in split mode runs every lane, in these cases:

- A pull request that changes a path that is not documentation.
- A push to `main`, unless the merged pull request already tested the same tree. The caller also
  runs on pushes to `main`. Push runs are never cancelled.
- The `full-ci` label on the pull request. The plan reads labels from the GitHub API when it runs,
  so adding a label starts no run; push again or re-run the workflow. An agent adds `full-ci` only
  for a major UI change, and tells the operator it did.
- A risky path (`.github/`, `.arkira/`, package manifests and lockfiles, `.env*`, `tsconfig`,
  Next.js config, middleware or proxy, Supabase config), a path the map does not know, a failed
  label read, or a planner error.

A full plan builds and tests even when the change is only documentation.

On a pull request whose contract declares `browser.basic_script`, the browser lane runs that
script on one shard, the `basic` level, even in a full plan. It runs `browser.package_script` on
every shard, the `full` level, only with the `full-ci` label, a failed label read, or a planner
error. Without a basic script a full plan runs the full suite, and a documentation-only pull
request skips the browser lane. A push to `main` that runs the browser lane runs it full. This
holds also when the merged pull request tested the same tree at `basic`.

On a push to `main`, the plan job runs `tested-tree.mjs`. It answers `tested=true` only when the
commit is the merge commit of one pull request merged into `main`, that pull request head has the
same tree, and the latest GitHub Actions `validate` check on that head passed. Then the fast job
runs only the checkouts, the secret scan, the workflow lint, and the dependency audit, in
full-repository mode. It skips the install, the build, and the artifact. The database and browser
jobs skip, and `validate` passes. When the contract declares `browser.basic_script`, the pull
request ran the browser lane at `basic`, so a tested push runs it at `full` on every shard. The
fast job then also installs, builds, and uploads the artifact; the build phase runs `lint` and
`build`, not `typecheck` or `test`. The database job still skips. A lookup error, a missing
permission, a different tree, or a failed check answers `tested=false`, and everything runs. The
caller grants `checks: read` for this lookup.

With `ARKIRA_RUNNER=arkira-mac` in a private repo, a run whose plan selects browser shards keeps
the `fast` job and the `browser` jobs on `arkira-mac` while `ARKIRA_RUNNER_OVERFLOW=1`. Screenshot
baselines are arm64, and a failed-only rerun restores the first attempt's build artifact, so the
two jobs must share one architecture. `plan`, `database`, and `validate` follow overflow.

The fast job fails when `vercel.json` is missing or its `git.deploymentEnabled` is not exactly
`{"**": false, "main": true}`. `arkira migrate` writes that block. Vercel then deploys only `main`.

A version 2 contract can add an optional `scope` block:

```json
{
  "scope": {
    "rules": [{ "globs": ["content/**"], "lanes": ["fast", "browser"] }],
    "always_full": false
  }
}
```

Each rule needs a non-empty `globs` list and a non-empty `lanes` list from `fast`, `database`, and
`browser`. A rule adds lanes to matching paths. `always_full: true` makes every run full. Any other
key, a null `scope` or `rules`, or an unknown lane fails the contract. No `scope` can remove a risky
path or the full run on a push to `main`.

Update the installed `arkira` launcher before you run `arkira repin` to a new release. An older
launcher runs its own migration code and may stop on a caller it does not recognize.

The caller `product-ci.yml` stays byte identical across the fleet. No repository needs a
hand-edited caller, and `.github/workflows/arkira-ci.yml` stays pristine in the sync registry.

## Release contract

The protected `stable` tag selects the approved public release. A new session resolves that
tag to an exact commit and verifies every payload file before use. An active session or goal
keeps its original snapshot for its whole life.

`release.json` records the private source commit, the release version, and a SHA-256
inventory. Transport from this repository authenticates the release. The manifest detects
changed files but is not a signature.

Local work can use an already verified cached release offline. Publication and new CI runs
require online verification. A major upgrade prints a one time notice.

## What stays in the product

Product repositories keep their own instructions, settings, product checks, and deployment
code. Shared implementation stays here.

## Public and authoring boundaries

The exported governance and workflows are the shared instructions. Some authoring links
point at private design records. Those records are not installation dependencies, and the
public package never requires private fleet data. The source only publisher and the fleet
rollout reports are not distributed.

## Licensing

Arkira Orchestrator is MIT licensed. See `LICENSE`, `THIRD_PARTY_NOTICES.md`, and `VENDORED.md`.
