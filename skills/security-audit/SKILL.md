---
name: security-audit
description: Use when asked whether attackers can break an app, or for a full security review of one product before launch or after a large change. Covers authentication with Clerk, authorization and RLS on Supabase, input, API, headers, secrets, supply chain, and AI features, by threat model, code review, and operator-approved probes on a local stack or an isolated preview. Never probes production. Ends in a report and a fix plan.
origin: arkira
---

# Security audit

Every standards path in this skill is relative to the Arkira harness root, which
`arkira context` prints as `Harness root:`.

This skill asks whether an attacker can break the product itself: read or change another user's or tenant's data, act without a valid identity, inject into a query, page, fetch, or model, steal a secret, or poison the build. It judges one product per run against `security/security-baseline.md` and `security/auth-standard.md`, and every finding traces to a check ID and a section of one of them.

Not for: one diff or PR before merge (use `/security-review`), production readiness across operations, data, and launch risk (use `production-audit`, whose security lens points here), harm between users such as blocks, mutes, reports, and moderation (use `trust-safety-audit`), or what personal data the product holds and whether users can export and delete it (use `privacy-audit`). Enforcement of blocks, mutes, and restrictions, including their API and RLS evidence, belongs there; this skill cites those finding IDs.

Each audit owns its checks. When another audit's report holds a problem with the same root cause, cite its finding ID; do not file it twice.

## Rule sources

The rules live in the standards. This table names where; it copies no values. Patch floors, CVE IDs, windows, and dates live only in the research files under `governance/security-research/`, and a check names the line that holds them.

| Concern | Source | Checks in |
|---|---|---|
| The access rule, column exposure | `security/security-baseline.md`, The access rule | references/authz-rls.md |
| Threat notes, data-flow diagram, attack tree | `security/security-baseline.md`, Design and threat modeling | references/method.md, references/authz-rls.md |
| Server entry points | `security/security-baseline.md`, Server entry points and authorization | references/authz-rls.md, references/input-api.md |
| Clerk identity, orgs, sessions, reverification | `security/auth-standard.md`, Clerk Identity and Organizations to Reverification | references/authn.md |
| RLS on Clerk claims, service role | `security/auth-standard.md`, RLS on Clerk Claims, Service Role Rules | references/authz-rls.md |
| Webhooks | `security/auth-standard.md`, Webhook Verification | references/authn.md |
| Input, API, caching, headers, logging | `security/security-baseline.md`, Input and output to Errors and logging | references/input-api.md |
| Secrets, supply chain, framework currency | `security/security-baseline.md`, Framework currency to Supply chain | references/secrets-supply.md |
| AI features | `security/security-baseline.md`, AI features | references/ai.md |
| Backups, platform accounts, agents, email domains, card data | `security/security-baseline.md`, Platform and operations | references/platform.md |
| Probes and rules of engagement | `security/security-baseline.md`, Testing and probes | references/probes.md |
| Severity | `security/auth-standard.md`, Failure Conditions | Finding schema below |

This skill never restates access. It judges every access decision per AUTHZ-02, every column exposure per AUTHZ-05, and every privileged column write per RLS-07.

## Process

1. **Inventory and threat model.** Run sections 1 and 2 of [references/method.md](references/method.md): every entry point with a file path, then assets, trust boundaries, STRIDE letters per boundary, and the attack tree.
2. **Code review by family.** Run section 3 of [references/method.md](references/method.md) and score [references/authz-rls.md](references/authz-rls.md), [references/authn.md](references/authn.md), [references/input-api.md](references/input-api.md), [references/secrets-supply.md](references/secrets-supply.md), [references/platform.md](references/platform.md), and [references/ai.md](references/ai.md) when the product has an LLM feature. Every access check needs the control that enforces AUTHZ-02 on each path, under the method's access evidence rule.
3. **Isolation check.** For every target, local and preview, run section 4 of [references/method.md](references/method.md) from config alone. For a local target, record the redacted project identifier the running app loads; it passes only when that project is local or non-production and the operator confirms the credential scope in step 4. When that cannot be shown, the probes that reach the database are not run. When a preview fails or leaves doubt, its probes move to the local stack, and only after the local check passes.
4. **The probe list, and the one stop.** Draft the list under section 5 of [references/method.md](references/method.md). Then stop once, in one round with the host's structured question tool, and ask the operator to approve the list for this run, to confirm the credential scope of the local project and of each provider the list names, to confirm the assets and roles in the threat model, to name known incidents, and to answer the dashboard settings the code cannot show. The operator may strike a probe or move it to local. This stop happens on every run, local or preview, and it is the only stop before the report.
5. **Probes.** Run only the approved list, under [references/probes.md](references/probes.md), with the PROBE-01 sentinel read first when a preview is a target. Never add a probe after approval; a new idea goes to Open questions for the next run. If the operator declines, mark every probe `not run: not approved` and go on.
6. **Prove, then try to disprove, each finding.** A candidate becomes a finding only with a contract (a check ID and its standard section), evidence (file:line, a policy or grant, a CI result, or a probe record), and one concrete correction. Then re-open the source and delete it if another finding has the same root cause, if the behavior is what AUTHZ-02 gives that identity, or if the standard records it as an allowed exception. This step also checks each incident lead from step 4.
7. **Write the report.** Use [references/report-template.md](references/report-template.md). Every required section, in order, ending with the fix plan.

### Probe safety

Before step 4, nothing runs: no probe, test suite, scanner, local stack, or request to any deployment. Steps 1 to 3 read files, config, and CI results already recorded. Production is never probed, whatever the operator's answer. A tool whose default mode sends data to a third party (live secret verification, a public OAST host, telemetry) runs only with that mode off, and the list names any data a tool sends off the machine. No DoS, load, brute-force, or active scan outside local (PROBE-02). Every planned operation that can reach an external provider, fixture setup and cache and AI probes included, runs only when its credential scope is confirmed non-production; production or unknown scope skips it (references/method.md section 4).

## Finding schema and severity

Use the finding schema in `skills/ui-audit/SKILL.md` (Finding schema), with these changes:

- **ID** is `SEC-<nn>`, stable across the report. The check ID goes in Contract with the standard section, for example "AUTHZ-02, security-baseline The access rule".
- **Screens** becomes **Entry points**: every route, action, table, bucket, or workflow the finding covers, one finding per root cause.
- **Confidence** is `Observed (probe)`, `Observed (code)`, `Inferred`, or `Hypothesis`.
- **Severity** uses P0 to P3 from the Severity Classes block in `ai-engineering/root/AGENTS.md`, refined by the auth standard's Failure Conditions; missing authorization on a protected read or write is P0 (AUTHZ-09). Severity follows the consequence, never the research grade.
- **Evidence** never holds a secret value, token, or user data; it cites the file, line, and evidence record.

## Fix plan

The report ends by grouping findings into fix candidates, as `ui-audit` does: each small, about one Executor dispatch, ordered by severity times reach, P0 first. A leaked secret's candidate starts with rotation (SECRET-07). The operator approves each candidate, and each approved one runs through `/goal`. The skill never dispatches.

## Quick reference

| Need | Where |
|---|---|
| Inventory, threat model, access evidence rule, isolation, probe list | references/method.md |
| AUTHZ and RLS checks | references/authz-rls.md |
| AUTHN checks, webhooks | references/authn.md |
| INPUT, API, caching, logging, HEADER checks | references/input-api.md |
| SECRET, SUPPLY, framework currency | references/secrets-supply.md |
| AI checks | references/ai.md |
| PLAT checks | references/platform.md |
| PROBE rules, fixture, and catalogue | references/probes.md |
| Report structure and fix plan | references/report-template.md |

## Common mistakes

| Mistake | Fix |
|---|---|
| Accepting or demanding "owner or organization" access | Write down what AUTHZ-02 gives each identity for that resource, then compare. |
| Passing a private column because the app never selects it | AUTHZ-05: read it directly through PostgREST; a view or omitted column does not count. |
| Passing RLS-07 on a column revoke | Read the table-level grants too, on insert and on update. |
| Failing PROBE-08 because the server ignored the field | The privileged field stayed unchanged; that passes. |
| Expecting every replay with a foreign ID to fail | PROBE-09: a shared row the caller may edit must succeed. |
| One user per tenant in the fixture | Two members in tenant A, one in tenant B, anonymous (references/probes.md). |
| A cache or retrieval keyed on user alone or tenant alone | API-05, AI-10, AI-11: every dimension AUTHZ-02 reads; test an org switch. |
| Indexing a private column beside a shared one | AI-10: the passage holds only fields every retriever may read. |
| Passing a webhook that records the delivery ID before its write commits | AUTHN-09: acknowledge only after the effect and the record commit together. |
| Trusting the token role for a demoted admin's destructive action | AUTHN-11 and PROBE-11: the app denies the first destructive action after demotion. |
| Logging a raw database error or a full private prompt | API-08 and AI-15: allowlisted fields and metadata only. |
| Passing a version because it exceeds some floor | AUTHN-04, AUTHZ-08: compare against the floor for its own major. |
| Copying a floor, CVE, or window into the report | Cite the check ID and the installed version. |
| Probing before approval, or probing production | Step 4 first, every run; production never. |

## Boundaries

Read-only on product source until the operator approves a fix candidate. The audit writes only two things, both uncommitted: the report at `docs/audits/YYYY-MM-DD-security-audit.md` in the product repo, unless the operator names another place, and probe evidence records under a gitignored path in the product repo. Never write into the home directory. Run no package installs. Never print or store a secret value. Probe identities exist only in the product's non-production identity provider (the Clerk development instance, or Supabase Auth on a legacy product), and cleanup deletes them; Clerk-only checks on a Supabase Auth product are `not run: Supabase Auth product`. Cleanup removes only what this run created and never resets the operator's development database. The first approved fix candidate adopts and commits the report.

- `/security-review` owns line-level review of one diff before merge. Run it on each fix candidate's diff; this skill does not replace it.
- `production-audit` owns launch readiness across its other lenses; its Security And Auth lens cites this skill's report.
- `trust-safety-audit` owns harm between users and the UI, API, and RLS evidence for blocks, mutes, and restrictions; this skill cites its finding IDs and files none of its checks.
