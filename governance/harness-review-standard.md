# Harness Review Standard

Status: canonical. Synced to product repos via `/arkira-sync`.

## Why

As models improve, instructions written for an older model become constraints. A
CLAUDE.md rule that helped a weaker model can hold back a stronger one, and skills
or hooks built to compensate for past limitations become overhead once those
limitations are gone.

## Cadence

Review the harness every 3 to 6 months, and whenever performance plateaus after a
major model release.

## What to review

- CLAUDE.md hierarchy: remove rules that compensate for limitations the current
  model no longer has; keep the root file to pointers and gotchas.
- Skills: retire or merge skills that duplicate native model ability; confirm
  descriptions still trigger and `paths:` still scope correctly.
- Third-party skills: re-review each third-party skill against the project's
  own third-party-skills standard, confirm it is still pinned, the source is
  still allowed, and hooks are unchanged since the last review.
- Hooks: remove hooks that worked around tooling gaps now closed natively.
- Switches: retire switches whose behavior is now default or unnecessary.
- Downstream output quality: confirm the harness steers projects toward typed,
  maintainable, production-ready code with focused tests, explicit failure
  handling, minimal dependencies, and no generated scratch residue. Token savings
  never justify weaker correctness evidence or a hidden dependency blind spot.

## How

- Record what was removed and why in `CHANGELOG.md`. `VERSION.md` holds only the current release.
- Prefer deletion over accumulation; a smaller harness is faster and cheaper.
- Re-run the test and validation suites after pruning.

### Minimal-scope mandate

Every harness change must use the smallest viable patch that satisfies the
stated acceptance criteria. Before editing, name the requested outcome, the
minimal file set, and the focused evidence that will prove it. Do not add
generalized abstractions, speculative edge-case handling, extra workflow
ceremony, or unrelated cleanup.

Use the ponytail review as the default scope check. If the change passes its
focused acceptance checks, stop. Expand the scope only when a concrete test
failure, security concern, compatibility requirement, or explicit user request
requires it. Record the reason for any expansion in the implementation note or
review evidence.

This mandate applies to planning, implementation, review, and rollout. A plan
that cannot identify a minimal viable patch is not ready for implementation.

### Findings, guards, and coverage

- When review returns findings against the same mechanism more than twice,
  stop fixing findings. Compare the diff that deletes the mechanism with the
  diff that fixes it. Rewrite from scratch when the code to keep is smaller
  than the code to cut.
- A control documented as "not a security boundary" is decoration with a
  maintenance cost. Prefer accurate prose about the real exposure. Code that
  parses shell text inside a guard is a trust-boundary parser: offer to cut it
  before round 1, and answer a guard-coverage finding with a documented limit.
- Scale hardening to the deployment's real threat model. For one operator on
  their own workstation and private repositories, a hostile-tenant finding
  becomes an accurate note on the accepted risk, not new isolation. Real
  breakage and secret leaks off the machine are always fixed.
- A focused check proves that a change works, never that it broke nothing.
  Before changing shared data, a structure, or a file format, grep for every
  reader of it and run each reader's suite.
- Before widening an allow pattern, add negative tests for the class the design
  rejects. Cover each rejected name under each allowed prefix, at one nested
  depth or more. In a `case` statement, the deny arm comes before the allow arm.

### Release bump file set

Standards-repo maintainers: use the release bump file set in the standards repository `AGENTS.md`.
