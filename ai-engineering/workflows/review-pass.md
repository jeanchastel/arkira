# Review Pass Workflow

## Objective

Verify the exact candidate in proportion to risk. Reject AI slop.
Return publish authority only after the required evidence is complete.
Tier selection follows [tier-routing.md](./tier-routing.md).

Quick needs a go Verifier dispatch, or a no-go with no P0 finding, which counts as advisory; a failed
or unresolvable Verifier still blocks the candidate.
Elevated requires a concrete dispatched Verifier. A substantive Verifier edit invalidates that review.
A `go` verdict, or an advisory Quick `no-go`, ends the review loop. Record its advisory
findings as follow-ups for a later candidate; do not edit the candidate and re-run the
Verifier to clear them.

Manual review begins in a fresh conversation with the sealed candidate handoff. A dispatched
Verifier already provides an isolated context and satisfies this conversation boundary.
The Verifier does not load the candidate repository's instruction files (Codex runs with
`project_doc_max_bytes=0`, Claude with `--setting-sources user`).

Use the callable `arkira:coding` skill from the resolved plugin for reuse and task discipline.

## Common Checks

Every tier:

1. Read the request and controlling spec or plan.
2. Inspect the actual diff and preserve existing work outside scope.
3. Apply the repository's AI Slop Detection and surgical-change rules.
4. Verify tests are meaningful, failure paths are covered, and reported commands match reality.
   Check changed code against `governance/code-quality-standard.md` and cite each finding by
   section and rule name. Do not block on a size number alone when the code reads clearly.
   Check new names against `governance/naming-standard.md` and cite the rule by name. A name
   that a named exception rule allows is not a finding.
   A spec the diff adds under `docs/specs/`, dated 2026-12-22 or later, has the five slot headings in `governance/engineering-vocabulary-standard.md`; a missing heading is P2, and older specs are exempt.
   Check changed server code, policies, grants, and AI features against
   `security/security-baseline.md`. Missing authorization on a protected read or write is P0.
5. When UI changed, inspect the rendered journey at relevant viewports and verify interaction,
   responsive behavior, accessibility, loading, empty, and error states. Use the applicable
   trigger-matched UI capability; do not impose UI ceremony on non-UI changes.
   Check flows and navigation against `governance/ux-standard.md`, as advisory.
   Check social features against `governance/trust-safety-standard.md`, as advisory.
   Check UI against `governance/design-standard.md` and the typography floor and
   colour roles in `theme/theme-standard.md`, using the `ui-audit` skill's rule sources and
   build checklist. Report a deviation as advisory, never P0 or
   P1 on that basis alone, and skip a deviation the product `DESIGN.md` records. Audit severity in
   a `ui-audit` report is separate from these P levels. For web UI, run
   the `web-design-guidelines` skill when it is installed; a missing skill is not a failure.
   When the product has Playwright UI tests, check that the axe pass from the design standard
   exists and uses the full tag set, including `wcag22aa` and `best-practice`.
   When customer-facing copy changed, verify rendered UI, transactional email, and notification copy
   contains no em dashes. En dashes are allowed, for example in ranges.
6. Run post-diff routing. Continue under the highest resulting tier.
7. Stage the exact intended candidate. Candidate-gate certification binds the focused evidence,
   deterministic tree minimum, and code-quality review to that tree. Full CI is separate and explicit.
8. Before publish, verify `git status --porcelain` and relevant history. Reject unauthorized
   commits, staging, or remote mutations from either authoring mode.

When the candidate requires a full local proof, run `bin/arkira gate <repo> validate --full-ci`
once after staging. Certification reuses matching proof. Run it again only after a documented
invalidation.

## Quick

Perform the common checks, then certify the complete staged candidate once. The default runs the
bound focused check and the deterministic Quick minimum, then dispatches one configured
code-quality Verifier at high effort. A failed dispatch blocks the candidate. Do not run baseline or
full CI locally unless the operator explicitly asks for a full local proof.

## Elevated

Perform the Quick checks plus:

- Run the surface-specific security, data, migration, payment, auth, infrastructure, secrets, or CI
  check that triggered Elevated.
- Candidate-gate dispatches a distinct second-opinion Verifier through
  `role-run.sh verifier structured_reviewing` at xhigh effort. It must resolve to a concrete
  provider and model, never `host-session`, and must not be the author.
- Resolve all blocking findings and rerun invalidated evidence against the changed candidate.
- P2 and P3 findings are advisory. They do not require another implementation or review pass.
  Record each one as a follow-up in the repository backlog. Fix one now only when it is a few lines
  in a file the change already touches, and a repair is happening anyway.
- Require the exact candidate's tree-bound validation record and concrete independent Verifier evidence. These are the authorization to publish and arm GitHub auto-merge.

## Failure Rules

- Missing, timed-out, stale, or candidate-mismatched evidence fails closed.
- Focused evidence, the deterministic tree minimum, and code-quality review form the ordinary
  staged-tree certification path for Quick and Elevated.
- A substantive edit after review invalidates that review.
- The host orchestrator owns commit, push, deployment, database, and publication operations.
- Required remote PR CI remains mandatory after publication and is the broad inventory proof.
  GitHub completes native auto-merge only after those strict checks pass. A changed head, failed
  check, conflict, or missing permission leaves the PR open for a reported human decision.

## Required Output

- Final tier and trigger evidence.
- Candidate identity and working-tree state.
- Findings with direct file evidence.
- Exact checks and terminal outcomes.
- Auto-merge status or the exact reported delivery blocker.
- Go or no-go recommendation.
- Closed review handoff after the recommendation is recorded.

`ai-engineering/runtime/schemas/verifier-verdict.json` is frozen per the
candidate-gate standard (in the canonical standards repository) and does not
itself require a non-empty `findings` array or per-finding evidence fields on
a `go` verdict; a schema-only reviewer could return `{"verdict":"go","findings":[]}`.
The "Findings with direct file evidence" requirement above is enforced by
the prompt contract given to the reviewer, not by the schema. Tightening
the schema requires amending the standard first and recertifying every
cached attestation; tracked as issue #413, deferred.
