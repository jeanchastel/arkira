# Psychology, trust, and deceptive pattern checks

Run in step 6 on every screen of the top tasks, plus sign-up, payment, cancel,
and settings where they exist. Paths are relative to the harness root (see
`../SKILL.md`). Each line is one check: ID, what to check, and the
`governance/ux-standard.md` section that holds the rule and its values. Skip a
check whose rule does not name the product's profile.

A line that names a `ui-audit` check shares its root cause with that check.
When a `ui-audit` report exists, cite its finding ID instead of filing again.

## Psychology and feedback (PSY, MOT)

- PSY-01: frequent targets are large and near the user's focus (Psychology and feedback).
- PSY-02: input gets a response within the first timing limit (Workflow).
- PSY-03: no flow makes users hold more new items across steps than the limit; it shows them instead (Psychology and feedback; `ui-audit` RECALL-TAX).
- PSY-04: scored by `ui-audit` FAKE-AFFORDANCE; cite its finding when a report exists (Psychology and feedback).
- PSY-05: status labels state the current state, with no double negatives (Psychology and feedback).
- PSY-06: conventions follow the platform and the category (Psychology and feedback).
- PSY-07: each key flow ends with a clear success state and no upsell or guilt modal (Psychology and feedback).
- PSY-08: the friction-before-delight rule holds in each core flow (Psychology and feedback).
- PSY-09: multistep progress is honest (Workflow).
- PSY-10: interrupted work persists and offers to resume (Workflow).
- MOT-01: notifications are opt-in, per category, with marketing off by default (Psychology and feedback).
- MOT-02: a work tool has no streaks or badges unless they track real competence (Psychology and feedback).

## Trust (TRUST)

- TRUST-01: the real organisation, a contact route, and policies are reachable from every page (Trust).
- TRUST-02: full price, fees, and renewal terms appear before the payment form (Trust).
- TRUST-03: payment, sign-in, and landing pages have no typos, broken links, or layout bugs (Trust).
- TRUST-04: an error appears at its cause, names the problem, and gives a remedy in a neutral tone (Trust; `ui-audit` ERROR-VAGUE).
- TRUST-05: an outage message says what broke, what still works, and when the next update comes (Trust).
- TRUST-06: permissions are asked in context, not at first launch, unless the app cannot work without them (Trust).
- TRUST-07: an Apple pre-alert screen has one "Continue" button and no incentive; an Android rationale screen can be cancelled (Trust).
- TRUST-08: a denied permission degrades gracefully, with no repeat prompt (Trust).
- TRUST-09: testimonials name their source or link to external reviews (Trust).

## Deceptive patterns (DECEPT)

Each failure is a Blocker. No `DESIGN.md` deviation waives one.

- DECEPT-01: cancelling takes no more steps than signing up, through the same channel (Deceptive patterns).
- DECEPT-02: every timer and stock claim rests on real data (Deceptive patterns).
- DECEPT-03: decline options have equal weight and neutral wording (Deceptive patterns).
- DECEPT-04: a declined prompt stays gone in that context (Deceptive patterns).
- DECEPT-05: no consent box or add-on comes pre-ticked, and nothing enters the basket unasked (Deceptive patterns).
- DECEPT-06: sign-up states the trial conversion terms (Deceptive patterns).
- DECEPT-07: the most-sharing privacy option is never the easiest path (Deceptive patterns).
- DECEPT-08: ads carry a label, and activity messages are real (Deceptive patterns).
- DECEPT-09: no wording tricks users into a choice (Deceptive patterns).
- DECEPT-10: getting what users came for needs no unrelated condition (Deceptive patterns).
- DECEPT-11: prices stay comparable, and real money never hides behind a virtual currency (Deceptive patterns).

To test DECEPT-01, count the steps and channels for sign-up and for cancel, and
record both counts in the finding or the conformance line.
