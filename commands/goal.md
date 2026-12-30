---
description: Turn one accepted outcome into an exact verified pull request with minimal interruption.
---

# /goal

Turn `$ARGUMENTS` into one bounded outcome, one Task contract, one atomic
candidate, and one coherent delivery unit. Follow `governance/operating-directive.md`
and the callable `arkira:coding` skill. Choose the Definition of Done before work:
code-only, reviewed PR, merged PR, verified preview, or verified production.
Do not force a code-only task through publication or deployment.

## Contract

1. Convert the objective into observable acceptance criteria and a nonempty
   non-goal list. Declare allowed, protected, and adopted paths. Adopted paths
   must match pre-existing dirty paths exactly.
2. Reuse an approved spec or plan when one exists. Otherwise create only the
   artifact required to remove a material implementation ambiguity.
3. Create one schema-version-2 Task contract. Include the verification tier,
   one exact focused check, structured UI policy, immutable harness content
   digest, and explicit model and effort. Unless the operator chose otherwise,
   the default is `claude-opus-5-5` at medium effort for the quick tier
   and at high effort for the elevated tier. On a machine that adopted a newer
   model, the default is that model; `/arkira-role status` names it. The gate
   reviews at high effort for quick and xhigh for elevated. The gate does not
   support the high-assurance tier yet. An explicit operator
   choice is authoritative. `prepare` rejects a digest that does
   not equal the active snapshot; in a development snapshot that snapshot
   requires `ARKIRA_HOME_DEV=<repo>`, so resolve it with `bin/arkira harness
   resolve <repo>` under that same environment before writing the digest.
4. If the host exposes no goal control (for example Claude Code or Zed), skip
   this step and use `--provider none` for `bind-delivery` (see Delivery).
   Otherwise set or resume the native platform goal with supported runtime
   controls and read back its actual active state. A prompt does not reactivate
   a blocked goal. Preserve explicit pause, cancellation, budget limits, and
   user-action blockers.
5. Run `bin/arkira goal <repo> prepare --contract <file> --plan <file>`. This
   binds the contract, plan, branch, HEAD, worktree tree, and harness snapshot.
   Then run `bin/arkira goal <repo> start`.

Do not pause after routine planning. Pause only for a material product decision,
an approval-gated mutation, required local UI acceptance, or terminal evidence
failure.

## Delivery

Use one writer when the work is ordered or too small to offset dispatch cost:

```text
bin/arkira task <repo> dispatch --contract <file>
bin/arkira task <repo> watch <job-id>
```

If the session is interrupted, run `bin/arkira task <repo> recover`, then watch
the recovered job. Do not duplicate a healthy run.

A Claude Code Executor repair adds `--resume <job-id>` to continue the earlier
session with its context. A Codex Executor repair uses a new dispatch. If the
same check fails twice, dispatch a new session.

Related candidates that touch the same files are stacked, either on one branch or
each PR based on the previous one, never published as parallel PRs. When a sibling
merges first, a clean rebase changes the merged blobs, certify loses Executor
receipt coverage, and recovery costs an Executor re-apply plus a full CI rerun.

When a dispatch changes the inputs of committed generated output (for example a
Supabase migration and `apps/web/lib/supabase/database.types.ts`), the Executor
sandbox cannot run the generator. The host regenerates the output with
`bin/arkira transform <repo> -- <generator argv>` before certify, which records a
transformer receipt. The output path must be listed in
`authoring.transform_paths`. Do not ask the Executor to hand-edit generated output.

When two or three write units are pairwise disjoint, create a schema-version-1
swarm manifest and run:

```text
bin/arkira swarm <repo> dispatch --manifest <file>
bin/arkira swarm <repo> watch
```

Each writer starts from the exact same accepted primary snapshot in a separate
worktree. A unit may change only its declared scope and runs one exact focused
check. One failed unit gets one fresh repair attempt. A repeated failure is
terminal. Successful peer output remains isolated when any unit fails. The
combined patch applies only when the primary fingerprint is unchanged.

Read-only fan-out follows the same two-to-three-unit cap. Report actual runtime
evidence. Do not claim deterministic host-native parallelism.

## Local UI review

For `ui.mode: local-review`, the contract must contain an argv development
command and a review URL on `localhost` or `127.0.0.1`. Run:

```text
bin/arkira preview <repo> start --contract <file>
```

The runtime prints the URL after readiness. When the review URL's port is
taken, the runtime moves the preview to a free port and prints the actual URL.
The development command must bind to the supplied `PORT` on 127.0.0.1; a
command that hard-codes a port in its argv will not move.
Pause for the operator to inspect
the exact local candidate, then run `accept` or `reject`. Either action stops
the complete server process group. A candidate change invalidates acceptance.
Do not add Playwright unless the contract or operator explicitly requires it.

## Verification and publication

Run the bound exact focused suite once after the final behavior change. Do not
run its group. Stage the complete intended candidate and certify it once.
Quick and Elevated local certification use the deterministic tree minimum
and one independent review. When a covering Executor receipt declares a
contract, Quick also uses the bound focused evidence and Elevated also uses
the named triggering surface proof; direct-host (receiptless) authoring uses
`surface_check: not-applicable` instead. Elevated also requires tree-bound
verified-gate authorization. Full local CI is explicit opt-in only.

After the gate authorizes the exact candidate, publish through
`ai-engineering/scripts/complete-candidate.sh`. It creates the pull request. Native squash auto-merge is used only where
the repository authorizes it; the standards source defaults to manual acceptance. Required pull request CI is the one broad
inventory run. GitHub requires the repository's normal remote PR CI. Watch that
pipeline without duplicating it locally. A changed head, failed check, conflict,
base drift, or missing permission leaves the pull request open and reports the
blocker. Never push directly to `main`. Human acceptance remains required before
merge when the repository requires it; publication does not grant acceptance.

For a merge or deployment target, bind the clean certified final commit using
`bin/arkira goal <repo> bind-delivery --repo owner/repo --pr N --head SHA
--target merged|preview|production --provider codex|claude|none --session ID`.
The order is fixed: `goal start`, commit the candidate, `seal` on the goal
branch, then `bind-delivery` from that branch with no further changes. Bind
requires a sealed goal, a clean working tree, and a checked-out `HEAD` whose
tree equals the sealed tree. `SHA` must be the exact 40 hex characters of that
`HEAD`, which is also the pull request head; not an abbreviated form, and not a
local merge commit on `main`. Deployment targets also require `--project
prj_... --team team_...`. Claude requires `--native-transcript
/absolute/path/to/session.jsonl` from the installed native session, and that
transcript must hold a native `Goal set:` record. Codex can optionally supply
`--native-socket /path` for its existing authoritative app-server owner;
discovery alone is not ownership. Hosts with no native goal (for example a
Claude Code build that never records `Goal set:`, or Zed) use `--provider
none`: `--session` is optional and no native owner is checked or recorded.
Once the bound target's evidence is READY it stops in `verification`; the host
verifies the remaining acceptance criteria (for production, that the live
production alias points to the bound deployment and revision). It never marks
itself completed.
`goal watch` uses the existing bounded job supervisor; `goal recover` performs
one reconciliation; `goal schedule` installs local macOS recovery while awake.
All consume current provider evidence and back off on failures. No webhook
acknowledgement is deployment proof. See the delivery runtime README for native
ownership, terminal blockers, and supported continuation limits.

Keep the native owner waiting on the managed watch result when possible. Use
a shared native Codex socket only when it is already the authoritative owner.
Do not spawn another process against an interactive native session. When a
platform cannot resume safely, preserve the evidence and report that limitation.
A provider READY result advances to acceptance verification; the native goal
owner verifies remaining criteria and decides completion. Optional cleanup does
not invalidate verified delivery.

Report acceptance status, final tier, Task contract and harness digests, actual
agent count, retries, exact focused evidence, candidate tree, changed paths,
commit, pull request, remote CI, elapsed time, and operator interruptions.
