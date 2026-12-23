# Engineering Vocabulary Standard

Status: canonical. Design record: `docs/specs/2026-12-22-engineering-vocabulary-design.md`
in the standards repository.

Many everyday phrases name several operations with different risk. This standard maps each
phrase to its precise options. A spec or plan names the option it means. Each option carries a
plain gloss and a risk tag.

Risk tags:

- `reversible`: a later change can restore the earlier state, data included.
- `irreversible`: some state or data cannot come back.
- `behavior-preserving`: the same input gives the same output after the change.
- `behavior-changing`: some input gives a different output after the change.

## Disambiguation table

### Refactor

- "clean this up"
  - refactor (change structure, keep behavior): `reversible`, `behavior-preserving`
  - dead-code removal (delete code that nothing calls): `reversible`, `behavior-preserving`
  - reformat (change whitespace and style only): `reversible`, `behavior-preserving`
- "move this"
  - move (same code at a new path; imports and links follow): `reversible`, `behavior-preserving`
  - extract (pull part of a function or module into its own unit): `reversible`, `behavior-preserving`
  - inline (replace a call with the body it calls): `reversible`, `behavior-preserving`
- "rename it"
  - internal rename (every reference in the repository follows): `reversible`, `behavior-preserving`
  - public rename (a name that outside callers use; they break): `reversible`, `behavior-changing`
- "simplify this"
  - remove indirection (drop a wrapper layer that adds nothing): `reversible`, `behavior-preserving`
  - remove an option (delete a setting and keep one path): `reversible`, `behavior-changing`
- "rewrite it"
  - refactor in place (small steps, tests stay green at each step): `reversible`, `behavior-preserving`
  - rewrite (a new implementation replaces the old one; behavior can drift): `reversible`, `behavior-changing`

### Behavior change

- "fix it"
  - bug fix (make the code match its intended behavior): `reversible`, `behavior-changing`
  - workaround (avoid the trigger; the root cause stays): `reversible`, `behavior-changing`
  - suppress (hide the symptom, for example catch and ignore an error): `reversible`, `behavior-changing`
- "change how it works"
  - behavior change (the same input gives a different output): `reversible`, `behavior-changing`
  - feature flag (new behavior behind a switch, off by default): `reversible`, `behavior-preserving`
- "add a feature"
  - additive change (a new path; existing paths do not change): `reversible`, `behavior-preserving`
  - extend (an existing path gains new behavior): `reversible`, `behavior-changing`
- "remove this feature"
  - deprecate (it still works, warns, and has a removal date): `reversible`, `behavior-preserving`
  - remove (it is gone; callers break): `reversible`, `behavior-changing`
  - hide (the UI entry goes; the endpoint stays): `reversible`, `behavior-changing`
- "make it configurable"
  - add an option (the default keeps the current behavior): `reversible`, `behavior-preserving`
  - environment variable (each deployment sets the value): `reversible`, `behavior-preserving`
- "change the default"
  - default change (users without an explicit setting get the new behavior): `reversible`, `behavior-changing`
- "support X too"
  - backward compatible (old inputs still work): `reversible`, `behavior-preserving`
  - breaking change (some old inputs now fail): `reversible`, `behavior-changing`
- "update the dependency"
  - patch bump (bug fixes only, by semantic versioning): `reversible`, `behavior-preserving`
  - minor bump (new features; old calls still work): `reversible`, `behavior-preserving`
  - major bump (it can break old calls; read the release notes): `reversible`, `behavior-changing`

### Data and schema

- "add a field"
  - nullable column (existing rows get null; old writers still work): `reversible`, `behavior-preserving`
  - column with a default (existing rows get the default; a large table can lock): `reversible`, `behavior-preserving`
  - required column (`NOT NULL` without a default; old writers fail): `reversible`, `behavior-changing`
  - computed field (derived at read time, not stored): `reversible`, `behavior-preserving`
- "remove a field"
  - stop reading (code ignores the column; the data stays): `reversible`, `behavior-changing`
  - drop column (the column and its data are gone): `irreversible`, `behavior-changing`
- "rename a field"
  - expand and contract (add the new column, write both, backfill, switch reads, then drop the old one): `reversible`, `behavior-preserving`
  - in-place rename (one migration; code that uses the old name breaks at once): `reversible`, `behavior-changing`
- "change the type"
  - widen (the new type holds every old value, for example `int` to `bigint`): `reversible`, `behavior-preserving`
  - narrow (some old values truncate or fail): `irreversible`, `behavior-changing`
- "fix the data"
  - backfill (fill a missing value in existing rows): `reversible`, `behavior-changing`
  - data migration (transform existing rows in a migration file): `irreversible`, `behavior-changing`
- "delete the data"
  - soft delete (mark the row deleted; the row stays): `reversible`, `behavior-changing`
  - hard delete (the row is gone): `irreversible`, `behavior-changing`
  - archive (move rows to other storage and keep them): `reversible`, `behavior-changing`
- "migrate"
  - schema migration (change tables, columns, indexes, or policies): `reversible`, `behavior-changing`
  - forward-only migration (no down step; a fix is a new migration): `irreversible`, `behavior-changing`
- "add an index"
  - create index (faster reads on that column; slower writes): `reversible`, `behavior-preserving`
  - unique index (also rejects duplicate values): `reversible`, `behavior-changing`
- "reset the database"
  - local reset (rebuild the local database from migrations; local data is gone): `irreversible`, `behavior-preserving`
  - reseed (reload the seed data only): `irreversible`, `behavior-preserving`
- "keep these in sync"
  - foreign key (the database rejects a row whose parent does not exist): `reversible`, `behavior-changing`
  - trigger (the database runs a function on each write): `reversible`, `behavior-changing`
  - denormalize (store a copy for fast reads; the copy can go stale): `reversible`, `behavior-preserving`

### Performance

- "make it faster"
  - reduce latency (less time for one request): `reversible`, `behavior-preserving`
  - raise throughput (more requests per second): `reversible`, `behavior-preserving`
  - cut page load (less time until the page shows content): `reversible`, `behavior-preserving`
- "it is slow"
  - profile (measure where the time goes before a change): `reversible`, `behavior-preserving`
  - N+1 fix (replace one query per row with one query for all rows): `reversible`, `behavior-preserving`
- "cache it"
  - memoize (keep a result in process for the same input): `reversible`, `behavior-preserving`
  - HTTP cache (the browser or CDN keeps the response): `reversible`, `behavior-changing`
  - time-to-live cache (a value can be stale for up to N seconds): `reversible`, `behavior-changing`
  - invalidate (remove a cached value when its source changes): `reversible`, `behavior-preserving`
- "load less"
  - pagination (return a fixed number of rows per request): `reversible`, `behavior-changing`
  - lazy load (fetch a part only when the user needs it): `reversible`, `behavior-preserving`
  - code splitting (ship JavaScript in chunks per route): `reversible`, `behavior-preserving`
- "do it in the background"
  - queue (a job runs later; the caller does not wait for it): `reversible`, `behavior-changing`
  - scheduled job (a job runs on a timer): `reversible`, `behavior-changing`

### Reliability

- "handle errors"
  - validate input (reject bad input at the boundary with a clear message): `reversible`, `behavior-changing`
  - fail fast (stop at the first error and report it): `reversible`, `behavior-changing`
  - fallback (return a safe default value and log the error): `reversible`, `behavior-changing`
  - rethrow with context (add what failed and why, then pass the error up): `reversible`, `behavior-preserving`
- "retry it"
  - retry with backoff (wait longer before each new attempt): `reversible`, `behavior-changing`
  - idempotent (repeating the call with the same input gives the same result and no extra side effects): `reversible`, `behavior-preserving`
  - circuit breaker (stop calls to a dependency after repeated failures): `reversible`, `behavior-changing`
- "make sure it runs once"
  - idempotency key (the server ignores a repeat of the same request): `reversible`, `behavior-changing`
  - lock (only one worker runs the job at a time): `reversible`, `behavior-changing`
- "all or nothing"
  - transaction (every write lands, or none does): `reversible`, `behavior-changing`
- "it is flaky"
  - flaky test (passes and fails on the same code): `reversible`, `behavior-preserving`
  - race condition (the result depends on timing): `reversible`, `behavior-changing`
  - quarantine (skip the test and track it; the cause stays): `reversible`, `behavior-preserving`
- "make it not crash"
  - graceful degradation (the feature still works with less): `reversible`, `behavior-changing`
  - error boundary (the UI catches a render error and shows a fallback): `reversible`, `behavior-changing`

### Security

- "make it safer"
  - authentication (prove who the caller is): `reversible`, `behavior-changing`
  - authorization (decide what the caller may do): `reversible`, `behavior-changing`
  - least privilege (give each role only the access it needs): `reversible`, `behavior-changing`
- "lock it down"
  - row-level security (the database checks each row against the caller): `reversible`, `behavior-changing`
  - rate limit (reject a caller after N requests in a time window): `reversible`, `behavior-changing`
- "only admins"
  - server-side role check (the server rejects other roles): `reversible`, `behavior-changing`
  - hide in UI (other roles do not see it; the endpoint still answers; not a control): `reversible`, `behavior-changing`
- "hide the key"
  - move to an environment variable (the secret leaves source code): `reversible`, `behavior-preserving`
  - rotate (issue a new secret and revoke the old one): `irreversible`, `behavior-preserving`
  - redact (remove the value from logs and error reports): `reversible`, `behavior-preserving`
- "sanitize input"
  - schema validation (reject input that does not match a declared shape): `reversible`, `behavior-changing`
  - parameterized query (the database treats input as data, never as SQL): `reversible`, `behavior-preserving`
  - output encoding (escape a value for its context, such as HTML): `reversible`, `behavior-preserving`
  - allowlist (accept only listed values): `reversible`, `behavior-changing`
- "log them out"
  - revoke session (the server ends one session now): `reversible`, `behavior-changing`
  - shorten token lifetime (sessions end sooner by default): `reversible`, `behavior-changing`
- "make it private"
  - private bucket (files need an authorized request): `reversible`, `behavior-changing`
  - signed URL (a link that expires after N seconds): `reversible`, `behavior-changing`
- "it leaked"
  - rotate and revoke (replace every exposed secret): `irreversible`, `behavior-preserving`
  - purge history (rewrite git history to remove the value; the old copies may stay elsewhere): `irreversible`, `behavior-preserving`

### Release and rollback

- "undo that"
  - git revert (a new commit that undoes an old one; history stays): `reversible`, `behavior-changing`
  - git reset (move the branch pointer back; later commits leave the branch): `reversible`, `behavior-changing`
  - hard reset (also discard uncommitted work): `irreversible`, `behavior-changing`
  - deploy rollback (production serves an earlier build; data changes stay): `reversible`, `behavior-changing`
- "roll back the migration"
  - down migration (run the reverse step; data written since can be lost): `irreversible`, `behavior-changing`
  - roll forward (ship a new migration that fixes the problem): `reversible`, `behavior-changing`
- "ship it"
  - merge (the change lands on `main`): `reversible`, `behavior-changing`
  - release (tag a version and write the changelog): `reversible`, `behavior-preserving`
  - deploy (production runs the new build): `reversible`, `behavior-changing`
  - publish (push a package or plugin to a registry; others can install it): `irreversible`, `behavior-changing`
- "put it live slowly"
  - staged rollout (a small share of users gets the change first): `reversible`, `behavior-changing`
  - feature flag (ship the code off, then turn it on): `reversible`, `behavior-preserving`
- "push it"
  - push (send commits to the remote branch): `reversible`, `behavior-preserving`
  - force push (replace the remote branch history; other clones diverge): `irreversible`, `behavior-preserving`
- "test it before it goes live"
  - preview deploy (one URL per pull request): `reversible`, `behavior-preserving`
  - staging (a shared environment that matches production): `reversible`, `behavior-preserving`

### Repository terms

These terms name parts of this harness. They are not operations, so they carry no risk tag.

- Executor: the role that edits files in a worktree for one task contract.
- Verifier: the role that reviews the staged diff against the contract and returns findings.
- gate: candidate-gate certification; it binds tests, review, and the exact diff before publish.
- pass: one workflow in `ai-engineering/workflows/`, such as the design pass or the review pass.
- fast path: the report-only gate route for a docs-only change; agent instruction files keep the full gate.

## Required spec slots

Every spec and plan dated 2026-12-22 or later has these five `##` headings, in this order.

1. Scope: what changes, by path or surface.
2. Acceptance criteria: observable, testable conditions for done.
3. Invariants: what must not change.
4. Non-goals: what this work does not do.
5. Failure modes: what can break, and the signal that shows it broke.
