# Security research: safe red team methods

Evidence for the probe rules in [security-baseline.md](../../security/security-baseline.md). This file is reference only.

Check IDs are drafts until a standard cites them. A claim marked [unverified] never becomes a rule. Each family has one number sequence across this folder (see [frameworks.md](./frameworks.md)). Tool flags, template tags, and vendor limits live only in these files; recheck them against the installed tool before use. The expected result of every authorization probe comes from web-and-api.md AUTHZ-02.

Researched 2026-12-07. Scope: adversarial testing by one operator, or an agent acting for the operator, against a local stack or an isolated preview deployment the operator owns. Stack: Next.js App Router on Vercel, Clerk, Supabase Postgres with RLS, GitHub Actions.

## Summary

- The highest-yield probe for this stack is a two-user, two-tenant authorization matrix across every route handler, server action, PostgREST table, RPC, and bucket. Most real bugs here are IDOR and BOLA, not injection.
- PostgREST is reachable directly with the public anon key, so RLS must be tested there and in pgTAP, not only through the UI.
- Local tooling covers most needs with no third-party account: ZAP in Docker, nuclei, semgrep, gitleaks, osv-scanner, npm audit, the Supabase CLI, and pgTAP.
- Two tool defaults send data to third parties: trufflehog live verification and public interactsh servers.
- Rules of engagement: the operator approves each probe list; local first; preview only after an isolation check; production never; no DoS, destructive scans, or third-party targets.
- A preview pointing at the production Supabase project is the main way a "safe" test hits real user data.

## Grading key

Standard = OWASP, NIST, CWE, or a formal standard. Research = peer-reviewed or rigorous study. Industry framework = vendor-neutral industry guide. Practitioner = vendor docs, blogs. [unverified] = not checked against the primary source in this pass.

## Sources

| Source | URL | Date | Grade |
|---|---|---|---|
| OWASP Web Security Testing Guide v4.2 | <https://owasp.org/www-project-web-security-testing-guide/stable/> | 2020-12 [unverified] | Standard |
| OWASP API Security Top 10 2023 | <https://owasp.org/API-Security/editions/2023/en/0x11-t10/> | 2023-06 | Standard |
| OWASP ASVS 5.0 V8 Authorization | <https://github.com/OWASP/ASVS/blob/master/5.0/en/0x17-V8-Authorization.md> | 2025-05-30 | Standard |
| OWASP IDOR Prevention Cheat Sheet | <https://cheatsheetseries.owasp.org/cheatsheets/Insecure_Direct_Object_Reference_Prevention_Cheat_Sheet.html> | Living | Standard |
| OWASP SSRF Prevention Cheat Sheet | <https://cheatsheetseries.owasp.org/cheatsheets/Server_Side_Request_Forgery_Prevention_Cheat_Sheet.html> | Living | Standard |
| NIST SP 800-115 Technical Guide to Information Security Testing | <https://csrc.nist.gov/pubs/sp/800/115/final> | 2008-09 | Standard |
| ZAP Docker baseline scan | <https://www.zaproxy.org/docs/docker/baseline-scan/> | Living | Practitioner |
| ZAP Docker API scan | <https://www.zaproxy.org/docs/docker/api-scan/> | Living | Practitioner |
| Supabase, Test RLS with pgTAP | <https://supabase.com/docs/guides/database/postgres/testing-row-level-security> | Living | Practitioner |
| Supabase CLI testing and linting | <https://supabase.com/docs/guides/local-development/cli/testing-and-linting> | Living | Practitioner |
| Basejump supabase-test-helpers | <https://github.com/usebasejump/supabase-test-helpers> | Living | Practitioner |
| Supabase splinter (security advisor lints) | <https://github.com/supabase/splinter> | Living [unverified] | Practitioner |
| Supabase Branching | <https://supabase.com/docs/guides/deployment/branching> | Living | Practitioner |
| Supabase, Clerk third-party auth | <https://supabase.com/docs/guides/auth/third-party/clerk> | Living | Practitioner |
| Vercel Protection Bypass for Automation | <https://vercel.com/docs/deployment-protection/methods-to-bypass-deployment-protection/protection-bypass-automation> | Living (updated 2026-04) | Practitioner |
| Next.js data security guide | <https://nextjs.org/docs/app/guides/data-security> | Updated 2026-11-11 | Practitioner |
| CVE-2025-29927 (NVD) | <https://nvd.nist.gov/vuln/detail/CVE-2025-29927> | 2025-03-21 | Standard |
| nuclei and nuclei-templates | <https://github.com/projectdiscovery/nuclei> | Living | Practitioner |
| interactsh | <https://github.com/projectdiscovery/interactsh> | Living | Practitioner |
| semgrep CLI and registry | <https://semgrep.dev/docs/> | Living | Practitioner |
| gitleaks | <https://github.com/gitleaks/gitleaks> | Living | Practitioner |
| trufflehog | <https://github.com/trufflesecurity/trufflehog> | Living | Practitioner |
| osv-scanner | <https://google.github.io/osv-scanner/> | Living | Practitioner |
| npm audit | <https://docs.npmjs.com/cli/commands/npm-audit> | Living | Practitioner |
| zizmor (GitHub Actions static analysis) | <https://github.com/zizmorcore/zizmor> | Living [unverified] | Practitioner |
| Clerk webhooks (Svix signatures) | <https://clerk.com/docs/webhooks/sync-data> | Living [unverified path] | Practitioner |
| Clerk testing tokens (`@clerk/testing`) | <https://clerk.com/docs/testing/overview> | Living [unverified path] | Practitioner |

## Findings

Rules of engagement.

- NIST SP 800-115 and WSTG both frame testing around a scoped, approved target list. Standard.
- Vercel previews share env vars unless scoped, so a preview can read the production database. A preview is isolated only when its Supabase project ref differs from production, its env vars are scoped to Preview, a sentinel row seeded only in non-production is present, and its Clerk keys are test keys. Practitioner.
- DoS and load tools, full active scans, and intrusive templates can write data, lock accounts, and trigger billing or suspension on Vercel and Supabase. Probing Clerk, the Supabase platform, Vercel, Stripe, or email providers tests their service under their terms, not the app. Practitioner.
- trufflehog verifies secrets against live provider APIs by default; interactsh defaults to public OAST hosts. Both send data to third parties. Practitioner.

Authorization.

- The authorization matrix (ASVS 8.2.1 to 8.2.3, 8.4.1) seeds users A1 and A2 in tenant A, B1 in tenant B, one privileged role, and anonymous, and writes the expected result for each cell before running. Standard.
- A server action is reachable by replaying its `Next-Action` ID; a page-level check does not protect it. Practitioner.
- An anon-key sweep of every exposed table and RPC finds tables missing RLS. pgTAP tests that run as superuser bypass RLS and pass falsely. Practitioner.
- A replay with a foreign ID is only a finding when the ID is outside the caller's permitted scope; two members editing a shared organization resource is legitimate. Practitioner (inference from AUTHZ-02).

Authentication and session.

- Test the Clerk integration, not Clerk: no session, expired token, foreign-instance token, replay after revoke, and replay after demotion. Clerk testing tokens avoid scripting the UI or disabling bot protection. Practitioner.

Input, SSRF, and abuse.

- Schema fuzzing (wrong types, oversized strings, prototype keys) should produce 400, never 500 with a stack trace (Top 10 A10). Standard.
- SSRF probes need a local canary listener; private, loopback, link-local, encoded-IP, and redirect-to-private targets cover the OWASP SSRF list. Standard.
- Short bursts just above a limit prove a rate limit as well as load tests do. Two concurrent requests prove a race on one-per-user actions. Practitioner.

Webhooks.

- A forged, body-tampered, or stale request must get 4xx with no write. A replay of a completed delivery looks the same as a legitimate retry after a lost acknowledgment, so it gets 2xx with no repeated effect. Practitioner.

Supply chain and repository.

- gitleaks, osv-scanner, package-manager audit, semgrep with custom rules, zizmor, `supabase db lint` with splinter lints, and ZAP baseline all run locally or in CI with no account. `supabase db lint` alone does not check RLS. Practitioner.

## Checks

- PROBE-01: The operator approves the probe list for every run, local or preview; probes run locally by default; a preview probe needs a recorded isolation check first; production is never probed. (Program decision, 2026-12-07.)
- PROBE-02: No DoS, load, brute-force, full active scan, or intrusive template outside local, and no probe of a third-party service.
- PROBE-03: Every session leaves an evidence record and cleanup log, and test data carries a fixed prefix.
- PROBE-04: A protected preview is reached with the `x-vercel-protection-bypass` header read from env and redacted in output; protection is never disabled.
- PROBE-05: An authorization matrix test (users A1 and A2 in tenant A, B1 in tenant B, one privileged role, anonymous) covers every route handler, server action, exposed table, RPC, and bucket, with each expected result taken from AUTHZ-02.
- PROBE-06: pgTAP tests for every exposed table assert RLS is on and that each caller gets the AUTHZ-02 result, running as `anon` and `authenticated`, never superuser.
- PROBE-07: An anon-key sweep of every exposed table and RPC fails on any private row.
- PROBE-08: Each write path receives extra privileged fields, and the test asserts each privileged field stays unchanged; ignoring or rejecting the field both pass.
- PROBE-09: A captured server action replayed with another user's session is denied for a resource ID outside that user's permitted scope under AUTHZ-02, and succeeds for a shared resource that user may edit.
- PROBE-10: Every protected entry point denies no session, an expired session, and a foreign-instance token.
- PROBE-11: After revoke or demotion, ordinary session checks deny replays within the token lifetime, and a demoted admin's first destructive organization action is denied (AUTHN-11).
- PROBE-12: A schema fuzz of every action and handler treats any 500 or leaked stack trace as a finding.
- PROBE-13: Every rendered user-content field gets an XSS canary in local tests.
- PROBE-14: Every user-influenced outbound fetch is probed locally with private and redirect targets, using a local canary only.
- PROBE-15: Each rate-limited flow sends the limit plus a small margin and expects 429, under 100 requests per test.
- PROBE-16: Each one-per-user action has a two-request concurrency test asserting one effect.
- PROBE-17: Every webhook route tests missing, wrong, body-tampered, stale, and replayed signatures: 4xx with no effect for the first four, 2xx with no repeated effect for a completed replay.
- PROBE-18: CI runs gitleaks, osv-scanner, and the package audit on every PR, with no network verification of found secrets.
- PROBE-19: CI runs semgrep with the shared stack rules (unauthenticated action, service-role client outside `server-only`, raw HTML render, variable-URL fetch).
- PROBE-20: CI runs zizmor and fails on unpinned third-party actions and template injection.
- PROBE-21: CI runs `supabase test db` and an RLS-coverage query that fails on any exposed table without RLS or definer function without a fixed `search_path`.
- PROBE-22: ZAP baseline runs against preview after deploy; active scans run only locally.

## Unverified

- WSTG test IDs (cited from v4.2 memory) and WSTG v5 status.
- Current interactsh default hosts, the trufflehog no-verification flag spelling, semgrep registry ruleset names, and nuclei tag names.
- Vercel Supabase-integration env injection on branch previews.
- The current Clerk session token default lifetime in the probe context, and the Clerk docs paths for webhooks and testing tokens.
- Basejump helper fit with Clerk `sub` claims, which needs a hands-on check.
- Whether Vercel functions can reach any metadata endpoint; test the app's guard, not the platform.

## Do not use as a rule

- "Run a full ZAP active scan on preview." It writes data, can lock accounts, and may hit Clerk.
- "Use trufflehog default mode in CI." It verifies secrets against live provider APIs.
- "Use interactsh or a public request bin for SSRF." It sends request data to a third party.
- "Load test to find rate-limit gaps." Short bursts prove the same thing without cost or suspension risk.
- "RLS tested through the UI is enough." The anon key reaches PostgREST directly.
- "pgTAP tests that pass as postgres prove RLS." Superuser bypasses RLS.
- "Preview is safe because it is a preview." Env vars may point at production Supabase.
- "Any replay with a foreign ID must fail." A permitted shared resource must succeed.
- Ruleset and template tag names marked [unverified] as exact CI config until checked against the installed tool version.
