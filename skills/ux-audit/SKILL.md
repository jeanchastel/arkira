---
name: ux-audit
description: Use when asked whether an existing product is the right experience, beyond whether the build is sound. Covers navigation and menu order, long or confusing workflows, too much on screen, trust, and look-and-feel fit of a web app, native app, or brochure site. Also use when work changes flows or navigation. For build quality, states, and the design standards, use ui-audit.
origin: arkira
---

# UX audit

Every standards path in this skill is relative to the Arkira harness root, which
`arkira context` prints as `Harness root:`.

The skill has two modes that read the same rules:

- **Build mode.** Work that changes flows or navigation reads
  [references/build.md](references/build.md), a short checklist. It does not
  load the audit process below.
- **Audit mode.** The process below. It ends in a report and a fix plan.

`ui-audit` asks whether the team built the UI right. This skill asks whether it is the right experience: the structure, the flows, the trust, and the fit. The unit of analysis is the **top task**. The audit walks each top task through the navigation and then step by step, and every finding traces to a check ID and a section of `governance/ux-standard.md`. Audit one product per run.

Not for: pattern drift, states, heuristics, or the design and theme standards sweep (use `ui-audit`), choosing a new product's look (use `design-system`, `references/choosing.md`), WCAG sign-off (use an accessibility skill), functional bug hunting (use a debugging or click-audit skill), or harm between users on a social product, such as reporting, blocking, and moderation (use `trust-safety-audit`).

The audit is independent of `ui-audit` and needs no `ui-audit` report. When one exists, a problem both audits found cites the `ui-audit` finding ID; do not file it twice.

## Rule sources

The rules live in the standard. This table names where; it copies no values. Each check line in a reference file names its section.

| Concern | Source | Checks in |
|---|---|---|
| Profile (workflow app, native app, brochure site) | `governance/ux-standard.md`, Scope and profiles | every reference |
| Users, top tasks, context of use | `governance/ux-standard.md`, Context first | step 1 |
| ISO 9241-110 principles | `governance/ux-standard.md`, Principles | report, What works |
| Navigation, labels, order, settings | `governance/ux-standard.md`, Information architecture | references/navigation.md |
| Interaction cost, steps, undo, lost work | `governance/ux-standard.md`, Workflow | references/flow.md |
| Disclosure, defaults, density, modes | `governance/ux-standard.md`, Complexity | references/flow.md |
| Targets, memory load, signifiers, status | `governance/ux-standard.md`, Psychology and feedback | references/trust.md |
| Organisation, price, errors, permissions | `governance/ux-standard.md`, Trust | references/trust.md |
| Hard-fail list | `governance/ux-standard.md`, Deceptive patterns | references/trust.md |
| Fit, type, colour | `governance/ux-standard.md`, Look and feel | references/look.md |
| Tone dimensions | `governance/ux-standard.md`, Voice | references/look.md |
| Recorded exceptions | `governance/ux-standard.md`, Deviations | step 8 |

Contrast, the type floor, tokens, colour roles, and native platform rules stay with `ui-audit` and the standards it sweeps. The research files under `governance/ux-research/` hold the evidence; an audit does not load them.

## Process

1. **Context, and the one stop.** Draft the users, the top tasks in frequency order, and the context of use from the code, the specs, and `DESIGN.md` section 1. Name the profile. Then stop once and ask, in one round with the host's structured question tool: who the users are, the top tasks by frequency, the context (daily or occasional, desktop or phone), what feels wrong today, and, when no signed-in browser tool is available, optional screenshots of the top-task screens. Show the draft as the default answer. When section 1 already holds confirmed answers and the product has not changed since, skip the users, tasks, and context questions; still ask what feels wrong and, without a signed-in browser, for optional screenshots, in the same round. Write the confirmed answers to `DESIGN.md` section 1. Each "feels wrong" answer becomes a lead the audit must check and report on. This is the only stop before the report.
2. **Object and task inventory.** List the domain objects (nouns, not views), their relationships, and the top tasks. List every route, dialog, and sheet with its file path. A place missing here is a place the audit skipped.
3. **Navigation review.** Run [references/navigation.md](references/navigation.md). Do the expert tree walk for every top task: first click, directness, and success through the labels alone.
4. **Per-task method.** Run [references/method.md](references/method.md) on each top task, then score the FLOW checks in [references/flow.md](references/flow.md).
5. **Complexity sweep.** Score the CPLX checks in [references/flow.md](references/flow.md) on every core screen.
6. **Trust and deceptive pattern sweep.** Run [references/trust.md](references/trust.md) on every screen of the top tasks, plus sign-up, payment, cancel, and settings where they exist.
7. **Look-and-feel fit.** Run [references/look.md](references/look.md) against the brand adjectives and "not" list in `DESIGN.md` section 1.
8. **Prove, then try to disprove, each finding.** A candidate becomes a finding only with a contract (a check ID and its standard section), runtime proof (file:line or a screenshot), and one concrete correction. Then re-open the source and delete the finding if `DESIGN.md` records the difference as a deviation with a reason, if another finding has the same root cause, or if the fix would invent product intent. No deviation waives a DECEPT check.
9. **Write the report.** Use [references/report-template.md](references/report-template.md). Every required section, in order, ending with the fix plan.

Evidence is code plus rendered screens. When a signed-in browser tool is available, walk the top tasks rendered. Never script a login, and never stop again to ask for screens. Without a screen, use the code for what it proves, mark each visual check "unverified (no screen)", and finish the report.

## Finding schema and severity

Use the finding schema in `skills/ui-audit/SKILL.md` (Finding schema) and the severity scale in `skills/ui-audit/references/heuristics.md` (Severity). Three changes:

- **ID** is `UX-<nn>`, stable across the report. The check ID goes in Contract, with the standard section, for example "NAV-08, ux-standard Information architecture".
- **Confidence** keeps the `ui-audit` labels and adds "estimated, no users" to every finding. The report title and scope say it too. No audit here has user data.
- **Severity** follows the user consequence and frequency of the top task. Every DECEPT failure is Blocker.

## Fix plan

The report ends by grouping findings into fix candidates, as `ui-audit` does: each small, about one Executor dispatch, ordered by severity times reach. A failed LOOK check may propose re-running the `design-system` choosing method as an Effort L candidate. The operator approves each candidate, and each approved one runs through `/goal`. The skill never dispatches.

## Quick reference

| Need | Where |
|---|---|
| Build checklist | references/build.md |
| Per-task method: breadboard, counts, KLM, walkthrough, recovery | references/method.md |
| NAV checks | references/navigation.md |
| FLOW and CPLX checks | references/flow.md |
| PSY, MOT, TRUST, and DECEPT checks | references/trust.md |
| LOOK, TYPE, and COLOR checks | references/look.md |
| Report structure and fix plan | references/report-template.md |

## Common mistakes

| Mistake | Fix |
|---|---|
| Judging screens before naming users and top tasks | Step 1 comes first, always. |
| Counting clicks as the cost of a task | Count steps, fields, decisions, and waits, and estimate with KLM. |
| Asking the operator more than once | One round in step 1; record later doubts as open questions. |
| Filing a `ui-audit` finding again | Cite its finding ID. |
| A rule from folklore, such as a menu length limit | Cite a check ID, or drop the finding. |
| Copying a rule value into a finding | Name the standard section instead. |
| A "feels wrong" lead left out of the report | Report each lead as a finding or as checked and not confirmed. |

## Boundaries

Read-only on product source until the operator approves a fix candidate. The audit writes only two things, both uncommitted: the confirmed context in `DESIGN.md` section 1, and the report at `docs/audits/YYYY-MM-DD-ux-audit.md` in the product repo, unless the operator names another place. Never write into the home directory. Run no package installs and no network fetches for rules. Never script a login. The first approved fix candidate adopts and commits the report and the `DESIGN.md` change.
