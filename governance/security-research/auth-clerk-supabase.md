# Security research: authentication and RLS with Clerk and Supabase

Evidence for the rules in [auth-standard.md](../../security/auth-standard.md) and [security-baseline.md](../../security/security-baseline.md). This file is reference only.

Check IDs are drafts until a standard cites them. A claim marked [unverified] never becomes a rule. Each family has one number sequence across this folder (see [frameworks.md](./frameworks.md)). Patch floors, CVE IDs, versions, vendor limits, and time windows live only in these files; recheck them at the source before you rely on them. Access decisions follow web-and-api.md AUTHZ-02; the checks here cover how Clerk and Supabase supply its inputs.

Researched 2026-12-07. Scope: Next.js App Router apps on Vercel, Clerk for identity and organizations, Supabase Postgres with RLS through Supabase third-party auth (Clerk). Legacy products on Supabase Auth with `@supabase/ssr` are covered by AUTHN-13.

## Summary

- Clerk session tokens are 60-second JWTs, refreshed about every 50 seconds. Server verification is stateless, so a revoked session or removed role can stay valid for up to about 60 seconds.
- Session token v2 (default since v1 deprecation on 2025-04-14) nests organization data in an `o` claim. RLS that reads only the v1 claims fails closed on v2, and RLS that reads only `o` breaks on v1.
- The Clerk JWT template integration with Supabase is deprecated since 2025-04-01. The current path is Supabase third-party auth with the Clerk session token.
- `auth.uid()` casts to uuid and does not fit Clerk IDs.
- The secret key and legacy `service_role` key bypass every RLS policy. Any request path that uses them must do its own authorization; this is the most likely place for an IDOR in this stack.
- Clerk published 7 advisories in 2024 to 2026 that matter here, including a webhook signature bypass, a `createRouteMatcher` bypass, a combined `has()` bypass, and OIDC ID tokens accepted as session tokens.
- Clerk now says middleware is not the place to protect routes and deprecates `createRouteMatcher`.

## Grading key

Standard = OWASP, NIST, CWE, or formal standard. Research = peer-reviewed or rigorous study. Industry framework = multi-company framework. Practitioner = vendor docs, advisories, blogs. [unverified] = not checked against the primary source in this pass.

## Sources

| Source | URL | Date | Grade |
|---|---|---|---|
| Clerk, How Clerk works (token lifetime, cookies, handshake) | <https://clerk.com/docs/guides/how-clerk-works/overview> | Living, read 2026-12-07 | Practitioner |
| Clerk, Session tokens (v1 and v2 claims) | <https://clerk.com/docs/guides/sessions/session-tokens> | Living, read 2026-12-07 | Practitioner |
| Clerk, Supabase integration guide | <https://clerk.com/docs/guides/development/integrations/databases/supabase> | Living, read 2026-12-07 | Practitioner |
| Supabase, Third-party auth: Clerk | <https://supabase.com/docs/guides/auth/third-party/clerk> | Living, read 2026-12-07 | Practitioner |
| Supabase example migration with Clerk RLS (`20250501155648_setup_database.sql`) | <https://github.com/supabase/supabase/blob/master/examples/clerk/supabase/migrations/20250501155648_setup_database.sql> | 2025-05-01 | Practitioner |
| Clerk, `clerkMiddleware()` reference | <https://clerk.com/docs/reference/nextjs/clerk-middleware> | Living, read 2026-12-07 | Practitioner |
| Clerk, Authorization checks (Next.js) | <https://clerk.com/docs/nextjs/guides/secure/authorization-checks> | Living, read 2026-12-07 | Practitioner |
| Clerk, Reverification | <https://clerk.com/docs/guides/secure/reverification> | Living, read 2026-12-07 | Practitioner |
| Clerk, Sync data with webhooks | <https://clerk.com/docs/guides/development/webhooks/syncing> | Living, read 2026-12-07 | Practitioner |
| Svix, Verifying payloads manually | <https://docs.svix.com/receiving/verifying-payloads/how-manual> | Living | Practitioner |
| Svix JS library source (`WEBHOOK_TOLERANCE_IN_SECONDS = 5 * 60`) | <https://github.com/svix/svix-webhooks/blob/main/javascript/src/webhook.ts> | Read 2026-12-07 | Practitioner |
| Supabase, API keys (publishable, secret, legacy) | <https://supabase.com/docs/guides/api/api-keys> | Living, read 2026-12-07 | Practitioner |
| Supabase, Row Level Security | <https://supabase.com/docs/guides/database/postgres/row-level-security> | Living | Practitioner |
| Supabase Storage access control | <https://supabase.com/docs/guides/storage/security/access-control> | Living | Practitioner |
| PostgreSQL, CREATE POLICY (an `update` policy with no `with check` checks new rows against `using`) | <https://www.postgresql.org/docs/current/sql-createpolicy.html> | Living | Practitioner |
| PostgreSQL, GRANT (column privileges add to, and never narrow, a table-level grant) | <https://www.postgresql.org/docs/current/sql-grant.html> | Living | Practitioner |
| Supabase, Database advisors (security lints) | <https://supabase.com/docs/guides/database/database-advisors> | Living [unverified lint numbers] | Practitioner |
| Supabase, Server-side auth for Next.js (`@supabase/ssr`) | <https://supabase.com/docs/guides/auth/server-side/nextjs> | Living, read 2026-12-07 | Practitioner |
| GHSA-q6w5-jg5q-47vg, CVE-2024-22206, `@clerk/nextjs` `auth()` IDOR | <https://github.com/clerk/javascript/security/advisories/GHSA-q6w5-jg5q-47vg> | 2024-01-12 | Practitioner (advisory) |
| GHSA-9mp4-77wg-rwx9, CVE-2025-53548, `verifyWebhook()` accepts bad signatures | <https://github.com/clerk/javascript/security/advisories/GHSA-9mp4-77wg-rwx9> | 2025-07-09 | Practitioner (advisory) |
| GHSA-gjxx-92w9-8v8f, CVE-2026-34076, SSRF in `frontendApiProxy` leaks secret key | <https://github.com/clerk/javascript/security/advisories/GHSA-gjxx-92w9-8v8f> | 2026-03-26 | Practitioner (advisory) |
| GHSA-vqx2-fgx2-5wq9, CVE-2026-41248, `createRouteMatcher` bypass | <https://github.com/clerk/javascript/security/advisories/GHSA-vqx2-fgx2-5wq9> | 2026-04-15 | Practitioner (advisory) |
| GHSA-w24r-5266-9c3c, CVE-2026-42349, combined `has()` checks bypass | <https://github.com/clerk/javascript/security/advisories/GHSA-w24r-5266-9c3c> | 2026-04-22 | Practitioner (advisory) |
| GHSA-wpqf-h9rq-rg73, OIDC ID tokens accepted as session tokens | <https://github.com/clerk/javascript/security/advisories/GHSA-wpqf-h9rq-rg73> | 2026-11-12 | Practitioner (advisory) |
| OWASP ASVS 5.0 (V6 Authentication, V7 Session, V8 Authorization) | <https://owasp.org/www-project-application-security-verification-standard/> | 2025-05 [unverified chapter numbers] | Standard |
| OWASP Authorization Cheat Sheet | <https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html> | Living | Standard |
| OWASP HTML5 Security Cheat Sheet (Local Storage: no session identifiers in local storage) | <https://cheatsheetseries.owasp.org/cheatsheets/HTML5_Security_Cheat_Sheet.html> | Living | Standard |
| CWE-285 Improper Authorization, CWE-639 Authorization Bypass Through User-Controlled Key, CWE-345 Insufficient Verification of Data Authenticity, CWE-613 Insufficient Session Expiration | <https://cwe.mitre.org/> | CWE 4.x | Standard |

## Findings

Session tokens.

- The session token lives 60 seconds and is refreshed every 50 seconds. `__session` is not HttpOnly; `__client` on the Frontend API domain is HttpOnly and SameSite Lax. Practitioner.
- Backend verification checks the signature with no database lookup, so a revoked session or changed role stays valid in issued tokens for up to about 60 seconds. Clerk does not state this outright. Practitioner (inference).
- v2 claims: `sub`, `sid`, `azp`, `fva` (minutes since first and second factor, `-1` if never), `v`, and `o` only while an organization is active, with `o.id`, `o.slg`, `o.rol` (bare role such as `admin`), `o.per`, `o.fpm`. v1 had flat `org_id`, `org_role` (`org:admin`), `org_permissions`. Practitioner.
- `azp` carries the request origin; the 2026-11 OIDC advisory names `authorizedParties` as a workaround, so it is a real defense. Practitioner (advisory).
- `auth()` reads the verified token with no network call; `currentUser()` calls the Backend API. Practitioner.
- `unsafeMetadata` is writable by the user from the frontend; a role there, or copied from there into a claim, is user-controlled. Practitioner.

Middleware and organizations.

- Clerk's `clerkMiddleware()` reference says middleware "is not the best place to protect routes"; `createRouteMatcher()` is deprecated. CVE-2026-41248 (2026-04-15, critical) skipped `createRouteMatcher` gating; fixed per major in `@clerk/nextjs` 5.x at 5.7.6, 6.x at 6.39.2, 7.x at 7.2.1. Practitioner (advisory).
- `organizationSyncOptions` sets the active org from the URL on document navigations only, so a handler cannot assume the URL slug equals `orgId`. Practitioner.
- Server-side `has()` for permissions works only with custom permissions. Role and permission checks need an active organization and return false without one. `<Show>` only hides content. Practitioner.
- CVE-2026-42349 (2026-04-22, high): one `has()` call combining `reverification` with role, permission, feature, or plan could return true wrongly; fixed per major in `@clerk/nextjs` 6.x at 6.39.3 and 7.x at 7.2.4, and `@clerk/backend` 2.x at 2.33.3 and 3.x at 3.2.14. Practitioner (advisory).
- A role change reaches the token at the next refresh. A server cache keyed by user, or a webhook-synced role table, can hold the old role much longer. Reverification checks factor age, not current role. Practitioner.

Clerk to Supabase.

- The Supabase integration in Clerk adds `role: authenticated` to session tokens; Supabase registers Clerk as a third-party provider; supabase-js passes the Clerk token through `accessToken`. The deprecated JWT template shared the Supabase JWT secret with Clerk. Practitioner.
- Supabase's example policies read both v1 and v2 org claims with a fallback; once all instances run v2 the v1 branch should go, so a v1 template token cannot satisfy it. Mixing `admin` and `org:admin` is a silent fail-closed bug, or fail-open if written as `<>`. Practitioner.
- Membership in the token covers the active organization only. Switching orgs needs `setActive()` and a new token. Practitioner.

RLS mechanics.

- A policy with no role list applies to `public`, including `anon`. `for all` hides intent. Practitioner.
- An `update` policy without `with check` applies `using` to the new row too (PostgreSQL CREATE POLICY). Practitioner.
- RLS restricts rows, not columns. A column `revoke` does not override a table-level grant (PostgreSQL GRANT), so privileged columns stay writable while `authenticated` holds table-level `insert` or `update`. Practitioner.
- Views run as owner and bypass RLS unless `security_invoker = true`; `security definer` functions bypass RLS. Practitioner.
- `storage.objects` uses the same RLS. A bucket policy that checks only the owner, or only the organization, fails AUTHZ-02 for an owner-private object in an organization. Practitioner.

Keys.

- `sb_publishable_` runs as `anon` or `authenticated`; `sb_secret_` runs as `service_role` and "bypasses every Row Level Security policy". Legacy JWT keys are deprecated, with removal planned for early 2027; new keys do not disable them. Secret keys return 401 with a browser `User-Agent`, which stops no other tool. Practitioner.

Webhooks.

- Clerk sends webhooks through Svix. The Svix library tolerance is 5 minutes in both directions. A signature check does not dedupe, so a captured request replays inside the window. Practitioner.
- Clerk retries on non-2xx; events can arrive out of order, more than once, or not at all. CVE-2025-53548 (2025-07-09): `verifyWebhook()` accepted bad signatures in `@clerk/backend` 2.x before 2.4.0 and `@clerk/nextjs` 6.x before 6.23.3; fixes for other majors are [unverified], so read the advisory. Practitioner (advisory).
- Deleting the local row on `user.deleted` also deletes its ordering timestamp, so a delayed update with a new `svix-id` can recreate the profile. Practitioner (inference).

Reverification and recent advisories.

- Reverification presets are `strict_mfa`, `strict`, `moderate`, `lax`. A second-factor level downgrades to first factor for users with no second factor. Practitioner.
- GHSA-wpqf-h9rq-rg73 (2026-11-12): old `@clerk/backend` accepted OIDC ID tokens as session tokens when the instance has OAuth apps; fixed per major in 3.x at 3.28.0 and 2.x at 2.33.9. Practitioner (advisory).
- Clerk Protect signup limits need the Clerk Business plan (host check of Clerk pricing). Practitioner.

Legacy Supabase Auth.

- `getSession()` reads the cookie without revalidating it; Supabase says never to trust it in server code. `getClaims()` is the recommended check; `getUser()` returns the fresh record. `user_metadata` is user-writable. A cached `Set-Cookie` signs another user in. `auth.uid()` fits here because IDs are uuids. Practitioner.

## Checks

- AUTHN-01: Every route handler, server action, and page that reads private data calls `auth()` (or `getClaims()` on legacy) and rejects a null `userId`; middleware does not count.
- AUTHN-02: User and org identity come only from the verified token, never from a body, param, or action argument.
- AUTHN-03: No code uses `createRouteMatcher` for authorization; existing uses are at or above the CVE-2026-41248 floor for their own `@clerk/nextjs` major (5.x at 5.7.6, 6.x at 6.39.2, 7.x at 7.2.1) and also check in the handler. Floors for other majors are [unverified] here; the audit reads the advisory.
- AUTHN-04: Each Clerk package is at or above the floor for its own major version, from GHSA-w24r-5266-9c3c and GHSA-wpqf-h9rq-rg73. `@clerk/nextjs`: 6.x at 6.39.3 or later, 7.x at 7.2.4 or later. `@clerk/backend`: 2.x at 2.33.9 or later, 3.x at 3.28.0 or later. A version passes only against the floor for its own major. Floors for any other major are [unverified] here; the audit checks both advisories directly.
- AUTHN-05: `clerkMiddleware()` sets `authorizedParties` to an exact origin allowlist per environment.
- AUTHN-06: Checks use `has({ permission })` with custom permissions; no server-side system-permission check; no single `has()` call combines `reverification` with another dimension.
- AUTHN-07: No authorization decision reads `unsafeMetadata`, `user_metadata`, or any user-writable claim.
- AUTHN-08: Sensitive actions (credentials, MFA, account or org deletion, role change, ownership transfer, API keys, bulk export, billing) require reverification at `strict` or `strict_mfa`.
- AUTHN-09: Webhooks verify the signature on the raw body within the 5-minute tolerance, answer bad or stale requests with 4xx and no effect, return 2xx only after processing, commit effects with the `svix-id` record in one transaction, and answer a completed duplicate with 2xx and no repeated effect.
- AUTHN-10: Webhook handlers upsert by Clerk ID, ignore older events, and keep a deletion tombstone so a delayed update cannot recreate a deleted profile.
- AUTHN-11: Destructive org operations read current membership and permission from the Backend API or database, because a token can carry a stale role for up to one token lifetime (60 seconds); reverification never replaces this read.
- AUTHN-12: The project uses Supabase third-party auth with Clerk; no Clerk `supabase` JWT template and no shared Supabase JWT secret.
- AUTHN-13: (Legacy Supabase Auth) Clients come from `@supabase/ssr` with `getAll` and `setAll`; server code never authorizes on `getSession()`; proxy uses `getClaims()` and returns the `setAll` response; `Set-Cookie` responses are no-store.
- AUTHN-14: Signup, invite, and other write paths the app owns carry app-side rate limits, with no reliance on Clerk Protect limits.
- AUTHN-15: Clerk manages sessions; no custom session system and no auth token in browser storage.
- AUTHN-16: One application runs one auth system; Clerk is the default and any other provider needs a documented exception. (Program decision, 2026-12-07 plan, Candidate 4.)
- RLS-01: RLS is on for every table in every exposed schema, and the security advisor shows zero RLS errors before release.
- RLS-02: Every policy names its role and command; no `for all` policy on user data.
- RLS-03: Ownership compares `(select auth.jwt()->>'sub')` to a `text` owner column; no `auth.uid()` with Clerk.
- RLS-04: Org-scoped tables and `storage.objects` policies read the `o.id` claim (with the v1 `org_id` fallback only while v1 tokens exist) and apply AUTHZ-02.
- RLS-05: Policy role checks read the v2 bare role in `o.rol`, and a test proves a member cannot pass an admin policy.
- RLS-06: `insert` and `update` policies state a `with check` that applies AUTHZ-02 to the new row.
- RLS-07: The database stops `authenticated` from setting privileged columns on insert or update, through table-level revoke plus column grants or a trigger; a server allowlist alone does not count.
- RLS-08: Views in exposed schemas use `security_invoker = true`; `security definer` functions live outside exposed schemas, set `search_path = ''`, and check the caller.
- RLS-09: Secret and `service_role` keys appear only in `server-only` modules for webhooks, cron, or admin tools, and each query there filters per AUTHZ-02.
- RLS-10: Legacy `anon` and `service_role` keys are disabled once new keys are rolled out, before the early-2027 removal.
- RLS-11: Tables gated on MFA use a restrictive policy on the second `fva` entry.
- RLS-12: Each RLS change ships with a test as user A in org A that expects the AUTHZ-02 result for other users' owner-private rows, shared org A rows, and org B rows.

## Unverified

- The exact wording on `unsafeMetadata`, the custom permission naming rule, and Clerk Backend API rate limits.
- Supabase advisor lint IDs.
- Whether Supabase third-party auth accepts a Clerk OIDC ID token or template token signed by the same instance key. Probe it locally, or on an isolated preview under PROBE-01.
- Whether the old `@supabase/auth-helpers-nextjs` cookie methods are formally removed, and whether `getClaims()` verifies locally with asymmetric keys.

## Do not use as a rule

- "The token is only valid 60 seconds, so revocation is instant." It is up to about 60 seconds, plus any server cache.
- "Clerk middleware protects the app." Clerk's own docs and CVE-2026-41248 say otherwise.
- "Signed webhooks cannot be replayed." They can, within the tolerance window.
- "The `org:admin` string works in RLS." Only for v1 tokens.
- "Secret keys are safe because Supabase blocks browsers." The block is a `User-Agent` check.
- "`auth.has({ role })` is enough for org admin actions." It checks the active org only, and roles in the token can be stale.
- The items listed under Unverified.
