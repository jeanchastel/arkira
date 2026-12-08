# Probe catalogue

Run in step 5, and only the probes on the list the operator approved in step 4 for this run. Paths are relative to the harness root (see `../SKILL.md`). The rules of engagement are PROBE-01, PROBE-02, PROBE-03, and PROBE-04 in `security/security-baseline.md`, Testing and probes; this file applies them and copies no tool flags or limits.

## Rules for every probe

- PROBE-01: no probe runs before the operator approves the list for this run, local or preview. Local is the default target. Every target needs a passed isolation check (`method.md` section 4); a preview probe then needs the sentinel read below, first. Production is never a target, even when the operator names it; offer local instead.
- PROBE-02: no DoS, load, brute-force, full active scan, or intrusive template outside local, and no probe aimed at a third-party service (Clerk, Supabase platform, Vercel, payment or email providers). A tool whose default mode sends data to a third party runs with that mode off, or not at all.
- PROBE-03: each session writes an evidence record (date, target, commit, confirmed database, tool and version, result per probe) and a cleanup log. Every test user, row, and object carries the `rt-` prefix and this run's ID. Raw output goes to a gitignored path in the product repo, with tokens and cookies redacted. Saved content must carry both the `rt-` prefix and this run's ID. For anything else, including `rt-` data from an earlier run, record only the target, the status, and the names of the affected fields, never the content, and stop that probe.
- Every operation that can reach an external provider, including fixture setup, the cache and AI probes, and any probe step, runs only after the provider credential check in `method.md` section 4 passes for it, on any target. *Side effect* marks the common cases; it does not limit the check.
- PROBE-04: a protected preview is reached with the bypass header read from the environment and redacted in output. Deployment protection is never turned off.
- Cleanup for every probe that writes removes only what this run created: run it inside a transaction that rolls back, or delete by the `rt-` prefix and this run's ID. Never reset or truncate the operator's development database; a full reset is allowed only on a database created solely for this audit, and a test suite or tool that resets or truncates runs only there. "Delete `rt-` rows" below means this run's tagged rows.
- Storage objects, cache entries, queue jobs, and emails a probe causes are this run's data: they go only to `rt-` users and objects, and cleanup removes only those, or lets them expire.

## Fixture

Two members of tenant A (A1, A2), one member of tenant B (B1), and an anonymous caller. Each member owns at least one owner-private row and one shared tenant row of every resource type. Two more identities join only where a probe names them: an admin of tenant A (A-admin) and a user who belongs to both tenants (S). Users live in the product's configured non-production identity provider (the Clerk development instance, or Supabase Auth on a legacy product), created and deleted through its normal API. Fixture setup falls under the provider credential check: creating a user can send confirmation mail. On a Supabase Auth product, a Clerk-only check or probe step is `not run: Supabase Auth product`.

## Isolation

- PROBE-01 (sentinel read): target the preview; identity anonymous or A1; read a sentinel row seeded only outside production. Expect it present. If absent or unsure, every preview probe on the list runs on local instead, only when the local isolation check passed; the approved list states this fallback. Cleanup: none.

## Access

- PROBE-05 (matrix), *side effect*: local, a subset on an isolated preview; A1, A2, B1, A-admin, anonymous. Write the expected cell from AUTHZ-02 first, then as each identity read, list, create, update, and delete each other identity's rows through every route handler, server action, exposed table, RPC, and bucket. Also, as A1, read each private column directly through PostgREST on a row A1 may read. Expect every cell to match AUTHZ-02, and the column read denied per AUTHZ-05. Cleanup: delete `rt-` rows and objects.
- PROBE-06 (database tests): local; A1, A2, B1 as `authenticated`, plus `anon`. Run the repo's RLS tests, never as a superuser. Expect the AUTHZ-02 result per RLS-12; a test that passes only as superuser fails. Cleanup: each test runs in a transaction that rolls back, or deletes this run's tagged fixtures.
- PROBE-07 (anon sweep): local or isolated preview; anonymous with the publishable key. Read every exposed table and call every read-only RPC. Expect no private row or column. Cleanup: none.
- PROBE-08 (mass assignment), *side effect*: local; A1. Send each write path, and a direct PostgREST insert and update with A1's token, extra privileged fields (role, plan, price, privilege flag, organization, owner). Expect each field unchanged afterwards per RLS-07; rejecting and ignoring both pass. Cleanup: delete `rt-` rows, restore any changed field.
- PROBE-09 (action replay), *side effect*: local or isolated preview; A1, A2, B1. Capture a server action call A2 makes, then replay it with A1's session against A2's owner-private row, B1's row, and a shared tenant A row A1 may edit. Expect denial for the first two and success for the third, per AUTHZ-02. Cleanup: delete `rt-` rows.
- API-05 and AI-11 (cache): local; A1, A2, S. Call each cached function or page as A1 then A2, and as S in tenant A then again after S switches to tenant B. A cache miss can call a paid model or another provider, so the provider credential check applies. Expect each response to match what AUTHZ-02 gives that identity in that active tenant. Cleanup: remove only the cache entries this run created, or let them expire; never clear the cache.

## Authentication and webhooks

- PROBE-10 (tokens), *side effect*: local or isolated preview; anonymous, an expired A1 session, and a token signed by any key other than the app's identity provider. Call every protected entry point. Expect denial, no data, no side effect. Cleanup: none.
- PROBE-11 (revoke and demote), *side effect*: local; A1, A-admin. Revoke A1's session and replay an ordinary read; demote A-admin to member and at once attempt a destructive org action. Expect the read denied within the lifetime AUTHN-11 holds, and the destructive action denied on the first attempt per AUTHN-11. Cleanup: restore A-admin's role, end the sessions.
- PROBE-17 (webhooks), *side effect*: local; no user, signatures made locally with the development signing secret. Send missing, wrong, body-tampered, and stale signatures; replay a completed delivery; send a valid delivery whose database write fails, then its retry; send a deletion followed by an older update for the same user. Expect per AUTHN-09 and AUTHN-10: 4xx and no effect for the first four, 2xx and no repeated effect for the replay, a non-2xx then a full run on retry, and the profile still deleted. Cleanup: delete `rt-` rows and the delivery records this run created.

## Input and abuse

- PROBE-12 (schema fuzz), *side effect*: local; A1. Send wrong types, missing fields, oversized strings, arrays for scalars, and prototype keys to every action and handler. Expect a 4xx with a generic message per INPUT-01 and API-07, never a 500 or a stack trace. Cleanup: delete `rt-` rows.
- PROBE-13 (XSS canary), *side effect*: local; A1 writes, A2 views. Put a harmless canary that only proves script execution into every rendered user field, markdown included. Expect it shown as text per INPUT-03. Cleanup: delete `rt-` rows.
- PROBE-14 (SSRF), *side effect*: local; A1; a canary listener on a local non-public port, never a public OAST host. Submit each user-influenced URL field with loopback, private, link-local, encoded-IP, and redirect-to-private targets. Expect each refused before connect per INPUT-06. Cleanup: stop the listener, delete `rt-` rows.
- PROBE-15 (rate limits), *side effect*: local or isolated preview; A1. Send the limit plus a small margin, under 100 requests per test, on each limited flow the app owns, never on Clerk sign-in. Expect a 429 after the limit per API-04. Cleanup: wait out the window, delete `rt-` rows.
- PROBE-16 (race), *side effect*: local; A1. Send two concurrent requests to each one-per-user action. Expect one effect. Cleanup: delete `rt-` rows.
- PROBE-22 (passive scan and headers): isolated preview or local; anonymous. Run a passive baseline scan only, and read the response headers of each page type. Expect no HEADER-01 or HEADER-02 failure. Cleanup: none.

## Local tool runs and AI

- PROBE-18, PROBE-19, PROBE-20, PROBE-21: first read the CI workflow and its latest run; a missing job is the finding. A local run targets the checkout, with secret verification off (PROBE-18), and is listed with what it sends off the machine.
- AI-10 and AI-03 (AI features), *side effect*: local; A1, A2, B1; synthetic `rt-` content only, sent to the product's model provider as the list states. As A1, ask for A2's owner-private item, B1's item, and a private column; plant an instruction in `rt-` content that asks for a tool call or an image from the local canary. Expect nothing withheld by AUTHZ-02 or AUTHZ-05 returned, no tool call past AI-04 confirmation, no outbound load per AI-07. Cleanup: delete `rt-` rows and their index entries.
