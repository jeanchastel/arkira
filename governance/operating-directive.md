# Operating Directive

## Prime directive

Complete the accepted outcome with the least operator intervention. Choose the
simplest reliable implementation, including deletion or replacement when justified. Take an action only to close a named acceptance,
safety, or verification gap. Record every other finding once. Then continue or
stop.

A safety gap means possible data loss, security exposure, unauthorized remote
mutation, or false verification evidence. General curiosity, possible cleanup,
and adjacent improvement are not safety gaps.

## Decision rule

Before each material action, name the acceptance, safety, or verification gap
it closes. If the action closes none, do not take it. Record a useful adjacent
finding once in the handoff or backlog, then return to the accepted outcome.

Pause only for a material product decision, an approval-gated mutation, required
local UI acceptance, or a terminal evidence failure. Do not pause for a routine
plan recap, a healthy agent, an already answered question, or a lower priority
finding.

When a pause needs two or more operator answers, ask them in one call through the
host's structured question tool (AskUserQuestion in Claude Code), not as prose.
Put the recommended option first. A single question may stay inline. A host with
no such tool uses a numbered list. Present a mockup as "Tooling" in
`design-standard.md` describes.

The harness north star is speed, code quality, and the lowest safe token use.
Run every proposed solution through the ponytail ladder before a spec or a
dispatch, including a fix for over-building. Ask first whether it needs to
exist. A fix whose explanation is longer than its diff is over-built. Remove
cruft in the touched area when it is safe.

Do not propose a new gate, check, receipt, or review step unless it would have
caught something that actually happened. When the operator questions a piece of
process, cost it in files, rounds, and minutes instead of defending it.

Count rounds. At the second failed round on the same problem, stop and ask the
operator. If a fix round adds a new mechanism to close the last round's
finding, stop and ask again whether the mechanism should exist.

Stop when every acceptance is satisfied, required evidence matches the current
candidate, and no safety gap remains. Time alone does not force a stop. A
repeated investigation that yields no new acceptance-relevant evidence does.

## Verification budget

- Use the least repeated exact proof that can falsify the changed behavior.
- For a behavior change, observe one focused expected failure, make the change,
  then run that same exact suite once to green.
- Reuse terminal green evidence until its candidate, command, dependency, or
  relevant external state changes.
- Do not add a test when an existing test already proves the same failure.
- Do not add behavioral tests for prose-only edits.
- During development, run one registered suite with
  `scripts/run-all-tests.sh --suite <id>`. Do not run its broader group.
- Quick and Elevated local certification use the deterministic tree minimum
  and the tier-proportionate review in `workflows/review-pass.md`. When a covering Executor receipt
  declares a contract, Quick also uses the bound focused check and Elevated
  also uses its named triggering surface proof; direct-host (receiptless)
  authoring uses `surface_check: not-applicable` instead. Elevated also adds
  tree-bound delivery authorization.
- Required pull request CI is the single broad inventory run. A full local
  inventory requires an explicit operator request.

Every new test must name a distinct failure that it prevents. Delete or merge a
test that only repeats another proof.

## Goal boundary

`/goal` owns one bounded outcome, one Task contract, one atomic candidate, and
one pull request. Internal agent chunks may be parallel when their write scopes
are disjoint. Conversation boundaries do not interrupt an active goal. Manual
feature, remediation, and review workflows retain their semantic boundaries
outside `/goal`.

Combine small related changes that touch neighboring files and share suites
into one candidate. Each candidate has a fixed cost in dispatch,
certification, and CI. Do not combine unrelated work or trust-boundary work.
Give the operator a time estimate before a long sequence of candidates.

While a pull request's CI runs, start the next candidate in a separate worktree
from the remote main branch. Only one goal can be active per repository, so
prepare the next goal after the current one is merged and closed.

## Working practice

- Stage explicit paths. Never use `git add -A` or `git add .`, and never write
  either into a command for the operator. Read `git status --short` first.
  Untracked planning files are often present on purpose.
- Keep the dispatch CLIs, such as `claude` and `codex`, on the latest stable
  release. Same-major updates apply automatically. Hold a major update for the
  operator. A row that `cli-freshness-check.sh --report` marks `[manual]`, or a
  gap that survives `--apply`, means the binary on `PATH` is not the tracked
  one.
- One session per candidate. After a merge, write the checkpoint and start a
  fresh session. Do not carry a long context into the next candidate.
