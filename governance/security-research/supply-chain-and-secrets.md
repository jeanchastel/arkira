# Security research: supply chain and secrets

Evidence for the rules in [security-baseline.md](../../security/security-baseline.md). The repo's own secret rules stay in the [secret scanning standard](../../security/secret-scanning-standard.md) and the [environment variable standard](../../security/environment-variable-standard.md). This file is reference only.

Check IDs are drafts until a standard cites them. A claim marked [unverified] never becomes a rule. Each family has one number sequence across this folder (see [frameworks.md](./frameworks.md)). Patch floors, CVE IDs, versions, vendor limits, and time windows live only in these files; recheck them at the source before you rely on them.

Researched 2026-12-07 for a one-operator fleet of Next.js, pnpm, Clerk, Supabase, and Vercel apps, with GitHub Actions CI (some jobs on a self-hosted Mac runner running containers) and Dependabot.

## Summary

- The 2025 and 2026 npm incidents share one shape: a stolen or abused publish credential, a malicious release, install-time code execution, then credential theft from developer machines and CI.
- The controls that stopped them were cheap: blocking dependency install scripts, a release-age window, frozen lockfiles, and short-lived OIDC credentials.
- pnpm now ships most of these as defaults. `trustPolicy` is still off by default.
- GitHub Actions is the second attack surface: `pull_request_target`, script injection, cache poisoning, and unpinned actions.
- AI coding agent config is now attack surface, and hallucinated package names are a measured risk.
- Scanners are noisy for dev dependencies. Gate on production dependencies and malicious-package advisories.
- Secrets: push protection plus a CI scanner, per-environment keys, no secret in `NEXT_PUBLIC_*`, and rotation that assumes every credential on a compromised machine is gone.

## Grading key

Standard = OWASP, NIST, CWE, SLSA, or formal standard. Research = peer-reviewed or rigorous study. Industry framework = OpenSSF and other vendor-neutral guides. Practitioner = vendor docs, incident write-ups, blogs. [unverified] = not confirmed against a primary source.

## Sources

| Source | URL | Date | Grade |
|---|---|---|---|
| Wiz, Widespread npm supply chain attack (debug, chalk) | <https://wiz.io/blog/widespread-npm-supply-chain-attack-breaking-down-impact-scope-across-debug-chalk> | 2025-09 | Practitioner |
| The Register, npm supply chain attack | <https://www.theregister.com/2025/09/09/npm_supply_chain_attack/> | 2025-09-09 | Practitioner |
| Snyk, Weaponizing AI coding agents (Nx) | <https://snyk.io/blog/weaponizing-ai-coding-agents-for-malware-in-the-nx-malicious-package> | 2025-08 | Practitioner |
| Wiz, s1ngularity supply chain attack | <https://wiz.io/blog/s1ngularity-supply-chain-attack> | 2025-08 | Practitioner |
| CISA, Widespread Supply Chain Compromise Impacting npm Ecosystem | <https://www.cisa.gov/news-events/alerts/2025/09/23/widespread-supply-chain-compromise-impacting-npm-ecosystem> | 2025-09-23 | Practitioner (government advisory) |
| Datadog Security Labs, Shai-Hulud 2.0 | <https://securitylabs.datadoghq.com/articles/shai-hulud-2.0-npm-worm/> | 2025-11 | Practitioner |
| Check Point, Shai-Hulud 2.0 | <https://blog.checkpoint.com/research/shai-hulud-2-0-inside-the-second-coming-the-most-aggressive-npm-supply-chain-attack-of-2025/> | 2025-11 | Practitioner |
| Microsoft Security, Shai-Hulud 2.0 guidance | <https://www.microsoft.com/en-us/security/blog/2025/12/09/shai-hulud-2-0-guidance-for-detecting-investigating-and-defending-against-the-supply-chain-attack/> | 2025-12-09 | Practitioner |
| CSA research note, Mini Shai-Hulud | <https://labs.cloudsecurityalliance.org/research/csa-research-note-mini-shai-hulud-ai-supply-chain-20260513-c/> | 2026-05-13 | Industry framework |
| Akamai, Mini Shai-Hulud worm returns | <https://www.akamai.com/blog/security-research/2026/may/mini-shai-hulud-worm-returns-goes-public> | 2026-05 | Practitioner |
| The Hacker News, Mini Shai-Hulud | <https://thehackernews.com/2026/05/mini-shai-hulud-worm-compromises.html> | 2026-05 | Practitioner |
| CISA, tj-actions/changed-files compromise | <https://www.cisa.gov/news-events/alerts/2025/03/18/supply-chain-compromise-third-party-github-action-cve-2025-30066> | 2025-03-18 | Practitioner (government advisory) |
| NVD CVE-2025-30066 | <https://nvd.nist.gov/vuln/detail/CVE-2025-30066> | 2025-03 | Standard |
| pnpm, Build settings | <https://pnpm.io/settings/build> | Fetched 2026-12-07 | Practitioner |
| pnpm, Dependency resolution settings | <https://pnpm.io/settings/dependency-resolution> | Fetched 2026-12-07 | Practitioner |
| pnpm 10.16 release notes | <https://pnpm.io/blog/releases/10.16> | 2025-09 | Practitioner |
| pnpm CLI, `pnpm install` | <https://pnpm.io/cli/install> | Living | Practitioner |
| OpenSSF Scorecard checks | <https://github.com/ossf/scorecard/blob/main/docs/checks.md> | Living | Industry framework |
| Snyk (Liran Tal), lockfile injection | <https://snyk.io/blog/why-npm-lockfiles-can-be-a-security-blindspot-for-injecting-malicious-modules/> | 2019 | Practitioner |
| SLSA v1.0 Build track | <https://slsa.dev/spec/v1.0/levels> | 2023-04 | Standard |
| GitHub blog, Our plan for a more secure npm supply chain | <https://github.blog/security/supply-chain-security/our-plan-for-a-more-secure-npm-supply-chain/> | 2025-09 | Practitioner |
| GitHub changelog, npm authentication and token changes | <https://github.blog/changelog/2025-09-29-strengthening-npm-security-important-changes-to-authentication-and-token-management/> | 2025-09-29 | Practitioner |
| GitHub changelog, unvalidated npm trusted publishing configurations expire | <https://github.blog/changelog/2026-10-02-unvalidated-npm-trusted-publishing-configurations-now-expire> | 2026-10-02 | Practitioner |
| Dan Abramov, npm audit: Broken by Design | <https://overreacted.io/npm-audit-broken-by-design/> | 2021-07-07 | Practitioner |
| OSV-Scanner docs | <https://google.github.io/osv-scanner/> | Living | Practitioner |
| OpenSSF malicious-packages | <https://github.com/ossf/malicious-packages> | Living | Industry framework |
| CISA KEV catalog | <https://www.cisa.gov/known-exploited-vulnerabilities-catalog> | Living | Practitioner (government) |
| GitHub changelog, Dependabot minimum package age | <https://github.blog/changelog/2025-07-01-dependabot-supports-configuration-of-a-minimum-package-age/> | 2025-07-01 | Practitioner |
| GitHub changelog, Dependabot default package cooldown | <https://github.blog/changelog/2026-07-14-dependabot-version-updates-introduce-default-package-cooldown/> | 2026-07-14 | Practitioner |
| GitHub docs, Dependabot options reference | <https://docs.github.com/en/code-security/reference/supply-chain-security/dependabot-options-reference> | Living | Practitioner |
| GitHub docs, Secure use reference (includes self-hosted runner hardening) | <https://docs.github.com/en/actions/reference/security/secure-use> | Living | Practitioner |
| GitHub docs, Securely using pull_request_target | <https://docs.github.com/en/actions/reference/security/securely-using-pull_request_target> | Living | Practitioner |
| GitHub changelog, Actions policy blocks and SHA pinning | <https://github.blog/changelog/2025-08-15-github-actions-policy-now-supports-blocking-and-sha-pinning-actions/> | 2025-08-15 | Practitioner |
| GitHub changelog, pull_request_target and environment protections | <https://github.blog/changelog/2025-11-07-actions-pull_request_target-and-environment-branch-protections-changes/> | 2025-11-07 | Practitioner |
| GitHub changelog, pull_request_target blocked by default | <https://github.blog/changelog/2026-11-02-pull_request_target-blocked-by-default-december-2> | 2026-11-02 | Practitioner |
| Wiz, The Pwn Request Reckoning | <https://www.wiz.io/blog/github-actions-security-pwn-request-reckoning> | 2026-10-26 | Practitioner |
| GitHub docs, About push protection | <https://docs.github.com/en/code-security/secret-scanning/introduction/about-push-protection> | Living | Practitioner |
| Gitleaks | <https://github.com/gitleaks/gitleaks> | Living | Practitioner |
| TruffleHog | <https://github.com/trufflesecurity/trufflehog> | Living | Practitioner |
| Vercel, Sensitive environment variables | <https://vercel.com/docs/environment-variables/sensitive-environment-variables> | Living | Practitioner |
| Next.js, Environment variables | <https://nextjs.org/docs/app/guides/environment-variables> | Living | Practitioner |
| OWASP Secrets Management Cheat Sheet | <https://cheatsheetseries.owasp.org/cheatsheets/Secrets_Management_Cheat_Sheet.html> | Living | Standard |
| CWE-798 Use of Hard-coded Credentials | <https://cwe.mitre.org/data/definitions/798.html> | CWE 4.x | Standard |
| Spracklen et al., package hallucinations by code-generating LLMs, USENIX Security 2025 | <https://www.usenix.org/conference/usenixsecurity25/presentation/spracklen> | 2025-08 | Research |
| OWASP, Top 10 for Agentic Applications (ASI04 supply chain) | <https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications-for-2026/> | 2025-12-09 | Standard |

## Findings

Incidents and what defended.

- chalk and debug (2025-09-08): a phished maintainer published malicious versions of about 18 to 27 packages that rewrote crypto wallet addresses in browsers. Lockfiles that did not float and any release-age delay of a few hours would have skipped them. A compromised transitive dependency ships to end users in the client bundle. Practitioner.
- s1ngularity / Nx (2025-08-26 to 27): an injectable PR workflow leaked the publish token; a `postinstall` payload drove local AI CLIs with permission-bypass flags to hunt secrets. Blocked install scripts defended. Practitioner.
- Shai-Hulud (2025-09) and 2.0 (2025-11-24): self-replicating worms via `postinstall` and `preinstall` that stole tokens, injected workflows, republished packages, and registered victims as self-hosted runners. Install-script blocking, a release-age delay (both waves were detected within one to two days), no long-lived npm tokens, and runner registration monitoring defended. CISA advised rotating all developer credentials. Practitioner.
- Mini Shai-Hulud / TeamPCP (2026-03 to 2026-07): entered through TanStack's GitHub Actions pipeline (CVE-2026-45321: `pull_request_target`, cross-fork cache poisoning, OIDC token extraction) with no stolen credential, and wrote AI agent config files for persistence. Malicious versions carried valid provenance. Industry framework.
- tj-actions/changed-files (CVE-2025-30066, 2025-03-14): moved tags dumped runner secrets to public logs. SHA pins defended. Standard (NVD).

pnpm and lockfiles.

- Current pnpm defaults: `strictDepBuilds` true, `dangerouslyAllowAllBuilds` false, `minimumReleaseAge` 1440 minutes (transitive deps too), `blockExoticSubdeps` true, `trustPolicy` off. `allowBuilds` replaced the older build lists in v11; since v12.4.0 a patch that adds an install script also needs approval. `ignoreScripts` also skips the project's own scripts. Practitioner.
- Every incident except chalk and tj-actions executed through an install script. Typical legitimate build-script packages in this stack: `esbuild`, `sharp`, `@swc/core`, `supabase`, `unrs-resolver`. Practitioner.
- A PR can change a lockfile `resolution` or `tarball` URL to an attacker host while `package.json` stays unchanged; reviewers rarely read lockfile diffs. Practitioner.

Provenance.

- npm provenance and trusted publishing reach roughly SLSA Build L2. For consumers, provenance is a downgrade signal, not proof of safety. Standard (SLSA).
- npm moved to trusted publishing, required 2FA for local publish, and short-lived granular write tokens; from 2026-10 it rejects trusted-publishing tokens from `issue_comment` events. Practitioner.

Scanners and updates.

- `npm audit` reports dev and build-time advisories whose vulnerable path never runs in production. The signal that matters: production advisories, CISA KEV listings, and malicious-package advisories (OSV `MAL-` IDs). Practitioner.
- Dependabot cooldown: opt-in since 2025-07-01, 3 days by default for version updates since 2026-07-14, never applied to security updates. Dependabot PRs run with a read-only token. Practitioner.

GitHub Actions.

- Repo and org policy can require SHA pinning since 2025-08-15. SHA pins to `actions/checkout` releases before the 2026-07-20 backport lose GitHub's fork-checkout protections, so pins need updating, not freezing. Practitioner.
- `pull_request_target` and `workflow_run` run with base-repo secrets; running PR code there is the "pwn request". The 2026-12-02 default block covers public repos only. Still exploitable in 2026: `${{ github.event.* }}` in `run:`, `issue_comment` triggers, artifact and cache poisoning, and persistent self-hosted runners. Practitioner.

Self-hosted runner.

- GitHub says to use self-hosted runners only with private repos. Non-ephemeral runners keep state between jobs. On a Mac the runner user may reach the operator's keychain, SSH keys, and CLI tokens, and a job with the Docker or OrbStack socket can reach the host. Practitioner.

Secrets.

- Push protection catches known provider patterns but misses generic high-entropy strings. On private repos it needs GitHub Secret Protection. Practitioner.
- Host decision (2026-12-07): verification sends each found secret to its provider, a third party, so scans run with network verification off and a hit counts as live until shown otherwise. Program decision.
- A secret that reached a public repo, CI log, or compromised laptop is burned; deleting the commit does not help. Shai-Hulud victims who cleaned without rotating were re-exploited. Practitioner.
- `NEXT_PUBLIC_` values are inlined into client JavaScript. Supabase publishable keys are public by design and rely on RLS. Vercel "sensitive" values are write-only after creation. Practitioner.

AI coding agents.

- Spracklen et al.: 19.7% of packages recommended by 16 code LLMs over 576,000 samples did not exist, and many hallucinated names recurred, so attackers can pre-register them. Rates were for 2024 to 2025 models. Research.
- Repo content (README, issues, comments, package descriptions) can inject prompts into agents. `CLAUDE.md`, `AGENTS.md`, `.claude/settings.json`, `.mcp.json`, `.cursor/rules`, and hook scripts are code. MCP servers run with the agent's permissions. Standard (ASI04).

## Checks

- SUPPLY-01: The repo commits `pnpm-lock.yaml`, CI installs frozen, and `packageManager` pins pnpm.
- SUPPLY-02: `strictDepBuilds` stays true, `allowBuilds` names each build-script package, `dangerouslyAllowAllBuilds` is absent, and review covers each new entry.
- SUPPLY-03: `minimumReleaseAge` is at least 1440, and each exclude entry has a reason and leaves once the version ages out.
- SUPPLY-04: `trustPolicy: no-downgrade` is set, and each exclude has a reason.
- SUPPLY-05: `blockExoticSubdeps` stays true, and direct git or tarball dependencies have a recorded reason.
- SUPPLY-06: Every lockfile resolution points at the approved registry over HTTPS, linted in CI.
- SUPPLY-07: A new dependency passes existence, age, repo-link, and name-similarity checks before merge, with extra weight when an agent added it.
- SUPPLY-08: Dependabot covers `npm` and `github-actions`, groups version updates, keeps a cooldown of at least 3 days, and leaves security updates immediate.
- SUPPLY-09: CI fails on high or critical production advisories and any malicious-package advisory; dev-only findings go to triage; ignores carry a reason and expiry.
- SUPPLY-10: Third-party actions are pinned to a full SHA with a version comment, policy enforces it, and `actions/checkout` pins are at or after the 2026-07-20 backport for their own major. The per-major release for that backport is [unverified] here; the audit reads the `actions/checkout` release notes.
- SUPPLY-11: Each workflow sets top-level `permissions` to `{}` or `contents: read`.
- SUPPLY-12: No `pull_request_target`, `workflow_run`, or `issue_comment` workflow runs PR-controlled code or artifacts.
- SUPPLY-13: No attacker-controllable expression appears inside `run:`; such values pass through `env:`.
- SUPPLY-14: `actions/checkout` sets `persist-credentials: false` unless a later step pushes.
- SUPPLY-15: Workflows pass `zizmor` with no high findings.
- SUPPLY-16: CI auth to cloud, Vercel, and registries uses OIDC where supported.
- SUPPLY-17: The self-hosted runner serves private repos only, runs no fork-PR jobs, runs as a dedicated user without operator credentials, gives each job a fresh container without the host socket or home mounted, and alerts on unknown registrations.
- SUPPLY-18: Privileged and release cache keys stay out of reach of untrusted triggers.
- SUPPLY-19: AI agent config, hook, and MCP config changes get review like code.
- SUPPLY-20: Each repo has a recorded Scorecard result (or checklist) for `Pinned-Dependencies`, `Token-Permissions`, `Dangerous-Workflow`, and `Dependency-Update-Tool`.
- SECRET-01: Push protection is on for every repo, or `gitleaks` runs in pre-commit and CI where it is not licensed.
- SECRET-02: A scheduled full-history scan runs with network verification off, and every hit opens a rotation task unless shown to be a test value.
- SECRET-03: No secret appears in a `NEXT_PUBLIC_` variable or client bundle; Supabase secret and Clerk secret keys appear only in server code.
- SECRET-04: Production, Preview, and Development use different credentials; Preview holds no production database, payment, or email-sending secrets.
- SECRET-05: Vercel marks production secrets sensitive.
- SECRET-06: Deploy and publish secrets live in GitHub Environments with protected-branch rules.
- SECRET-07: A rotation runbook lists every credential class with steps and owner, and a compromise rotates every credential the machine or job could reach.
- SECRET-08: Tokens are fine-grained and expiring, with no classic tokens and no long-lived npm write token on developer machines.
- SECRET-09: Workflows never echo secrets, run `set -x` around them, or upload `.env` or `.npmrc` as artifacts.
- SECRET-10: AI coding agents cannot read `.env*` files, secret stores, or credential files, and agent sessions run without production credentials.
- SECRET-11: `.env*` except `.env.example` is gitignored, and `.env.example` holds names only.

## Unverified

- Exact incident package counts, CVE detail for Mini Shai-Hulud beyond secondary sources, and the tj-actions repo count.
- Which pnpm major made 1440 the `minimumReleaseAge` default, and npm's current install-script default.
- SLSA v1.1 date, and the npm token expiry figures (7-day default and a reported 90-day cap).
- JavaScript call-graph reachability in osv-scanner.
- GitHub Secret Protection pricing, current Vercel naming for forcing distinct Production values, and Vercel OIDC federation scope.

## Do not use as a rule

- "Zero `npm audit` findings": churn on dev-only advisories teaches overrides.
- "Has npm provenance, so it is safe": Mini Shai-Hulud shipped with valid provenance.
- "Pin every action SHA forever": stale pins miss security backports.
- "Set `ignoreScripts: true` globally": it disables the project's own scripts, and `strictDepBuilds` already covers dependencies.
- "Download count above N" as a pass or fail: hijacked packages had billions.
- Exact incident counts, CVE scores, and token-expiry numbers: sources disagree.
- A fixed `minimumReleaseAge` above a few days: it slows urgent fixes; use the exclude list instead.
- "Rotate all secrets every N days" as the main control: rotation on exposure and short-lived OIDC matter more.
- Any claim that private-repo `pull_request_target` is now safe by default: the 2026-12-02 block covers public repos only.
