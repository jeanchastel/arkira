# Secrets, supply chain, and currency checks

Run in step 3. Paths are relative to the harness root (see `../SKILL.md`). Each line is one check: ID, what to check, and the `security/security-baseline.md` section that holds the rule. Floors, ages, cooldowns, and dates live in the check lines of `governance/security-research/supply-chain-and-secrets.md` and `web-and-api.md`; read the line at audit time and never copy the value. Settings held only in Vercel, GitHub, or a registry are dashboard questions for the step 4 stop.

Never print a secret value. Read variable names and scopes, not values. A secret found in the repo is reported by file and line with the value redacted, and its fix is rotation per SECRET-07.

## Secrets and environments (SECRET)
- SECRET-01, SECRET-02: secret scanning follows `security/secret-scanning-standard.md`; the full-history scan runs with network verification off, and every hit opens a rotation task unless shown to be a test value (Scope and sources).
- SECRET-03, API-09: no secret sits in a `NEXT_PUBLIC_` variable or a client bundle; only server code imports Supabase secret or service-role keys and the Clerk secret key; CI greps the built client bundle (Secrets and environments).
- SECRET-04: Production, Preview, and Development use different credentials; Preview holds no production database, payment, or email-sending secret and reads its own Supabase project or branch; on Clerk products, local and Preview use Clerk development keys (Secrets and environments).
- SECRET-05, SECRET-06: production secrets are marked Sensitive in Vercel, and deploy and publish secrets live in GitHub Environments with protected-branch rules (Secrets and environments).
- SECRET-07: a rotation runbook lists every credential class with steps and an owner, and a compromise rotates everything the machine or job could reach before any history cleanup (Secrets and environments).
- SECRET-08, SECRET-09: tokens are fine-grained and expiring, with no long-lived npm write token on a developer machine; workflows never echo secrets or upload `.env` or `.npmrc` as artifacts (Secrets and environments).
- SECRET-10: AI coding agents cannot read `.env*` files, secret stores, or credential files, and agent sessions run without production credentials (Secrets and environments).
- SECRET-11: environment files follow `security/environment-variable-standard.md`: only `.env.example` is committed, and it holds names only (Scope and sources).

## Dependencies (SUPPLY)
- SUPPLY-01, API-22: the lockfile is committed, CI installs frozen, and `packageManager` pins pnpm (Supply chain).
- SUPPLY-02: dependency build scripts stay strict with a named allow list, never allow-all, and review covers each new entry (Supply chain).
- SUPPLY-03, SUPPLY-04, SUPPLY-05: the release-age, trust-policy, and exotic-subdependency settings meet the values those checks hold, and each exclude records a reason (Supply chain).
- SUPPLY-06: every lockfile resolution points at the approved registry over HTTPS (Supply chain).
- SUPPLY-07, API-19: each new dependency passed existence, age, repo-link, and name-similarity checks, with extra weight when an AI agent added it (Supply chain).
- SUPPLY-08: Dependabot covers `npm` and `github-actions`, groups version updates, keeps the cooldown SUPPLY-08 holds, and leaves security updates immediate (Supply chain).
- SUPPLY-09: CI fails on high or critical production advisories and any malicious-package advisory; every ignore has a reason and an expiry (Supply chain).

## Workflows and runners
- SUPPLY-10, SUPPLY-11, SUPPLY-12, SUPPLY-13, SUPPLY-14, API-21: third-party actions are pinned to a full commit SHA with a version comment and meet the SUPPLY-10 backport for their own major; least-privilege `permissions`; no PR-controlled code under `pull_request_target`, `workflow_run`, or `issue_comment`; untrusted values pass through `env:`; checkout keeps no credentials unless a later step pushes (Supply chain).
- SUPPLY-15, SUPPLY-16, SUPPLY-18: workflows pass `zizmor` with no high findings, use OIDC where the provider supports it, and keep privileged caches away from untrusted triggers (Supply chain).
- SUPPLY-17: the self-hosted runner meets every condition the section lists (Supply chain).
- SUPPLY-19: changes to AI agent config, hooks, and MCP config get the same review as code (Supply chain).
- PROBE-18, PROBE-19, PROBE-20, PROBE-21: CI runs the secret scan, dependency audit, semgrep with the shared stack rules, zizmor, and the database tests with the RLS-coverage query; a missing job fails (Testing and probes).

## Framework currency and deployments
- AUTHZ-08: `next`, `react`, and `react-server-dom-*` in the lockfile meet the floor AUTHZ-08 holds for each package's own major. A higher major never passes against a lower major's floor; a major the check does not list goes to the advisories it names (Framework currency and deployments).
- API-10: preview deployments have Deployment Protection on, and `next dev` never binds to a public interface (Framework currency and deployments).
