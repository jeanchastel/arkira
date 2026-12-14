---
name: ui-audit
description: Use when asked for a UI audit, UX audit, or design review of an existing multi-screen product (web or mobile app), when asked to align UI with the standards, or when screens look or behave inconsistently across an app rather than in one component.
origin: arkira
---

# UI audit

Every standards path in this skill is relative to the Arkira harness root, which
`arkira context` prints as `Harness root:`.

The skill has two modes that read the same rules:

- **Build mode.** Work that changes UI reads
  [references/build.md](references/build.md), a short checklist. It does not
  load the audit process below.
- **Audit mode.** The process below. It ends in a report and a fix plan.

Audit an existing product across screens, not one screen at a time. The unit of analysis is the **pattern** (row anatomy, empty state, page header, delete action), and each screen either follows the pattern or departs from it. The core artifact is a screens × patterns matrix. Findings are evidence-backed, rated by user consequence, and end in one proposed unified pattern per category.

Not for: generating a new visual identity (use a design or frontend skill), WCAG compliance sign-off (use an accessibility skill; this audit covers keyboard and focus as usability), or functional bug hunting (use a debugging or click-audit skill; behavior bugs found along the way go in a separate list).

Not for workflow, navigation, or look-and-feel review: use `ux-audit`, which judges the experience against `governance/ux-standard.md`.

For a static site (`profile: static-web`), use only the scan and proposal steps of the matching static skill (`a11y-audit-aa`, `html-audit`, `responsive`, `css-tokens`, `perf-budget`) instead of repeating its checks here. A step that writes files, such as the `css-tokens` refactor that creates `styles/tokens.css` and rewrites stylesheets, runs only through an approved fix candidate.

## Rule sources

The rules live in the standards. This table names where; it copies no values.

| Concern | Source |
|---|---|
| Platform baseline per surface | `governance/design-standard.md`, Baseline |
| Rules and often-missed items | `governance/design-standard.md`, Rules and Often missed |
| Automated accessibility (axe) | `governance/design-standard.md`, Automated accessibility checks |
| Component stack | `theme/theme-standard.md`, Component Stack |
| Tokens, token-only styling | `theme/theme-standard.md`, Token Taxonomy and Token-Only Styling |
| Colour roles, states, contrast | `theme/theme-standard.md`, Colour Roles |
| Typography floor | `theme/theme-standard.md`, Typography Floor |
| Touch targets, mobile tokens | `theme/theme-standard.md`, Responsive and Mobile Token Layer |
| Motion | `theme/theme-standard.md`, Motion Token Layer |
| Native iOS and Android | `mobile/native-app-standard.md`, Requirements |
| Product deviations | the product `DESIGN.md`, 8. Accessibility (schema in `skills/design-system/references/design-md-schema.md`) |

A design-standard or theme-standard deviation the product `DESIGN.md` records with a reason is not a finding. The record never removes a failure class the native app standard sets.

## Process

1. **Scope.** Read repo guidance (AGENTS.md, CLAUDE.md, DESIGN.md, specs) and any named exemplar screens ("the target look"). Name the design system and whether an upstream owner (a shared package or sister product) controls it. Identify the surfaces (web, iOS, Android, macOS, Windows) and load the matching Baseline rows from the design standard. Record the scope in one paragraph at the top of the report.
2. **Screen inventory.** Every route, plus every major dialog, drawer, panel, menu, and the phone layout. For each: the route or trigger, and the components behind it (file paths). A surface missing from the inventory is a surface the audit silently skipped.
3. **Pattern inventory.** Use the categories in [references/patterns.md](references/patterns.md), plus any the product adds. For each category, find the **exemplar**: the screen that does it best or the one the team names as the target.
4. **Purpose check, per screen.** Before comparing patterns, ask of every screen: can a first-time user tell in five seconds what this screen is for and what to do next? Does its headline number mean what it appears to mean? Does it belong where the navigation puts it? A screen that fails gets a finding of its own (PURPOSE-UNCLEAR), even when it is internally consistent: unifying a confusing screen does not fix it.
5. **Evidence capture.** Rendered evidence beats code. If a signed-in browser tool is available, capture each screen at a desktop width and a phone width, light and dark, and name the files `<screen>-<width>-<theme>.png`. Never script a login; ask the user for screenshots instead. Walk at least one core task per surface as a first-time user: count clicks, back-tracks, and dead ends, and note every step that needs insider knowledge. For type, measure the computed style of each text role (font-size, font-weight, letter-spacing) and label it `Observed (rendered)`. With no browser, derive the values from code and label them `Observed (code)`.
6. **Cross-screen sweep.** For each pattern category, look at every screen side by side and fill the matrix row. Run the heuristics and named checks in [references/heuristics.md](references/heuristics.md) and the state inventory in [references/states.md](references/states.md).
7. **Standards sweep.** Check each screen against every row of the rule-source table that applies to its surface. A standards finding uses the same schema, severity, and confidence labels, and its Contract names the source section, for example "theme-standard, Colour Roles". The sweep adds a Standards row to the pattern matrix. Then run the standards checklist in every audit. It runs every item of each source section below that applies to the surface. Record each item as one line in the report's Standards conformance section, grouped by source section. Name the section; copy no item text or values.
   - **theme-standard, Pre-Ship Checklist.** Each item.
   - **theme-standard, Component Stack, Token Taxonomy, Brands and Dark Mode, and Token-Only Styling.** Each rule in each section.
     - **Primitive scales** (Token Taxonomy). Check every scale: colour, motion, target, breakpoint, typography, and spacing. Record one line per scale.
   - **theme-standard, Colour Roles.** Each item of State Values, Tint Rule, and Defect Rules, plus three checks:
     - **Token budget.** Count the added colour tokens against the Colour Roles budget. Stock shadcn tokens do not count. Each added token needs a reason in `DESIGN.md`.
     - **Token naming** (Two Layers, shadcn First and Minimum Role Set). shadcn names are canonical. Added tokens use the `x` and `x-foreground` pattern or a Minimum Role Set name. Aliasing shadcn names onto house names is a finding.
     - **Contrast from token values** (Contrast Floors). Resolve the token values. Compute every text and label role on every surface it appears on, in light and dark mode. Reuse the product's contrast test or helper when one exists. This needs no browser. Label it `Observed (code)`.
   - **theme-standard, Typography Floor, Responsive and Mobile Token Layer (touch-target token), and Motion Token Layer.** Each section.
   - **design-standard, Baseline.** Each row for a surface in scope.
   - **design-standard, Rules, Often missed, and Automated accessibility checks.** Each item.
   - **native app standard, Requirements, Pre-Ship Checklist, and Failure Conditions.** Native surfaces only. Each item.
8. **Prove each finding.** A candidate becomes a finding only with all three:
   - **Contract.** The exemplar, a documented design rule, a standards section, a platform convention, or a named heuristic it breaks.
   - **Runtime.** Proof that the code path reaches this surface: the file:line that renders it, or a screenshot.
   - **Correction.** One concrete change, naming the existing token, primitive, or exemplar to reuse.
9. **Try to disprove each finding.** Re-open the cited source. Delete the finding if the difference is deliberate, if another finding covers the same root cause, or if the fix would invent product intent. A difference is deliberate only when `DESIGN.md` records it as a deviation with a reason. A listing or description is not a record. An over-budget token count or a naming break stays a finding unless recorded that way. A record never removes a failure class the native app standard sets. A deliberate difference becomes an open question instead.
10. **Write the report.** Use the template in [references/report-template.md](references/report-template.md). Every required section, in order, ending with the fix plan.

## Finding schema

```text
ID              <CATEGORY>-<nn>, e.g. ROW-03, EMPTY-01; stable across the report
Severity        P0 | P1 | P2 | P3, rated on 4 Blocker | 3 Major | 2 Minor | 1 Cosmetic  (see heuristics.md)
Confidence      Observed (rendered) | Observed (code) | Observed (code); rendering Inferred | Inferred | Hypothesis
Screens         every surface it occurs on; one finding per root cause, not per screen
Evidence        screenshot file and/or file:line; quote labels verbatim
Why it matters  the user consequence, opening on the person, not on the rule
Contract        exemplar, design rule, standards section, or heuristic (e.g. "Nielsen #4", "PATTERN-DRIFT", "theme-standard, Colour Roles")
Fix             one change; reuse the named primitive or exemplar
Effort          S (copy, token, prop) | M (component or one screen) | L (flow, IA, system)
Owner           product | upstream design system
```

Severity is user consequence × frequency. A Minor issue on the screen used every day can outrank a Major on a settings page.

The report writes each rating as its P value alone: Blocker `P0`, Major `P1`, Minor `P2`, Cosmetic `P3`. Level names come from `governance/root-agents.md`. Ordering still follows consequence × frequency, not the P number, so a `P2` on a daily screen can come before a `P1` on a settings page. A contrast failure can be `P1` or `P0` here and order the fix plan. The review pass still reports design-standard and theme-standard deviations as advisory. Failure classes the native app standard sets, such as its P0 items, keep their own severity.

## Confidence is earned

Reading code tells you what exists, not how it looks or feels. A claim like "clicking does nothing", "text is unreadable", or "the layout is cramped" is `Observed (rendered)` only if you saw it. From code alone it is `Observed (code); rendering Inferred`. If the scope paragraph says screens were never rendered, the per-finding labels must say so too.

## Upstream design system

When another team owns the design system, classify each finding as **product** (fix here: wrong token used, primitive bypassed, local drift) or **upstream** (the token, font, button recipe, or primitive itself is the problem). Upstream findings go on the "push upstream" list and are not fixed in the product.

## Fix plan

The report ends by grouping findings into fix candidates. Each candidate is small (one pattern or one screen family, about one Executor dispatch). Order candidates by severity times reach. The operator approves each candidate, and each approved one runs through `/goal`. The skill never dispatches.

## Quick reference

| Need | Where |
|---|---|
| Build checklist | references/build.md |
| Pattern categories and what to compare | references/patterns.md |
| Nielsen 10, named checks, severity scale | references/heuristics.md |
| State inventory, loading, empty, error, destructive actions | references/states.md |
| Report structure and fix plan | references/report-template.md |

## Common mistakes

| Mistake | Fix |
|---|---|
| A flat list of per-screen issues | Fill the matrix first; findings come from its departures. |
| Code-only claims labeled as fact | Use the compound confidence label. |
| The same issue filed once per screen | One finding, all screens listed. |
| A fix per screen with no target | Each category ends with one proposed unified pattern. |
| Behavior bugs mixed into UX findings | Put them in the "behavior bugs seen" section. |
| Proposing a new primitive because two screens repeat a thing | Reuse the exemplar or existing primitive unless the report proves neither fits. |
| Mandating all ten states for every component | Inventory the states a view actually needs. |
| Copying a rule value into a finding | Name the standards section instead. |

## Boundaries

Read-only on product source until the operator approves a fix candidate. Run no package installs and no network fetches for rules. Write the report to `docs/audits/YYYY-MM-DD-ui-audit.md` in the product repo, uncommitted, unless the operator names another place; never into the home directory. The first approved fix candidate adopts and commits the report, so later candidates can cite its finding IDs from `main`.
