# Per-task method

Run in step 4, once per top task, before scoring the FLOW checks in `flow.md`.
Paths are relative to the harness root (see `../SKILL.md`). Inputs: the task,
its users (novice or repeat, from step 1), the route and component code, and a
screenshot of each state when one is available.

## 1. Breadboard from the code

List the places the task touches (routes, dialogs, sheets, panels), the
affordances in each (buttons, fields, links, and their copy), and the
connections between them, each with a file path. Flag a place with no exit and
two routes to one function.

## 2. Break the task down

Write the goal, its subtasks, and their steps. Add a plan for each branch, such
as a validation error, a missing prerequisite, or a forgotten password.

## 3. Count

- steps and screens or page loads
- fields, required and optional
- decisions: choices with more than one option
- modes and modals entered
- context switches: leaving the task's place to look something up
- depth: navigation levels from home to the task's first step

## 4. Estimate time with KLM

Write the task as operators: K keystroke 0.28 s, P point 1.1 s, H hand move
between devices 0.4 s, M mental preparation 1.35 s, R system response as
measured or estimated. Put an M before each command keystroke or point, then
drop it where the user anticipates the action or it is part of a chunk. Sum the
seconds. The number is for comparison with the last audit or a competitor's
flow, never an absolute budget. Label it "estimated, no users".

## 5. Two-question walkthrough

At each step, against the rendered screen, or the code when no screen is
available, ask:

1. Will the user know what to do at this step?
2. If they do the right thing, will they know it worked and that they are
   getting closer to the goal?

Any "no" fails the step (FLOW-01); attach the evidence. Mark a step that needs
a screen "unverified (no screen)"; never stop to ask for one. Record and move on.

## 6. Probe recovery

- Each destructive action: undo, confirm, or neither?
- Each step: what happens on refresh, on back, and on leaving the app?
- An error: does the input survive?
- After an interruption: can the user resume, and from where?

## Output

One table per task in the report: the counts, KLM seconds, walkthrough
failures by step, and the FLOW check results from `flow.md`.
