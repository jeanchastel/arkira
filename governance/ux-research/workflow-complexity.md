# UX research: workflow and complexity

Evidence for the Workflow and Complexity rules in [ux-standard.md](../ux-standard.md), and for
the per-task audit method. This file is reference only. It carries no rules of its own, and
audits never load it.

Grades use one four-level scale: Standard (formal or government service standard), Research
(peer-reviewed or controlled study), Design-system rule, and Practitioner (practitioner opinion).
Where a practitioner page summarises research, the grade names both. Folklore and rejected claims
sit only in the "Do not use as a rule" list at the end.

The research read about 30 sources directly.

## Evaluating tasks without users

**Cognitive walkthrough (CW).** <https://www.nngroup.com/articles/cognitive-walkthroughs/>. Grade:
Practitioner, summarising Research. Original: Wharton, Rieman, Lewis and Polson, 1994, in
*Usability Inspection Methods*. Unverified: citation seen, text not read.

- At each step, ask four questions: Will users try to achieve the right result? Will they notice
  the correct action? Will they link that action to their goal? Will they see progress afterward?
- Any "No" fails the step.
- Inputs are top tasks, a persona, and the screens. Decide what counts as a step before you start.
- NN/g calls CW "overkill" for standard patterns. Use it on new or complex flows.

**Streamlined CW (Spencer, CHI 2000).** The PDF itself was read; NN/g cites it as p353-spencer.pdf.
Grade: Research.

- Two questions per step: "Will the user know what to do at this step?" and "If the user does the
  right thing, will they know that they did the right thing, and are making progress towards their
  goal?"
- Ground rules: no designing, no defending a design, no debating cognitive theory, and the
  usability specialist leads.
- It collects design gaps, learnability problems, and flaws in the task. This form suits an AI
  auditor.

**KLM/GOMS.** <https://en.wikipedia.org/wiki/Keystroke-level_model> (secondary source). Original:
Card, Moran and Newell, CACM 23(7), 1980 (unverified: cited, not read). Grade: Research, read
second-hand.

- Operator times: K = 0.20 s at 55 wpm (0.28 s at 40 wpm). P (point) = 1.1 s. H (move hand
  between devices) = 0.4 s. M (mental preparation) = 1.35 s. R = system response time.
- Placement rules: Rule 0 puts an M before each command keystroke or point. Rules 1 to 4 delete an
  M when the user anticipates the action, or when it is part of a chunk or a terminator.
- Sauro's composite estimates: click a link 3.73 s, type in a field 2.32 s, scroll 3.96 s.
- Check: estimate seconds per core task, then compare before and after a change.

**Hierarchical task analysis (HTA).** <https://www.nngroup.com/articles/task-analysis/>. Grade: Practitioner.

- Break the goal into tasks, then subtasks, plus "plans" for which steps apply when (for example,
  a forgotten password).
- NN/g warns against relying only on simulation, which is what an auditor does. Label the output
  as estimated.

**Three-click rule.** <https://www.nngroup.com/articles/3-click-rule/>. Grade: Practitioner, citing Research.

- NN/g: no published study has supported the rule with data. Porter (2003) found no rise
  in abandonment beyond three clicks.
- Clicks differ in cost. On NYC.gov a task took 3 clicks, but the target was the 133rd link in a
  list.
- Check: count weighted interaction cost, not clicks.

**Interaction cost.** <https://www.nngroup.com/articles/interaction-cost-definition/>. Grade: Practitioner.

- Components: reading, scrolling, scanning, clicking, typing, page-load waits, attention shifts
  between windows, and holding information in memory.

## Managing complexity

**Progressive and staged disclosure.** <https://www.nngroup.com/articles/progressive-disclosure/>.
Grade: Practitioner, partly Research.

- Put frequent features up front, and keep the primary list short.
- Make the trigger to secondary features obvious, with good information scent.
- More than two levels "typically have low usability."
- Staged disclosure suits steps with little interdependence. Features that users switch between
  belong on one screen.
- Too many stages are a burden. Two screens can beat both one and five.

**Tesler's law.** <https://lawsofux.com/teslers-law/>. Grade: Practitioner (an aphorism; see
[psychology-trust.md](./psychology-trust.md)).

- Some complexity is irreducible. Move it into the system so users don't carry it.
- Tesler's rule of thumb: an extra engineering week beats a million users each losing a minute.
- The standard's defaults rule rests on the NN/g wizard and slips guidance below, not on this law.

**Feature fatigue.** Thompson, Hamilton and Rust, JMR 42(4), 2005. Grade: Research (unverified:
abstracts, the HBR page, and search summaries only).

- Buyers weight capability before use and usability after use.
- Reported numbers: 66% chose the model with the most features, and 56% preferred the simpler one
  after using it.

**Simple vs easy.** <https://www.infoq.com/presentations/simple-made-easy>. Grade: Practitioner
(unverified: search summary only, not fetched).

- Simple means one braid and is objective. Easy means familiar and is relative to the person.
- For audits: "easy for the developer who built it" is not evidence of simplicity.

**Accelerators.** <https://www.nngroup.com/articles/ui-accelerators/>. Grade: Practitioner.

- Accelerators are optional and never the only path.
- Show the shortcut inline beside the command. Reveal accelerators gradually.
- Add them only to frequent core actions. Don't override standard shortcuts.
- Give feedback, and provide undo for accelerator actions.
- The article does not cover command palettes.

**Complex applications.** <https://www.nngroup.com/articles/complex-application-design/>. Grade: Practitioner.

- Eight guidelines:
  1. Learning by doing, with safe exploration.
  2. Steer users toward more efficient methods.
  3. Flexible pathways that let users skip or go back.
  4. Help users track their actions and thinking so they can resume.
  5. Ease moves between tools, for example with export.
  6. Reduce clutter without reducing capability.
  7. Show secondary details without leaving the main screen.
  8. Make key information salient by removing noise.
- Also read: <https://www.nngroup.com/articles/usability-heuristics-complex-applications/>. It adds
  showing steps done and remaining for long waits, automatic version history, and live previews.

**Density.** <https://www.nngroup.com/articles/data-tables/>. Grade: Practitioner.

- Tables support four tasks: find, compare, view or edit a row, and act on records.
- The first column is a readable identifier. Order columns by importance.
- Filters are discoverable, and active filters visible. Freeze headers.
- Edit in place only in narrow tables. Use a nonmodal side panel for deep edits, not a modal.
- Allow at most 1 to 2 inline row actions. Provide checkboxes, batch actions, and one-click
  "Select All."
- No NN/g article sets numeric density rules.

**Modes.** <https://www.nngroup.com/articles/modes/>. Grade: Practitioner, in the tradition of Raskin and Norman.

- Mode slips happen because "the system doesn't clearly indicate its status."
- Show the active mode with at least two visual indicators.
- Avoid modes where a slip causes data loss.
- Quasimodes, which last only while the user holds a key, prevent slips but are harder to discover.
- "Modals are a heavyweight design choice."

**Empty states.** <https://www.nngroup.com/articles/empty-state-interface-design/>. Grade: Practitioner.

- Never show a totally empty container.
- Don't show "no records" while data is still loading.
- Explain what the area is for and link straight to the action that fills it. Optionally offer
  demo data.

## Flow design

**Forms.** <https://www.nngroup.com/articles/web-form-design/>. Grade: Practitioner, citing Research.

- Cut fields you can derive, defer, or drop.
- Use one column, radios rather than drop-downs for 2 to 3 options, and no placeholder-as-label.
- State requirements before submission. Don't offer Reset.
- Keep the user's input when showing an error.
- Seckler et al. (CHI 2014): users submitted 78% of guideline-compliant forms on the first
  try, against 42% of non-compliant ones.

**Baymard checkout.** <https://baymard.com/blog/checkout-flow-average-form-fields>. Grade: Research.

- The field count matters "far more than the number of steps."
- Average checkout: 11.3 fields over 5.1 steps. Most sites need about 8 fields.
- Hide optional fields such as Address Line 2 and coupon codes behind a link.
- Default billing details to shipping details. Delay account creation until the end.

**One thing per page (GOV.UK).** <https://www.gov.uk/service-manual/design/form-structure> (Standard)
and <https://designnotes.blog.gov.uk/2015/07/03/one-thing-per-page/> (Practitioner).

- Start with one question or decision per page, and merge pages only when research supports it.
- Write a question protocol: ask a question only if you know why you need the answer and what you
  will do with it.
- Put eligibility questions first, and branch so users see only relevant questions.
- The blog admits there is no quantitative data. Counterpoints: page-load waits, and users who
  need to gather paperwork. Tim Blackwell, quoted in the blog, found very long sequences
  overwhelming.
- Government internal tools for experts may merge pages.

**Wizards.** <https://www.nngroup.com/articles/wizards/>. Grade: Practitioner.

- Use a wizard for novice users, infrequent tasks, branching flows, or a fixed order.
- Avoid it for repeated tasks, bulk entry, or any-order work.
- Show every step. Name the next step on the button instead of "Next."
- Allow save and resume. Each step is self-contained.
- Reuse earlier choices as defaults.

**Undo vs confirm.** Grade: Practitioner.

- <https://alistapart.com/article/neveruseawarning/> (Raskin, 2007): habituation defeats warnings.
  "Never use a warning when you mean undo."
- <https://www.nngroup.com/articles/confirmation-dialog/>: confirm only serious or irreversible
  actions, and name the item and the outcome. Use buttons like "Delete file", not Yes/No, and no
  default Yes. Ask the user to type a word only for rare, catastrophic actions.

**Slips and error prevention.** <https://www.nngroup.com/articles/slips/>. Grade: Practitioner.

- Use constraints such as date ranges, sensible defaults, and forgiving formatting that cleans up
  input instead of rejecting it.

**Inline edit (Atlassian).** <https://atlassian.design/patterns/inline-edit>. Grade: Design-system
rule (unverified: the page returned empty, so this comes from search snippets only).

- Use inline edit where information changes often, such as an issue view. Use a textarea for long
  text to avoid losing unsaved work.

**Autosave.** Grade: Design-system rule (unverified: Grafana and Primer, from search snippets only;
no NN/g source found).

- Don't mix autosaved and explicitly saved controls in one form (Primer).
- Warn before leaving with unsaved edits. Confirm autosaves.

**Interruptions.** Grade: Research.

- Mark, Gudith and Klocke, CHI 2008 (PDF read from <https://www.ics.uci.edu/~gmark/chi08-mark.pdf>).
  People finished interrupted tasks faster with no loss of quality. The cost: "After only 20 minutes
  of interrupted performance people reported significantly higher stress, frustration, workload,
  effort, and pressure." Sample: 48 subjects.
- Iqbal and Horvitz, CHI 2007 (PDF read from
  <https://www.microsoft.com/en-us/research/wp-content/uploads/2016/11/CHI_2007_Iqbal_Horvitz-1.pdf>).
  Field study of 27 users over two weeks. After an email alert, getting back into the task averaged
  16 min 33 s; after an IM alert it averaged about 11 min. Users resumed windows less than 25%
  visible significantly later. Design implications: visible reminders of suspended tasks,
  automatically saving task context, easy access to suspended context, and replay of recent
  actions.

**Progress and status.** <https://www.nngroup.com/articles/progress-indicators/>. Grade: Practitioner.

- Show feedback immediately.
- Use a spinner with explanatory text for 2 to 10 s, and percent-done for 10 s or more.
- Show "3 of 50" for batch work, and let users stop long operations.

**Goal gradient.** Kivetz, Urminsky and Zheng, JMR 2006. Grade: Research (unverified: search summary only).

- Customers completed a coffee card of 12 stamps with 2 pre-stamped faster than a card of 10.
- Check: show progress, and count completed setup as progress already made.

**Notifications.** <https://www.nngroup.com/articles/indicators-validations-notifications/>. Grade: Practitioner.

- Indicators: passive, shown next to the element.
- Validations: stay until fixed, and say how to fix.
- Notifications: separate action-required from passive. Give context, because the user was doing
  something else.

## Enterprise and B2B practice

**Linear.** <https://linear.app/method/introduction>. Grade: Practitioner.

- "Purpose-built"; flexible tools that let everyone invent workflows create "chaos as teams
  scale"; "simple to get started with and grow more powerful"; "Say no to busy work." Nothing on
  keyboard design.

**Shape Up.** <https://basecamp.com/shapeup/1.3-chapter-04> and <https://basecamp.com/shapeup/1.2-chapter-03>. Grade: Practitioner.

- Breadboard: places (underlined), affordances (including copy) listed under each place, and
  arrows connecting them.
- Fat-marker sketch: for problems that are about 2D layout.
- Appetite, fixed time and variable scope. Ask "What's really going wrong?" One example shrank six
  weeks of work to one day.

**Stripe Apps patterns.** <https://docs.stripe.com/stripe-apps/patterns>. Grade: Design-system rule
(unverified: found by search, not read). Covers empty, loading, onboarding, and progress-stepping
patterns.

## Onboarding

**NN/g, Mobile app onboarding.** <https://www.nngroup.com/articles/mobile-app-onboarding/>. Grade: Practitioner.

- Default to no onboarding, and don't use it to cover bad design.
- Deck-of-cards tutorials are not recommended. Prefer contextual tips and walkthroughs where users
  learn by doing.

**NN/g, Mobile tutorials.** <https://www.nngroup.com/articles/mobile-tutorials/>. Grade: Research (70 users, 4 apps).

- Task success: 91% with the tutorial, 94% when skipped (not significant).
- Perceived ease: 4.92 with the tutorial, 5.49 when skipped (p = .047).
- So tutorials made the apps seem harder.

Time-to-value and checklist completion rates come only from vendors such as Whatfix and Appcues.
They remain unverified; treat them as practitioner claims at best.

## Draft checks

### CPLX: complexity

| ID | Check | Sources |
|---|---|---|
| CPLX-01 | Each core screen puts the top-frequency actions first. Secondary actions sit behind one labelled trigger. No disclosure deeper than 2 levels. | NN/g progressive disclosure |
| CPLX-02 | Every field and setting has a recorded reason (a question protocol). Fields the app can derive get removed, and fields it can defer get deferred. | GOV.UK, Baymard, NN/g forms |
| CPLX-03 | Complexity sits in the system: smart defaults, prefill from known data, and last-used values reused. The app never asks for what it already knows. | NN/g wizards, NN/g slips (Tesler as framing only) |
| CPLX-04 | No feature exists without a core task it serves. The audit flags unused or duplicate routes to the same function. | Thompson et al., NN/g progressive disclosure, Linear |
| CPLX-05 | Each mode change shows at least 2 cues. No mode in which a slip loses data. Modals only when the user must respond. | NN/g modes |
| CPLX-06 | Frequent actions have keyboard accelerators shown inline. Accelerators are never the only path. Standard shortcuts stay untouched. | NN/g accelerators, complex-app heuristics |
| CPLX-07 | Tables: readable first column, active filters visible, at most 2 row actions, bulk select plus batch actions, side panel instead of modal for deep edits. | NN/g data tables |
| CPLX-08 | Density matches the user. Expert, repeated work favours dense single-screen layouts. Novice or infrequent work favours staged layouts. | NN/g wizards, GOV.UK, complex-app guidelines |
| CPLX-09 | Users can see secondary details without leaving the screen (hover, popover, side panel). | NN/g complex apps #7 |
| CPLX-10 | Empty states explain the area, link to the first action, and never show "no data" while loading. | NN/g empty states |
| CPLX-11 | No up-front tour or deck-of-cards tutorial. Help appears in context, at the moment of need. | NN/g onboarding, mobile tutorials study |

### FLOW: workflow

| ID | Check | Sources |
|---|---|---|
| FLOW-01 | Every step of each core task passes both streamlined CW questions. | Spencer 2000, Wharton 1994 |
| FLOW-02 | Each core task has a recorded KLM estimate. The audit flags frequent tasks above budget. | Card et al., Sauro |
| FLOW-03 | Minimise fields before steps; field count matters more than step count. | Baymard |
| FLOW-04 | Use a wizard only for novice, infrequent, branching, or fixed-order tasks. It shows all steps, named next actions, and save and resume. Repeated tasks get a fast single-page path. | NN/g wizards |
| FLOW-05 | Steps that users alternate between stay on one screen. Independent steps may go in stages. | NN/g staged disclosure |
| FLOW-06 | Destructive or bulk actions offer undo (toast or trash). Confirmation only for irreversible, high-cost actions, with item-specific copy and outcome-labelled buttons. | Raskin, NN/g confirmation |
| FLOW-07 | Input fields constrain and forgive. The form states requirements before submit. It keeps input on error, and errors say how to fix. | NN/g slips, NN/g forms |
| FLOW-08 | No work is lost on navigation, refresh, or app background. Autosave or a guard on unsaved changes. An autosaved form may also guard while edits stay unsaved (autosave pending or failed). Never mix autosaved and explicitly saved controls in one form. | Primer, Grafana, Iqbal |
| FLOW-09 | Interrupted tasks resume with state intact: drafts, a "continue where you left off" entry point, and visible pending items. | Iqbal and Horvitz, NN/g complex apps #4 |
| FLOW-10 | Feedback within 1 s. Spinner with text for 2 to 10 s. Percent-done or "n of N" and cancel for 10 s or more. Long multistep jobs show steps done and remaining. | NN/g progress, complex-app heuristics |
| FLOW-11 | Multistep progress is visible, and work already done counts as progress. | Kivetz et al., GOV.UK blog |
| FLOW-12 | Notifications fall into action-required or passive, carry context, and never interrupt for passive events. | NN/g notifications, Mark et al. |
| FLOW-13 | No dead ends. Every terminal state (success, empty, error, permission denied) offers a next action and a way back. | NN/g empty states, complex-app heuristics |
| FLOW-14 | Pathways are flexible: back without data loss, skipping optional steps, any-order edits where the domain allows. | NN/g complex apps #3 |
| FLOW-15 | Questions that filter people out come first, and branching hides questions that don't apply. | GOV.UK form structure |
| FLOW-16 | Users can explore safely: preview, draft, version history. | NN/g complex apps #1 |

FLOW-17 (whole problem, joined-up channels) lives in [standards-and-methods.md](./standards-and-methods.md).

## Auditor method, run once per core task

**Inputs**

- The core-task list: 3 to 7 tasks, ranked by frequency and value.
- A persona for each task, novice or repeat.
- The route and component code.
- A screenshot of each state: initial, filled, error, empty, loading, success.

**Steps**

1. **Breadboard from the code.** List places (routes, dialogs, sheets), the affordances in each,
   and the connections between them. Flag places with no exit (dead ends) and duplicate routes.
2. **Build an HTA.** Write goal, subtasks, steps, and plans for branches (for example, a
   validation error or a missing prerequisite).
3. **Count per task.** Record steps, screens or page loads, fields (required and optional),
   decisions (choices with more than one option), mode changes, modals, context switches (leaving
   the task's place), and navigation depth from home.
4. **Estimate time with KLM.** Use P = 1.1, K = 0.28, H = 0.4, M = 1.35, and measured R. Apply
   Rule 0 and Rules 1 to 4.
5. **Run the streamlined CW.** Ask the two questions at each step against the screenshots. Attach
   evidence to each "No."
6. **Probe recovery.** For each destructive action: undo, confirm, or neither? For each step: what
   happens on refresh or back? Is error input kept? Can the user resume after leaving?
7. **Score the FLOW and CPLX checks** as pass, fail, or n/a, each with a file:line or screenshot
   reference.

**Outputs:** one table per task: counts, KLM seconds, CW failures, check results, and a ranked fix
list.

**Scoring (draft, in the research's P levels)**

- P1: a CW failure on a core task, any data-loss path, or a destructive action with no undo or
  confirmation.
- P2: KLM time or field count above budget on a frequent task, a dead end, or an unclear mode.
- P3: everything else.

Budgets are relative. Compare against the previous audit or a competitor's flow, not an absolute
number. Label every result "estimated, no users".

## Conflicts and resolutions

1. **One thing per page vs single page with fewer steps.** GOV.UK serves novice, infrequent,
   high-stakes forms. Baymard says fields matter more than steps. NN/g notes that features users
   alternate between belong together. Resolution: route by frequency and persona (FLOW-04,
   FLOW-05, CPLX-08). Repeat expert workflows get one dense screen; first-run setup gets staged
   steps.
2. **Undo vs confirm.** Raskin says replace warnings with undo; NN/g says use both for serious
   actions. Resolution: undo by default. Confirm only when undo is truly impossible.
   Examples: billing, sending externally, permanent delete.
3. **Progressive disclosure vs density for experts.** Resolution: disclosure decides which
   features show by default. Density decides how much data shows. Experts get dense data and
   accelerators, and features stay hidden until relevant.
4. **Click counts vs interaction cost.** Use the KLM and interaction-cost weighting. Never use a
   click cap.
5. **Onboarding.** The vendor push for tours conflicts with NN/g's test results. Side with NN/g:
   empty states plus contextual help.

## Unverified

- **Read only as secondary summaries or citations, not the originals:** Wharton et al. 1994; the
  original Card, Moran and Newell 1980 operator times; Thompson et al. full text; Kivetz et al.
  full text; Porter 2003.
- **Not fetched at all:** Raskin's *The Humane Interface* and Norman's mode-error work (covered
  only through NN/g's modes article); command-palette evidence; Zeigarnik and its replication
  status; numeric density rules from NN/g.
- **Fetched but unusable:** the Linear Method detail pages were not fetched (only the
  introduction); the Atlassian inline-edit page returned empty.
- **Vendor-only data:** time-to-value, checklist completion, and tour completion rates.
- **No NN/g autosave guidance found.**
- **Pages that returned 404:** NN/g "user-onboarding", NN/g "designing-for-complex-apps", NN/g
  "auto-forward", and Ström's density post (buttondown.com/mattstrom/archive/ui-density).

## Do not use as a rule

- **The three-click rule.** No published study supports it (NN/g, Porter 2003). Count weighted
  interaction cost instead.
- **The Zeigarnik effect.** Not verified; do not cite it. Resumption rests on Iqbal and Horvitz
  and on the Ovsiankina effect (see [psychology-trust.md](./psychology-trust.md)).
- **Tesler's law as evidence.** It is an aphorism. The defaults rule rests on NN/g wizards and
  slips.
- **Vendor onboarding metrics** (time-to-value, checklist and tour completion rates). Unverified
  vendor claims.
