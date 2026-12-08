---
name: trust-safety-audit
description: Use when asked whether a social product keeps users safe from each other, or when work adds or changes a social surface (profiles, posts, comments, DMs, groups, media, live audio or video). Covers reporting, blocking, muting, restrictions, moderation and enforcement, proactive abuse defences, account safety, minors, and the legal duties of hosting user content. Ends in a report and a fix plan. Not legal advice.
origin: arkira
---

# Trust and safety audit

Every standards path in this skill is relative to the Arkira harness root, which
`arkira context` prints as `Harness root:`.

The skill has two modes that read the same rules:

- **Build mode.** Work that adds or changes a social surface reads
  [references/build.md](references/build.md), a short checklist. It does not
  load the audit process below.
- **Audit mode.** The process below. It ends in a report and a fix plan.

This skill asks whether one user can harm another through the product, and whether the product gives targets, moderators, and the law what they need. The unit of analysis is the **surface**: each place where one user's content or actions reach another user. The audit walks each surface as an attacker and as a target, and every finding traces to a check ID and a section of `governance/trust-safety-standard.md`. Audit one product per run.

Not for: attacks on the product itself, such as broken authorization, injection, or token trust (use `security-audit` when installed, `/security-review` for a diff, and `security/security-baseline.md`), production readiness (use `production-audit`), safety copy and trust signals (use `ux-audit`, Trust checks), or UI build quality (use `ui-audit`). The audit runs no live probes; red team probes belong to `security-audit`.

Each audit owns its checks. When another audit's report holds a problem with the same root cause, cite its finding ID; do not file it twice.

This audit is not legal advice. A legal finding says "confirm with counsel" and never says a product is compliant or non-compliant.

## Rule sources

The rules live in the standard. This table names where; it copies no values. Each check line in a reference file names its section.

| Concern | Source | Checks in |
|---|---|---|
| Surfaces, markets, sizes, ages admitted | `governance/trust-safety-standard.md`, Scope | step 1 |
| Harms register, assessments, size tracking | `governance/trust-safety-standard.md`, Risk assessment | references/legal.md |
| Report, block, mute, restrict, DM, filters | `governance/trust-safety-standard.md`, User controls | references/controls.md |
| Reports, statements of reasons, ladder, appeals | `governance/trust-safety-standard.md`, Reporting and enforcement | references/enforcement.md, references/legal.md |
| Trust tiers, limits, detection, impersonation | `governance/trust-safety-standard.md`, Proactive safety | references/controls.md |
| CSAM, NCII, removal orders, holds, size duties | `governance/trust-safety-standard.md`, Illegal content duties | references/legal.md |
| Moderator access, audit log, escalation, records | `governance/trust-safety-standard.md`, Operations | references/enforcement.md |
| Takeover, recovery, sessions, privacy, deletion | `governance/trust-safety-standard.md`, User-facing security | references/account.md |
| Age gate, under-age removal, teen rules | `governance/trust-safety-standard.md`, Minors | references/minors.md |
| Recorded exceptions | `governance/trust-safety-standard.md`, Deviations | step 10 |

The research files under `governance/trust-safety-research/` hold the evidence behind each check ID; an audit does not load them. The per-market legal reference that holds deadlines, holds, and thresholds is pending counsel review, so no check here states one.

## Process

1. **Context, and the one stop.** Draft the surface list and a harms register from the schema, routes, UI, and the `DESIGN.md` Safety section. Then stop once and ask, in one round with the host's structured question tool: the audience, the markets with user counts per market and the enterprise size, the ages admitted, and known incidents or complaints. Show the draft as the default answer. When the Safety section already holds confirmed answers and the product has not changed since, ask only for incidents. Write the confirmed answers to the `DESIGN.md` Safety section. Each incident becomes a lead the audit must check and report on. This is the only stop before the report.
2. **Surface inventory.** Run step 1 of [references/method.md](references/method.md): every surface with its tables, read paths, write paths, and UI places, each with a file path. A path missing here is a path the audit skipped.
3. **Per-surface walk.** Run the attacker and target walks in [references/method.md](references/method.md) on every surface.
4. **Controls.** Score [references/controls.md](references/controls.md). Every block, mute, and restriction needs UI, API, and RLS evidence under the method's evidence rule; a control that exists only in the UI fails (CTRL-06, CTRL-07, CTRL-12, ENF-06, ENF-07).
5. **Enforcement and operations.** Score [references/enforcement.md](references/enforcement.md).
6. **Legal.** Score [references/legal.md](references/legal.md) for each market served. Size-gated lines check that the data is captured; whether the duty applies at the product's size is a "confirm with counsel" item.
7. **Account.** Score [references/account.md](references/account.md).
8. **Minors.** Score the "every product" part of [references/minors.md](references/minors.md) on every product. Score the teen part only when the confirmed ages admitted include users under 18. Otherwise mark it `not run: adults only`.
9. **Prove, then try to disprove, each finding.** A candidate becomes a finding only with a contract (a check ID and its standard section), evidence (file:line, a policy, a test, or a screenshot), and one concrete correction. Then re-open the source and delete the finding if another finding has the same root cause, if the fix would invent product intent, or if `DESIGN.md` records the difference as a deviation that the Deviations section allows to waive it.
10. **Write the report.** Use [references/report-template.md](references/report-template.md). Every required section, in order, ending with the fix plan.

Every check family scores only the markets confirmed in step 1. A check whose standard rule names only markets the product does not serve is `not run: market not served`.

Evidence is code, schema, RLS policies, the repo's own tests, and screenshots. Run existing tests only on a local stack. Never post, report, message, block, or sign up as a real user in production. Never create, fetch, store, or describe harmful content; CSAM detection is judged from code and the vendor's test hashes or documented test path only. Without a rendered screen, use the code for what it proves and mark the visual part "unverified (no screen)".

## Finding schema and severity

Use the finding schema in `skills/ui-audit/SKILL.md` (Finding schema) and the severity scale in `skills/ui-audit/references/heuristics.md` (Severity). Four changes:

- **ID** is `TSA-<nn>`, stable across the report. The check ID goes in Contract, with the standard section, for example "CTRL-06, trust-safety-standard User controls".
- **Screens** becomes **Surfaces**: every surface and path the finding covers, one finding per root cause.
- **Severity** follows the harm to the target and its reach. Any path that lets a blocked, banned, or restricted user reach the data or action the control withholds is Blocker, and so is any failed check in Illegal content duties.
- **Legal findings** carry their check ID (a LAW ID, or PRO-40 for the EU removal-order contact, which has no LAW check), its market, and "confirm with counsel" in Fix. They state what the code does, not whether the law is met, and carry no deadline or threshold value.

## Fix plan

The report ends by grouping findings into fix candidates, as `ui-audit` does: each small, about one Executor dispatch, ordered by severity times reach, Blockers first. A candidate that closes a legal finding names the counsel question it depends on. The operator approves each candidate, and each approved one runs through `/goal`. The skill never dispatches.

## Quick reference

| Need | Where |
|---|---|
| Build checklist | references/build.md |
| Inventory, walks, UI and API and RLS evidence rule | references/method.md |
| CTRL and PRO checks | references/controls.md |
| RPT, ENF, and OPS checks | references/enforcement.md |
| LAW checks | references/legal.md |
| ACCT checks | references/account.md |
| MINOR checks | references/minors.md |
| Report structure and fix plan | references/report-template.md |

## Common mistakes

| Mistake | Fix |
|---|---|
| Passing a block because the button works | Find the API refusal and the RLS policy on every read path, or fail it. |
| Checking only the feed | Search, notifications, mention autocomplete, suggestions, digests, and chat are read paths too. |
| Writing "compliant" or "non-compliant" | Report what the code does and "confirm with counsel". |
| Copying a deadline, threshold, or age into a finding | Name the LAW check and the standard section. |
| Running teen checks on an adults-only product | Run the "every product" part only, and mark the teen part not run. |
| Asking the operator more than once | One round in step 1; record later doubts as open questions. |
| Filing a `security-audit` or `ux-audit` finding again | Cite its finding ID. |

## Boundaries

Read-only on product source until the operator approves a fix candidate. The audit writes only two things, both uncommitted: the confirmed answers in the `DESIGN.md` Safety section, and the report at `docs/audits/YYYY-MM-DD-trust-safety-audit.md` in the product repo, unless the operator names another place. Never write into the home directory. Run no package installs and no network fetches for rules. Never script a login. No probes against any deployment. The first approved fix candidate adopts and commits the report and the `DESIGN.md` change.
