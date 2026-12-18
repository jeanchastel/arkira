# Report template

Write the report to `docs/audits/YYYY-MM-DD-security-audit.md` in the product repo. Include every section, in this order. A section with nothing to report says so in one line. Never put a secret, token, cookie, or bypass value in the report. User data goes in only when it carries the `rt-` prefix and this run's ID. Otherwise cite the evidence record.

```markdown
# Security audit: <product> (<date>, commit <sha>)

## 1. Scope and evidence
One paragraph: the product, the commit, the evidence used (code, migrations, policies, grants, CI results, probe records), the targets probed (local, isolated preview, or none), and what was not covered. Name any `trust-safety-audit` or `production-audit` report it cites, or say none exists.

## 2. Threat model
Assets; trust boundaries, each with its STRIDE letters and covering check IDs; the attack tree for reading another user's or tenant's data; the product's roles mapped to the fixture. Confirmed answers and incident leads from the step 4 stop, each lead with the finding ID that covers it or "checked, not confirmed" plus the evidence.

## 3. Entry point inventory
| Entry point | Kind | File | Identity check (file:line) | Access control per AUTHZ-02 (server file:line, or RLS and grants file:line) | Result |
One row per entry point from references/method.md section 1. A row may record intentional public access, such as a health endpoint. A row fails, citing its finding ID, only when observed access differs from the expected result per AUTHZ-02.

## 4. Isolation check
Target chosen for each probe group. For local: the Supabase URL source and whether it is local or non-production. For a preview: each config result from references/method.md section 4 and the PROBE-01 sentinel read result. For local only: the reason. Production was not probed.

## 5. Probe log
The probe list as approved, with the approval date and any probe the operator struck or moved. Then one line per probe: ID, target, identities, result, evidence record path, cleanup done. A probe not run says why, such as `not run: not approved`. State that no probe ran outside the approved list.

## 6. Conformance
One line for every check in references/authz-rls.md, authn.md, input-api.md, secrets-supply.md, platform.md, ai.md, and probes.md, grouped by file.
Each line says `pass`, `fail` plus the finding ID, or `not run` plus a reason, such as no AI feature, a dashboard setting not confirmed, or a probe not approved.
A check holding a volatile value states the installed version or setting, never the floor or window.

## 7. Findings, ranked by severity
Summary table: | ID | Sev | Conf | Entry points | Finding | Contract | Effort | Owner |
Contract names the check ID and the standard section, for example "RLS-07, auth-standard RLS on Clerk Claims".
Then one block per finding using the finding schema in SKILL.md.

## 8. Shared with other audits
Problems another audit's report already holds: its finding ID and the check here that shares the root cause. Not filed again.

## 9. What works (keep)
2-5 controls to preserve, each naming its check ID.

## 10. Open questions
Decisions the audit cannot settle, doubts that arose after the stop, and probes to propose for the next run.

## 11. Fix plan
Group findings into fix candidates. Each candidate is one entry point family, one table's policies and grants, or one check family, about one Executor dispatch. Order by severity times reach, P0 first. The operator approves each candidate before it runs through `/goal`.
One block per candidate:
- Objective: one sentence.
- Finding IDs: the findings it closes.
- Likely files: paths from the inventory.
- Acceptance: observable criteria, such as the PROBE-05 matrix cell that must change, or a test that reads a private column directly and is denied.
- Rotation: credentials to rotate first, or none.
- Non-goals: what it leaves alone.
- Suggested tier: Quick, Normal, or Elevated.
- Suggested focused check: the command that proves it.
```
