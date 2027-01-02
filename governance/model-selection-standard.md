# Model Selection Standard

Status: canonical. Runtime defaults live in
`ai-engineering/runtime/model-catalog.json`; adapters contain only native invocation mappings.

Choose the model likely to finish the complete task correctly with the least total time and tokens.
Include planning, context transfer, review, tests, retries, and rework. Monetary cost is secondary
unless the operator sets a budget. Quality, security, and verified completion are acceptance gates.

Use one capable agent by default. A frontier model is appropriate at the outset for coupled,
uncertain, security-sensitive, or cross-cutting work when it can avoid several weaker attempts.
Use a faster model for bounded investigation or mechanical work when its output can be checked.
Do not infer efficiency from model size, price, novelty, or an isolated first-response timing.

## Defaults and escalation

The canonical catalog assigns planning and code writing to Claude `claude-opus-5-5` and independent
review to Codex `gpt-6.3-astra`. When the Verifier provider authored the candidate, the catalog
`review_alternate` reviews instead, so author and reviewer always differ. The harness owns roles and
models; any role may be moved per machine with `/arkira-role set --user`. A newer model in the same
family can replace a catalog model per machine after a test; see Model adoption. Native adapter
defaults use medium effort for planning and implementation, low for bounded reading/test execution,
and high for independent structured review.
The review gate sets the Verifier effort by tier: high for quick, xhigh for elevated. Elevated also
covers high-assurance, which the gate does not support yet. The same effort applies to the review
alternate. The xhigh choice for elevated was measured in `reports/2027-01-01-exec-verify-tuning.md`, and the quick effort is still undecided. `quick_model` defaults to the
configured Verifier, not an automatic weaker-model substitution.
The Executor runs `claude-opus-5-5` at medium effort for every tier: quick, normal, elevated, and
high-assurance. An explicit operator choice overrides this default. There is no automatic difficulty
routing, and Fable is not a default or escalation model. Evidence is in
`reports/2026-11-19-model-availability.md` and `reports/2027-01-01-exec-verify-tuning.md`.

For a complex plan, coupled implementation, unresolved failure, or adversarial review, use the
catalog's frontier escalation if the invoking runtime exposes it. No code reads the catalog
`escalation` entry, so model adoption does not change it. Astra/xhigh and Opus/high are
explicit choices, not mandatory for every task. Honor an explicit operator model/effort request.
If those runtime settings are exposed, verify them; report inability to verify otherwise. A prompt
cannot change host runtime settings.

A dispatch requires a question/objective, owned paths, necessary context, expected output,
acceptance evidence, model, effort, and stopping condition. Retain the raw evidence behind a short
integration summary. The coordinating agent remains responsible for the combined result.

## Availability and fallback

Run `node <harness>/ai-engineering/runtime/models.mjs [model effort]` during Codex model selection
or tool maintenance. It reads native `model/list`, including hidden entries, and rejects an absent
model or unsupported effort without substituting another model. Discovery is not execution proof.
Use Claude's native `/model` picker and provider result `modelUsage`; aliases may resolve differently
by account/provider. Do not add an announced model to usable defaults without runtime access evidence.

The current environment's availability evidence and platform differences are recorded in a dated
report in the canonical standards repository. That report is evidence, not a second routing
catalog. Do not copy a full provider catalog into adapters or per-repo instructions.

If a requested model is unavailable, name the failure and select an explicit accessible alternative
only within the operator's instructions. Never silently substitute. Escalate after a concrete failed
or incomplete result; do not mechanically exhaust weaker tiers first. Reuse valid peer results.
Unavailable credentials, exhausted credits, and unsupported runtimes require a visible blocker.

## Model adoption

The catalog names exact models and changes only in a release. On each machine, a newer model in a
family the catalog already uses replaces a catalog model after a three-day wait and a passing test.
A new family or provider stays a manual catalog change.

The daily launchd agent in `DEPENDENCIES.md` runs `cli-freshness-check.sh --apply`. After the CLI
upgrades, it runs `ai-engineering/runtime/model-adoption.sh run`:

1. Detection. For the Executor, Claude answers one short prompt with `--model opus`; the
   `claude-opus-*` key of `modelUsage` names the model. For the Verifier, the highest
   `gpt-X.Y-astra` in Codex `model/list`, read through `models.mjs`. Only a higher version than the
   current model counts.
2. Wait. A candidate waits three days from the day the job first sees it.
3. Test. `ai-engineering/evals/model-adoption/run-eval.sh` runs the current model and the
   candidate on the same set. The Executor set is three past fixes; the fix commit's tests must
   pass afterward. The Verifier set is five diffs with known defects and two clean diffs. Each case
   runs in a new repository with one commit and no remote. All cases come from this repository's
   history. `run-eval.sh prove` shows that each Executor case fails at its parent commit and passes
   at its fix commit.
4. Rule. The Executor must pass at least as many tasks. If its time or tokens rise more than 25%,
   the job asks first. The Verifier must catch at least as many defects, with at most one more
   false alarm. A false alarm is a P0 or P1 finding on a clean diff. If the Claude cost per token
   rises more than 10%, the job asks first; the margin absorbs changes in the cache mix. Codex
   reports no cost, so a Codex price rise is not detected. When the candidate is worse by exactly
   one case or one false alarm, both models run once more and the rule uses the sums.
5. Result. The job records `adopted`, `rejected` or `ask` and sends a macOS notification. A run
   that cannot finish (login, credits, network) changes nothing and retries the next day. The third
   such run asks.

The job tests only the Executor and the Verifier. The planner and the review alternate use the same
catalog IDs, so they follow the same map entry.

`~/.arkira/models.json` holds the state. Only `model-adoption.sh` writes it:

```json
{"schema_version":1,
 "adopted":{"claude-opus-5-5":"claude-opus-5-6"},
 "previous":{"claude-opus-5-6":"claude-opus-5-5"},
 "candidates":{"claude-opus-5-6":{"replaces":"claude-opus-5-5","role":"executor",
   "first_seen":"2026-12-30","status":"adopted","failures":0,"results":{}}}}
```

Keys of `adopted` are catalog IDs. When a release changes a catalog ID, an old key no longer
matches and the job ignores it. Role resolution and the review alternate apply the map;
`~/.arkira/roles.json` still wins. A repository cannot set either file. A missing file resolves to
the catalog. A symlinked or malformed file, or a model ID outside letters, digits, dot, underscore
and hyphen, also resolves to the catalog, with a warning. A go review stays valid for the same tree
when an adoption changes the Verifier model; `previous` names the one model it replaced.

Commands:

- `/arkira-role status` lists the adopted, waiting, rejected and `ask` entries with their test
  results.
- `/arkira-role approve <model>` adopts a candidate that asks first. `/arkira-role reject <model>`
  rejects it.
- To roll back, delete the `adopted` entry and set the candidate's status to `rejected`.
- To test a rejected model again, delete its candidate entry.

The job runs test tasks in a disposable directory with no remote and no product secrets. A test
model can still read code in other checkouts on the Mac. A reversed diff can look like a revert,
which makes a defect easier to find.

## Records

Role results, private job records, and receipts retain requested provider/model/effort and timings.
Provider output is authoritative for observed model and token usage. An invocation flag proves what
was requested, not what a provider actually executed. Missing observed effort or usage remains
unreported. Preserve cache-read and cache-creation tokens in whole-task totals and distinguish them
from newly processed tokens. Native resumed goal counters can reset or freeze; they are not a
substitute for complete run records. Do not build a benchmarking or telemetry service for selection.
