# Self-Hosting the Harness

This page lists what a solo developer needs to run the harness on their own machine and
their own GitHub account. It covers tools, accounts, install, and an optional self-hosted
CI runner.

## What you need

The harness targets macOS. The tools below also run on Linux, except the runner pattern
at the end of this page, which assumes a Mac.

| Tool | Minimum | Where the harness checks it |
| --- | --- | --- |
| Bash | 4 | [DEPENDENCIES.md](../DEPENDENCIES.md). macOS ships Bash 3.2, so install a newer one. |
| git | none | `cli-freshness-check.sh` reports the system git and never updates it. |
| gh | none | `cli-freshness-check.sh` reports when it is behind the latest release. |
| jq | none | [DEPENDENCIES.md](../DEPENDENCIES.md) lists it as required. |
| Node.js | 26 | The central CI jobs run Node 26. |
| pnpm | the exact version in the product's `packageManager` | [Package Manager standard](./package-manager-standard.md). Node 25 and later have no Corepack, so put that pnpm on `PATH`. |
| Claude Code | none | `cli-freshness-check.sh` reports when it is behind the latest release. |
| Codex CLI | none | `cli-freshness-check.sh` reports when it is behind the latest release. |
| RTK (optional) | 1.0.0 | [RTK standard](../governance/rtk-token-killer-standard.md) and [Suggested Tools](./suggested-tools.md). |

"None" means the harness reads no minimum. Keep these tools on their latest stable release.
`ai-engineering/scripts/cli-freshness-check.sh --report` lists the gaps and installs nothing.

## Accounts

Never commit a value. This page names secrets and variables only.

| Account | Required | Used for | Names |
| --- | --- | --- | --- |
| GitHub | yes | Repositories, pull requests, Actions | `gh auth login` stores the token. Product CI reads `ARKIRA_PRODUCT_SECRET_1` to `ARKIRA_PRODUCT_SECRET_4` and `ARKIRA_PRODUCT_VARIABLE_1` to `ARKIRA_PRODUCT_VARIABLE_4`. |
| Anthropic | yes | Claude Code, the Executor | Sign in through `claude`, or set `ANTHROPIC_API_KEY`. |
| OpenAI | yes | Codex CLI, the Verifier | Sign in through `codex login`, or set `OPENAI_API_KEY`. |
| Vercel | no | Deploys | `VERCEL_TOKEN`, `VERCEL_ORG_ID`, `VERCEL_PROJECT_ID` |
| Supabase | no | Database and auth | `NEXT_PUBLIC_SUPABASE_URL`, `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_SERVICE_ROLE_KEY` |
| Clerk | no | Auth | `CLERK_PUBLISHABLE_KEY`, `CLERK_SECRET_KEY` |

A product's `.arkira/ci.json` maps its own secret names onto the four generic CI slots. The
slot order follows the contract order.

Version updates come from self-hosted Renovate, under the
[Version Alignment standard](../governance/version-alignment-standard.md). The public release does
not include its workflow, its settings, or its two App secrets. Central `validate` treats only
`dependabot[bot]` and `arkira-renovate[bot]` as update bots. A pull request from an App with another
name takes the human path and needs local certification.

## Install

Clone the public release and put its launcher on `PATH`:

```sh
git clone --branch stable --single-branch https://github.com/jeanchastel/arkira.git arkira
export PATH="$PWD/arkira/bin:$PATH"
```

The `bin/arkira` launcher verifies the release before it runs anything. A failed check stops
the command.

Install the plugin in Claude Code:

```sh
claude plugin marketplace add jeanchastel/arkira
claude plugin install arkira@arkira-labs-standards
```

Install the plugin in Codex:

```sh
codex plugin marketplace add jeanchastel/arkira
codex plugin add arkira@arkira-labs-standards
```

After a new release, run `claude plugin update arkira@arkira-labs-standards` and
`codex plugin marketplace upgrade`. Then start a new session.

## Pin a product repository

Before you migrate, commit all work in the product repository. Then preview and apply:

```sh
arkira migrate /path/to/product
arkira migrate /path/to/product --apply
```

Migration writes `.github/workflows/arkira-ci.yml` from
[product-ci.yml](../ai-engineering/distribution/product-ci.yml). Its `uses:` line carries the
pin. The `approved-channel` comment marks that line:

```yaml
uses: jeanchastel/arkira/.github/workflows/validate.yml@stable # approved-channel
```

`arkira repin /path/to/product` moves the repository to the current release. It writes the
exact commit and the version on the same line, then opens a pull request:

```yaml
uses: jeanchastel/arkira/.github/workflows/validate.yml@<40-hex-commit> # v<x.y.z> approved-channel
```

Update the launcher before each repin. An older launcher runs its own migration code.

## Optional self-hosted CI runner

By default, every CI job runs on a GitHub-hosted runner. A solo developer can run the jobs
of their private repositories on their own Mac instead. A local runner is faster because it
keeps package, browser, and image caches between jobs.

The pattern:

1. A Linux VM on the Mac, for example an OrbStack machine, runs a GitHub Actions
   self-hosted runner. Create the VM isolated, so it cannot read the Mac home folder.
2. Run each job in a new container. Delete the container when the job ends.
3. Register the runner with the label that the shared `validate.yml` names in its
   `runs-on` expression.
4. A repository opts in through the `ARKIRA_RUNNER` repository variable, set to that label.
   Delete the variable to opt out.

`validate.yml` sends a job to the self-hosted runner only when the variable matches and the
repository is private. A public repository always runs on a GitHub-hosted runner.

Use this runner for your own private repositories only. Never opt in a public or team
repository. Its pull requests can carry code from other people, and that code would run on
your machine. A job that escapes its container reaches the VM and can affect later jobs.

There is no hosted fallback. While the Mac sleeps or is off, opted-in jobs wait in the
queue. To run them on GitHub instead, delete the `ARKIRA_RUNNER` variable and re-run them.
