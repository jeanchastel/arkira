---
name: privacy-audit
description: Use when asked what personal data a product holds, where it goes, how long it stays, and whether users can export and delete it, or when work stores personal data or verifies identity. Covers the DESIGN.md data list, retention, export and deletion, vendors such as Sentry and session replay, uploads, breach planning, and identity verification data. Reads code, migrations, and config only. Ends in a report and a fix plan. Not legal advice.
origin: arkira
---

# Privacy audit

Every standards path in this skill is relative to the Arkira harness root, which
`arkira context` prints as `Harness root:`.

The skill has two modes that read the same rules:

- **Build mode.** Work that stores personal data or verifies identity reads
  [references/build.md](references/build.md), a short checklist. It does not
  load the audit process below.
- **Audit mode.** The process below. It ends in a report and a fix plan.

This skill asks what personal data a product holds, why, where it goes, how long it stays, and whether a user can get it out or delete it. When the product verifies identity, it also asks what the app keeps from the vendor. The unit of analysis is the **data item**: each table, column, bucket, log, and vendor that holds personal data. Every finding traces to a check ID and a section of `security/security-baseline.md`. Audit one product per run.

Not for: attacks on the product, such as broken authorization or leaked secrets (use `security-audit`, which also owns the Platform and operations checks), harm between users (use `trust-safety-audit`), or launch readiness (use `production-audit`). The audit reads code, migrations, config, and the `DESIGN.md` Personal data section. It probes nothing, signs up no one, and sends no data out.

Each audit owns its checks. When another audit's report holds a problem with the same root cause, cite its finding ID; do not file it twice.

This audit is not legal advice. A legal finding says "confirm with counsel" and never says a product is compliant or non-compliant.

## Rule sources

The rules live in the baseline. This table names where; it copies no values. Each check line in a reference file names its section. The evidence behind each check ID sits in `governance/security-research/privacy-and-identity.md`; an audit does not load it.

| Concern | Source | Checks in |
|---|---|---|
| Data list, retention, export, deletion, vendors, uploads, breach plan | `security/security-baseline.md`, Personal data | references/data.md |
| Vendor storage, ID number hashing, vendor module, deletion, consent | `security/security-baseline.md`, Identity data | references/identity.md |
| Backups, platform accounts, agents, email domains, card data, logs | `security/security-baseline.md`, Platform and operations | `security-audit` references/platform.md |
| What the `DESIGN.md` section holds | `skills/design-system/references/design-md-schema.md`, Personal data | step 1 |

## Process

1. **Context, and the one stop.** Draft the data list from the schema, storage buckets, logs, and vendor SDKs, and compare it with the `DESIGN.md` Personal data section. Then stop once and ask, in one round with the host's structured question tool: the markets served, whether the product verifies identity, the laws counsel has confirmed, the retention periods, the vendors and their data processing agreements, and known incidents or requests. Show the draft as the default answer. Write the confirmed answers to the `DESIGN.md` Personal data section. This is the only stop before the report.
2. **Data inventory.** Run step 1 of [references/method.md](references/method.md): every data item with its fields, purpose, retention, and file path.
3. **Flow walk.** Run steps 2 and 3 of [references/method.md](references/method.md): where each item goes, and what export and deletion reach.
4. **Personal data.** Score [references/data.md](references/data.md).
5. **Identity data.** Score [references/identity.md](references/identity.md) when the product verifies identity. Otherwise mark it `not run: no identity verification`.
6. **Prove, then try to disprove, each finding.** A candidate becomes a finding only with a contract (a check ID and its baseline section), evidence (file:line, a migration, a config value, or a record), and one concrete correction. Then re-open the source and delete the finding if another finding has the same root cause, or if another audit's report already holds it.
7. **Write the report.** Use [references/report-template.md](references/report-template.md). Every required section, in order, ending with the fix plan.

Evidence is code, migrations, config, the repo's own tests, and the `DESIGN.md` section. A setting held only in a vendor dashboard is `not run: dashboard setting, ask the operator`, never assumed on. Never read, copy, or quote production personal data.

## Finding schema and severity

Use the finding schema in `skills/ui-audit/SKILL.md` (Finding schema) and the severity scale in `skills/ui-audit/references/heuristics.md` (Severity). Four changes:

- **ID** is `PRIV-<nn>`, numbered in the report. The check ID goes in Contract, with the baseline section, for example "PRIV-10, security-baseline Personal data".
- **Screens** becomes **Data items**: every table, column, bucket, log, and vendor the finding covers, one finding per root cause.
- **Severity** follows the harm to the user and how much data it reaches. A raw ID number or identity document in app storage, logs, or a vendor that should not hold it is Blocker.
- **Legal findings** carry their check ID and "confirm with counsel" in Fix. They state what the code does and carry no legal value.

## Fix plan

The report ends by grouping findings into fix candidates, as `ui-audit` does: each small, about one Executor dispatch, ordered by severity times reach, Blockers first. A candidate that closes a legal finding names the counsel question it depends on. The operator approves each candidate, and each approved one runs through `/goal`. The skill never dispatches.

## Quick reference

| Need | Where |
|---|---|
| Build checklist | references/build.md |
| Inventory and flow walks | references/method.md |
| PRIV checks | references/data.md |
| IDV checks | references/identity.md |
| PLAT checks | `skills/security-audit/references/platform.md` |
| Report structure and fix plan | references/report-template.md |

## Common mistakes

| Mistake | Fix |
|---|---|
| Passing deletion because the row is gone | Check Storage objects, vendor copies, and the deletion log too. |
| Treating a hashed email or ID as anonymous | PRIV-01: it is personal data with the same duties. |
| Passing Sentry because `sendDefaultPii` is unset | PRIV-17: `dataCollection` is set explicitly with every listed field off. |
| Copying a retention period or legal value into a finding | Name the check and the baseline section. |
| Filing a `security-audit` or `trust-safety-audit` finding again | Cite its finding ID. |
| Asking the operator more than once | One round in step 1; record later doubts as open questions. |

## Boundaries

Read-only on product source until the operator approves a fix candidate. The audit writes only two things, both uncommitted: the confirmed answers in the `DESIGN.md` Personal data section, and the report at `docs/audits/YYYY-MM-DD-privacy-audit.md` in the product repo, unless the operator names another place. Never write into the home directory. Run no package installs, no probes, and no network fetches. The first approved fix candidate adopts and commits the report and the `DESIGN.md` change.
