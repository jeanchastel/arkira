# Code Quality Standard

Status: canonical. Design record:
`docs/specs/2026-12-12-code-quality-standard-design.md` in the standards
repository.

This standard sets the coding rules for every change in an Arkira repo. The
Executor follows it when it writes code. The Verifier checks changed code
against it and cites a rule by section and name. It covers TypeScript and
shell. Identifiers and test file names follow
[naming-standard.md](./naming-standard.md). Process rules, such as reuse
first and the smallest effective change, stay in `skills/coding/SKILL.md`.

## Size limits do not block alone

A size limit never justifies a split that makes code harder to read. The
Verifier does not block a change on a size number alone when the code reads
clearly. Existing code keeps its shape. Do not rewrite old code or old
comments only to meet this standard.

## Error handling

A swallowed error turns a clear failure into a wrong result far from its
cause.

| Rule | Detail |
|---|---|
| Never swallow an error | An empty `catch`, `.catch(() => {})`, or a catch that returns a default hides the failure. Handle it, rethrow it, or return it as a typed result. |
| Handle at the boundary | Validate input where it enters: a request, form, env, file, or third-party response. Inside, trust the types. |
| Fail loud on bad config | A missing required env var or setting throws at startup, with the name of the variable. |
| Keep the cause | A rethrown error carries the original (`new Error(msg, { cause })`). The message says what failed and what to do. |
| No fake fallbacks | Do not return mock data, an empty list, or `true` to hide a failed call. Show an error state. |
| Logs are not handling | `console.log` and `console.error` alone do not handle an error. Remove `console.log` debugging before you finish. |

## Shape

Small units with one job are easier to read, test, and review.

| Rule | Detail |
|---|---|
| Function size | 30 lines at most. Past that, split where a name makes the parts clearer. |
| File size | 300 lines at most. Split by responsibility, not by line count. |
| Nesting | Three levels at most. Use early returns and guard clauses. |
| Complexity | Cognitive complexity 10 at most per function. |
| Parameters | Three at most. For more, take one options object with named fields. |
| One job | A function does the one thing its name states. If the name needs "and", split it. |
| Types | No `any`, `@ts-ignore`, or `@ts-nocheck`. Use `unknown` and narrow it. Handle every case of a union in a `switch`. |
| Constants | No magic numbers or strings. Name the value, or read it from config. |
| Mutation | Use `const` and read-only data by default. Mutate a value only inside the function that owns it. |
| Async | Await or return every promise. No fire-and-forget calls. |
| No dead code | No commented-out code, unused exports, or `TODO` that stands in for unfinished work. |

## Structure

New code follows the layout the repo already has.

| Rule | Detail |
|---|---|
| Match the repo | Put new code where similar code already lives. |
| Dependencies point one way | UI calls domain logic, and domain logic calls data access. Never the reverse. Shared helpers do not import feature code. |
| Reuse before adding | Look for an existing helper first (`skills/coding/SKILL.md`). A second copy of a helper is a defect. |
| Side effects at the edge | Keep pure logic apart from I/O, so the logic tests without mocks. |
| No new layer without a user | Add a wrapper, factory, or abstraction only when two real call sites need it. |
| Next keeps `AGENTS.md` clean | A Next 16 product sets `agentRules: false` in `next.config.*`. A dirty `AGENTS.md` after `next dev` is a defect. |

## Page load

These rules cover TypeScript pages in Next.js and similar server-render apps. Existing code keeps its shape.

| Rule | Detail |
|---|---|
| Parallel reads | Start independent reads together with `Promise.all`. Do not await them one after another. See `skills/react-best-practices` rules [`async-parallel`](../skills/react-best-practices/rules/async-parallel.md) and [`server-parallel-fetching`](../skills/react-best-practices/rules/server-parallel-fetching.md). |
| Start early | A layout begins reads that do not need the auth result before it awaits auth. |
| No chains in layouts | A layout or page does not chain more than two dependent reads. Move the chain into one database function or view. |
| No await in a loop | Per-item work such as signed URLs or lookups runs as one batch call, or as `Promise.all` over the items. Check loops that hide a read inside a helper. |
| Small first page | A list loads only what the first screen needs, 15 items or fewer, and loads more on demand. |
| Loading state | A route with a slow read has `loading.tsx` or a `Suspense` boundary. |
| Scope providers | Mount a heavy provider SDK (auth, analytics) only in the route groups that use it. Do not put it in the root layout. |
| Barrel packages | A workspace package that re-exports many modules declares `sideEffects` in its `package.json`. Use `false` only when no module has side effects. Otherwise list the files that do, such as `["*.css"]`, or the bundler can drop them. |
| Server-only stays server | A client component does not import a server-only library (schema validators, database clients). A new heavy client dependency states its size in the pull request. |

## Comments

A comment records what the code cannot show.

| Rule | Detail |
|---|---|
| Why, not what | Comment a reason the code cannot show: a constraint, a workaround, or a trade-off. Do not restate the code. |
| Keep existing comments | Do not delete or shorten a comment in a file you edit, unless the task changes what it describes. |
| Known limits | A shortcut with a known limit gets one comment: `shortcut: <limit>, <when to upgrade>`. |
| No commented-out code | Version control keeps the history. |

## Tests

A test earns its place only when it can fail for the right reason.

| Rule | Detail |
|---|---|
| Test-first | `ai-engineering/workflows/feature-pass.md` requires it. The test fails for the expected reason before the fix. |
| Behavior, not internals | Assert what a user or caller sees. Do not assert private calls or the order of internal steps. |
| Failure path | Each success path has at least one failure case: bad input, a thrown error, or an empty result. |
| Real unit under test | Mock the boundary (network, clock, third party), never the code under test. |
| A test that can fail | A test that passes with the fix removed is a defect. |
| Overlap is tested | A change that makes reads parallel has a test with deferred promises that shows both reads start before either resolves. A test that only checks the result cannot tell overlap from serial. |
| No skipped tests | No `.skip`, `.only`, `xit`, or `fit` in a committed test. Fix the test or delete it. |
| Names say the case | Write `it("rejects an expired token")`, not `it("works")`. |
| No timing guesses | No `sleep` or fixed timeouts. Wait on a condition. A flaky test is a defect: fix it or delete it. |
| File names | Use `.test.ts`, `.test.tsx`, and `.spec.ts`, per [naming-standard.md](./naming-standard.md). |

## Security

These are the coding rules for every change. `skills/security-audit/SKILL.md`
covers a full security review.

| Rule | Detail |
|---|---|
| Parameterized queries | Never build SQL or shell commands from strings that hold input. |
| Validate at the edge | Parse every request, form, and third-party response against a schema before use. |
| No secrets in source | Write names only, never values. The secret scan enforces this rule. |
| No dynamic code | No `eval`, `new Function`, or `dangerouslySetInnerHTML` with unsanitized input. |
| Least privilege | Check authorization on the server for every action. Never trust a client flag. |

## How it is checked

`ai-engineering/scripts/quality-checks.sh` runs in product CI as the Quality
check step, and in this repository's CI. It never fails a pull request. It
reads only the code files a pull request adds or edits against its base. It
reports a finding only when it sits on a line the pull request adds. A
product's own Biome or ESLint config does not apply, and no product repo
installs anything.

The check runs Biome 2.6.10, a sha256-pinned binary from
`ai-engineering/scripts/install-security-tools.sh`, with the harness config
`ai-engineering/scripts/quality-biome.json`. It skips `node_modules/`,
`dist/`, `build/`, `*.generated.*`, `supabase/migrations/`, and `*.d.ts`.
Findings print as `QUALITY <rule>: <path>:<line> <detail>` lines and go to
the job summary.

| Check rule | Standard rule |
|---|---|
| `noEmptyBlockStatements` | Error handling: never swallow an error |
| `noConsole`, off in test files and under `scripts/` and `bin/` | Error handling: logs are not handling |
| `noExplicitAny`, `noTsIgnore` | Shape: types |
| `noExcessiveLinesPerFunction`, at 30 lines | Shape: function size |
| `noExcessiveCognitiveComplexity`, at 10 | Shape: complexity |
| `useMaxParams`, at 3 | Shape: parameters |
| `noMagicNumbers` | Shape: constants |
| `noParameterAssign`, `useConst` | Shape: mutation |
| `noFocusedTests`, `noSkippedTests` | Tests: no skipped tests |
| `noGlobalEval`, `noDangerouslySetInnerHtml` | Security: no dynamic code |
| `file-length`, a changed file over 300 lines | Shape: file size |

The check reports a function-level finding only when the function's first
line is an added line. An edit inside a long function does not report it.

The Verifier owns every other rule. These include nesting, one job, magic
strings, floating promises, exhaustive switches, structure, comments, tests
beyond skipped ones, and each judgment rule. Biome has no nesting-depth rule.
Floating promises and exhaustive switches stay with the Verifier because
type-aware Biome rules are not yet reliable when many files are linted.

Gating is a later decision. It waits until the report shows which rules are
quiet on real pull requests.
