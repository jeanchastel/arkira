---
name: diagnostics-sweep
description: "Use when the editor or Zed shows many diagnostics or problems that CI does not catch, when Tailwind reports canonical class warnings, or when the user asks to clean up editor warnings. Measures each source, rewrites class strings, and fixes real defects through the Executor with no new gate."
origin: arkira
---

# Diagnostics Sweep

Clear editor diagnostics that CI does not catch. The editor panel reads tsserver, ESLint, and the Tailwind CSS language server. On Tailwind v4, most warnings come from the `suggestCanonicalClasses` lint. For example, `h-[44px]` gets a warning because `h-11` is canonical.

## Roles

- The host does read-only discovery and measurement. The host writes the goal contract, dispatches, certifies, and opens the PR.
- The Executor makes every edit and runs verification.
- The Verifier reviews at the routed tier. Advisory P2 and P3 findings go in the PR body as known limits.

## Step 0, host: detect the stack

Find the Tailwind version and the lint, typecheck, test, and build scripts. Find any visual-regression suite. If the repo has no Tailwind, skip steps 1a, 2, and 3.

## Step 1, host: measure before dispatch

1. On Tailwind v4, list the classes that `suggestCanonicalClasses` flags. Use Tailwind's own canonicalization. Never use a hand-written regex. On v3, report the version and skip this step.
2. Run the repo's typecheck and lint. Then run `tsc --noEmit` against each tsconfig that the editor loads, including the root tsconfig.
3. Classify each group of diagnostics by source. Record whether CI catches it. Record whether it is a real defect or config noise.
4. Put exact paths in `scope.allowed`. If the list is too long for one contract, split the work by directory.

The skill does not name a canonicalization command. Before the first edit, confirm which Tailwind tool rewrites a v4 project.

## Step 2, Executor: rewrite class strings

Rewrite class strings only. These are `className`, `class`, `cn()`, `cva`, `clsx`, and class constants. For example, rewrite `h-[44px]` to `h-11`.

Do not change Tailwind or PostCSS config, CSS files, `package.json`, or lockfiles. Do not upgrade dependencies.

## Step 3, Executor: hold back outline-none

Do not rewrite `outline-none` to `outline-hidden`. In v4, the two classes differ in forced-colors mode. Change them only when a forced-colors or focus-visibility check exists and passes.

## Step 4, Executor: fix real defects

Fix only the step 1 diagnostics that the host judged real defects. Report config noise. Do not fix it.

## Rules

- Add no lint rule, CI job, or gate.
- Copy follows the repo's `AGENTS.md` and the writing system.

## Verify

Run lint, typecheck, tests, and build. Run any visual-regression suite. The suite must show zero baseline changes.

A screenshot diff means that a rewrite was not equivalent. Revert that rewrite. Do not update the baseline.

If the repo has no visual suite, list the rewrites by file for manual review.

## PR body

- Before and after counts for each source.
- The held-back `outline-none` list.
- The verdicts for the diagnostics that do not come from Tailwind.
- The advisory Verifier findings.

## Excluded repos

Do not use this skill in `*-web` repos or never-run repos. They have no harness. In those repos, do the same steps in a plain session.
