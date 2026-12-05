# Workflow and complexity checks

Score FLOW in step 4, once per top task, from the per-task method in
`method.md`. Score CPLX in step 5 on every core screen. Paths are relative to
the harness root (see `../SKILL.md`). Each line is one check: ID, what to
check, and the `governance/ux-standard.md` section that holds the rule and its
values. Skip a check whose rule does not name the product's profile.

A line that names a `ui-audit` check shares its root cause with that check.
When a `ui-audit` report exists, cite its finding ID instead of filing again.

## Workflow (FLOW)

- FLOW-01: every step of the task passes both walkthrough questions (Workflow).
- FLOW-02: the task has a KLM estimate, compared with the last audit or a competitor (Workflow).
- FLOW-03: fields were cut before steps, and each field has a recorded reason (Workflow).
- FLOW-04: wizard or single page fits the users and the task frequency (Workflow).
- FLOW-05: steps users switch between share one screen (Workflow).
- FLOW-06: destructive and bulk actions offer undo, and confirm only when undo cannot work (Workflow; `ui-audit` DESTRUCT-UNGUARDED).
- FLOW-07: input is constrained and forgiving, requirements show before submit, and an error keeps the input (Workflow).
- FLOW-08: navigation, refresh, and backgrounding lose no work; autosaved and explicitly saved controls never share a form (Workflow).
- FLOW-09: interrupted work resumes with its state, through drafts or a continue entry point (Workflow).
- FLOW-10: response and progress feedback meet the timing limits (Workflow; `ui-audit` SILENT-ACTION).
- FLOW-11: multistep progress is visible, and finished work counts (Workflow).
- FLOW-12: notifications separate action-required from passive, and passive ones never interrupt (Workflow).
- FLOW-13: success, empty, error, and denied states in the task each offer a next action and a way back (Workflow; `ui-audit` DEAD-END).
- FLOW-14: users can go back without losing data and skip optional steps (Workflow).
- FLOW-15: screening questions come first, and branching hides the rest (Workflow).
- FLOW-16: users can explore safely through preview, drafts, or version history (Workflow).
- FLOW-17: the task is mapped end to end, including email and support steps outside the app (Context first).

## Complexity (CPLX)

- CPLX-01: frequent actions come first; secondary ones sit behind one labelled trigger within the depth limit (Complexity).
- CPLX-02: every field and setting has a reason; derivable fields are gone and deferrable ones deferred (Workflow).
- CPLX-03: defaults, prefill, and last-used values carry the complexity; the app never asks for what it knows (Complexity).
- CPLX-04: every feature serves a core task, with no duplicate routes to one function (Complexity).
- CPLX-05: each mode shows enough cues, no slip in a mode loses data, and modals appear only when a response is needed (Complexity).
- CPLX-06: frequent actions have shown shortcuts, never as the only path (Information architecture).
- CPLX-07: tables lead with a readable identifier, show active filters, and allow bulk actions (Complexity).
- CPLX-08: density matches the users: dense for repeat experts, staged for novices (Complexity).
- CPLX-09: secondary details open in place, such as a side panel for deep edits (Complexity).
- CPLX-10: empty states explain the area, link to the first action, and never say "no data" while loading (Complexity; `ui-audit` STATE-GAP).
- CPLX-11: no up-front tour; help appears in context at the moment of need (Complexity).

## Recording

One table per top task in the report: counts, KLM seconds, walkthrough
failures, then each FLOW check as pass, fail plus finding ID, or n/a with a
reason. CPLX results go in the conformance section, one line per check.
