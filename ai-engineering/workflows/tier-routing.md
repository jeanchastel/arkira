# Workflow tier routing

Arkira uses one structured policy for preliminary, candidate, documentation, and remote routing.
The evaluator lives in `ai-engineering/runtime/tier-routing.sh`. Its central policy lives in
`ai-engineering/runtime/tier-routing-policy.json`.

## Tier rule

Routing is upward only. Quick is the default. A task contract with verification tier normal routes
as Quick. Any sensitive match or valid ambiguity raises the candidate to Elevated.

P1. Malformed or incomplete routing evidence blocks. It never produces Quick.

Repository configuration may add Elevated paths. It cannot remove, replace, disable, or lower a
central rule. There is no risk-acceptance flag or global vendored-sync bypass.

## Central policy

The evaluator splits paths into slash-delimited components. It tokenizes the original component at
periods, underscores, hyphens, spaces, and camel-case boundaries, then normalizes ASCII letters to
lowercase. Matching uses exact tokens and lexical forms. It does not use sensitive substrings.

The central vocabulary covers authentication, authorization, access control, identity, sessions,
billing, checkout, payments, secrets, migrations, schemas, CI, workflows, and infrastructure.
Examples include `authn`, `authz`, `rbac`, `acl`, `permissions`, and `roles`.

`AuthProvider.tsx`, `authorize.ts`, and `unauthorized.ts` route Elevated. `author.ts`,
`authority.ts`, `authorizer-note.md`, and `nauthorize.ts` remain Quick unless another rule matches.

Sensitive directories match at every monorepo depth. Root `bin/`, `hooks/`, and
`ai-engineering/runtime/` remain root-relative. A nested `packages/tool/bin/` stays Quick unless a
repository manifest raises it.

Directory and token rules skip three exempt classes:

- Tests: a `__tests__`, `tests`, `test`, or `e2e` directory component, or a `.test.` or `.spec.`
  filename.
- Markdown under root `docs/` or `reports/`.
- GitHub housekeeping: `.github/dependabot.yml`, `.github/renovate.json` and `.github/ISSUE_TEMPLATE/`.
  A root `renovate.json` already routes Quick.

The test and doc classes never apply under `.github/`, so `.github/workflows/auth.test.yml` and
`.github/workflows/tests/run.yml` stay Elevated.

Matching lowercases the path first. Root-prefix rules, exact-path rules, and
`.arkira/risk-paths.json` globs still apply to exempt paths, so `hooks/tests/` stays Elevated.

`.arkira/config.json` and `.arkira/risk-paths.json` are exact central Elevated paths. A verified
transformer may exclude its exact generated config path. An unproven config change remains
Elevated.

## Repository risk paths

A repository may own `.arkira/risk-paths.json`. The optional schema 1 file contains only stable IDs
and additive Elevated globs.

```json
{
  "schema_version": 1,
  "elevated_paths": [
    {
      "id": "regulated-member-records",
      "glob": "apps/api/src/member-records/**"
    }
  ]
}
```

The grammar supports literals, `*` within one component, and `**` as a complete component. It
rejects negation, traversal, absolute paths, unknown fields, and other metacharacters.

Candidate routing evaluates the union of rules in the trusted base and candidate tree. Deleting or
changing a base rule cannot lower the candidate that performs the change.

## Two routing stages

Preliminary routing evaluates requested and planned paths before implementation. The temporary
`arkira_route_tier` compatibility function accepts only a complete NUL-delimited path list.

Candidate routing accepts the repository, exact trusted base, exact candidate tree, tier floor,
floor source, and exact verified-path exclusions. It derives a raw `--no-renames` diff itself.
Additions, modifications, deletions, and both sides of a rename-like change are evaluated.

The candidate evaluator returns a routing receipt with the final tier, floor, policy and schema
digests, manifest state, operations, matches, exclusions, and ambiguities. Candidate attestations
embed that receipt. Publication rejects a stale policy or schema digest.

Verified transformer evidence can exclude only its exact proven path. Each exclusion records every
proving transformer receipt ID. Every unproven path in a mixed candidate still receives central and
repository evaluation.

## Delivery behavior

Quick uses deterministic validation and the configured Quick Verifier. Quick Verifier failure
blocks the candidate. Elevated runs
focused trigger evidence locally. It requires a concrete independent Verifier and receives
tree-bound verified-gate authorization. A full local gate requires an explicit operator request.

The publication helper obtains the committed routing result from the candidate gate. The tier does
not decide what CI runs; the CI scope planner does. The publication helper never adds or removes
the `full-ci` label. The `full-ci` label runs every CI group or lane, and the full browser suite.
An agent adds it only for a major UI change, and tells the operator it did. CI reads the label
when a run starts, so the agent re-runs the workflow or pushes after it adds the label. An agent
never adds it for any other reason. If the basic browser tests do not prove a change, the agent
runs the affected browser tests locally.

A product pull request that changes a path that is not documentation runs every lane. When the
contract declares `browser.basic_script`, the browser lane runs that script on one shard, the
`basic` level. It runs the full suite only with the `full-ci` label, a failed label read, or a
planner error. Without a basic script the browser lane runs the full suite. With a basic
script, the push to `main` after the merge runs the full suite. This holds also when the pull
request tested the same tree.
