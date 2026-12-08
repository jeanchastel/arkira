# SaaS Authentication and Authorization Standard

The baseline authentication, authorization, session, and tenant-access model for Arkira-governed SaaS applications on Next.js, Vercel, and Supabase. Clerk owns identity and organizations. Supabase Postgres enforces access with RLS on Clerk claims. Products still on Supabase Auth follow the legacy section at the end.

Rules end with a tag: research file, check ID, and evidence grade. The evidence is [auth-clerk-supabase.md](../governance/security-research/auth-clerk-supabase.md), with [red-team-methods.md](../governance/security-research/red-team-methods.md) for tests. SDK patch floors, token lifetimes, tolerance windows, and key removal dates live only in those files; a rule names the check that holds the value. The wider app security rules are in the [security baseline](./security-baseline.md), platform admin and support access in [admin access and lens mode](./admin-access-and-lens-mode.md), and variable naming and scoping in the [environment variable standard](./environment-variable-standard.md).

External baseline: OWASP ASVS (Authentication, Session Management, and Authorization chapters), the OWASP Authentication, Authorization, and Session Management cheat sheets, NIST SP 800-63, and the Clerk and Supabase third-party auth guides. The ASVS edition lives in the research file's source table.

## Default Auth Stack

Clerk is the default for identity, sessions, MFA, and organizations. Supabase trusts Clerk session tokens through Supabase third-party auth, and RLS reads the Clerk user and organization IDs from the token. `auth-clerk-supabase.md AUTHN-12; Practitioner`

Deviation requires a documented exception. Acceptable reasons: the product already runs on Supabase Auth (follow the legacy section until it migrates), the product does not use Supabase as its primary data store, or an enterprise requirement such as SAML or SCIM is better served elsewhere. Approved alternates under an exception: WorkOS for enterprise SSO and SCIM, and Better Auth for owned, in-repo auth code. `auth-clerk-supabase.md AUTHN-16; Practitioner`

One application runs exactly one auth system. Running two, even during a migration, is a defect. `auth-clerk-supabase.md AUTHN-16; Practitioner`

## Core Model

Authentication answers who you are. Session management answers how the app remembers you safely. Authorization answers what you may access. Tenant authorization answers what you may access inside one organization.

User identity is not enough. Every access decision follows AUTHZ-02 in the [security baseline](./security-baseline.md), the single access rule for tables, storage objects, AI retrieval, cache keys, and probes. This standard covers how Clerk and Supabase supply the inputs that rule reads. `web-and-api.md AUTHZ-01, AUTHZ-02; Standard`

```text
Clerk user -> Clerk organization -> membership -> role -> permission -> resource (organization_id)
```

Clerk holds users, organizations, memberships, and roles. App tables key on Clerk IDs as `text` columns (`user_id`, `organization_id`). A table mirrored from Clerk by webhook (for example `profiles`) serves joins and display. It is never the authority for a role. `auth-clerk-supabase.md RLS-03, AUTHN-10; Practitioner`

## Platform Roles vs Tenant Roles

Tenant roles control access inside one organization. They are Clerk organization roles (`admin`, `member`, and custom roles) with custom permissions. Platform roles (`user`, `support_admin`, `super_admin`) control access across the product. They live in an app table or in Clerk `publicMetadata`, which only the backend writes. Do not merge the two. Platform admin access, support sessions, and impersonation follow [admin access and lens mode](./admin-access-and-lens-mode.md). `auth-clerk-supabase.md AUTHN-07; Practitioner`

## Clerk Identity and Organizations

- Every route handler, server action, and page that reads private data calls Clerk `auth()` and rejects a null `userId`. Middleware, layouts, and client `<Show>` do not count. `auth-clerk-supabase.md AUTHN-01; Practitioner`
- User and org identity come only from the verified token. No handler takes `userId`, `ownerId`, or `orgId` from a body, param, or action argument as the actor. `auth-clerk-supabase.md AUTHN-02; Standard`
- No code uses `createRouteMatcher` for authorization. Any existing use also checks in the protected handler. `auth-clerk-supabase.md AUTHN-03; Practitioner`
- Keep `@clerk/backend` and `@clerk/nextjs` at or above the advisory floors in AUTHN-04. `auth-clerk-supabase.md AUTHN-04; Practitioner`
- `clerkMiddleware()` sets `authorizedParties` to an exact origin allowlist for each environment: the production origins in Production, the preview origins in Preview, and the local origin in development. `auth-clerk-supabase.md AUTHN-05; Practitioner`
- Checks use `has({ permission })` with custom permissions. No server-side `has()` checks a system permission, and no single `has()` call combines `reverification` with a role, permission, feature, or plan. Role and permission checks need an active organization; switching orgs calls `setActive()` and fetches a fresh token. `auth-clerk-supabase.md AUTHN-06; Practitioner`
- No authorization decision reads Clerk `unsafeMetadata` or any claim the user can write. `auth-clerk-supabase.md AUTHN-07; Practitioner`
- Destructive org operations (remove a member, delete org data, change billing) check current membership and permission on the server, from the Clerk Backend API or the database, never from the token's role alone, because a role change reaches issued tokens only at refresh. Reverification is a separate requirement and does not replace this check. `auth-clerk-supabase.md AUTHN-11; Practitioner`

## Clerk to Supabase Third-Party Auth

- Activate the Supabase integration in Clerk so session tokens carry `role: authenticated`. Register Clerk as a third-party auth provider in Supabase, and in `supabase/config.toml` for local work. `auth-clerk-supabase.md AUTHN-12; Practitioner`
- Create supabase-js with the publishable key and an `accessToken` callback that returns the Clerk session token: `(await auth()).getToken()` on the server, `session?.getToken()` from `useSession()` in the browser. `auth-clerk-supabase.md AUTHN-12; Practitioner`
- No code uses the Clerk `supabase` JWT template or shares the Supabase JWT secret with Clerk. Finding either is a defect. `auth-clerk-supabase.md AUTHN-12; Practitioner`
- Know the instance's session token version. RLS reads the current `o` claims and keeps the older claim fallback only while older tokens exist. RLS-04 and RLS-05 name the versions and claims. `auth-clerk-supabase.md RLS-04, RLS-05; Practitioner`

## RLS on Clerk Claims

- RLS is on for every table in every exposed schema, and the Supabase security advisor shows zero RLS errors before release. `auth-clerk-supabase.md RLS-01; Practitioner`
- Every policy names its role (`to authenticated` or `to anon`) and its command. No `for all` policy covers user data. `auth-clerk-supabase.md RLS-02; Practitioner`
- Ownership compares `(select auth.jwt()->>'sub')` to a `text` owner column whose default is `auth.jwt()->>'sub'`. Never use `auth.uid()` with Clerk. `auth-clerk-supabase.md RLS-03; Practitioner`
- Org-scoped tables carry a non-null `organization_id` compared to `(select auth.jwt()->'o'->>'id')`. Policies on `storage.objects` read the same claims and follow AUTHZ-02. `auth-clerk-supabase.md RLS-04; Practitioner`
- Role checks in policies read the bare role, `auth.jwt()->'o'->>'rol' = 'admin'`, and a test proves a member cannot pass an admin policy. `auth-clerk-supabase.md RLS-05; Practitioner`
- `insert` and `update` policies state a `with check` clause that applies AUTHZ-02 to the new row. `auth-clerk-supabase.md RLS-06; Practitioner`
- The database protects privileged columns on insert as well as update. `authenticated` cannot set role, plan, price, or privilege flags, and cannot change org ID or owner after insert. A column `revoke` does not override a table-level grant. Revoke the table-level `insert` and `update` from `authenticated`, then grant each command only on the allowed columns, or use a trigger that rejects client-supplied privileged values. A server field allowlist does not cover direct writes through the browser client. `auth-clerk-supabase.md RLS-07; Practitioner`
- Views in exposed schemas use `security_invoker = true`. `security definer` functions live outside exposed schemas, set `search_path = ''`, and check the caller. `auth-clerk-supabase.md RLS-08; Practitioner`
- Tables gated on MFA add a restrictive policy on `auth.jwt()->'fva'->>1 != '-1'`. `auth-clerk-supabase.md RLS-11; Practitioner`
- Each RLS change ships with a test that runs as user A in org A and expects, for each row type, the result AUTHZ-02 gives: other users' owner-private rows, shared org A rows, and org B rows. `auth-clerk-supabase.md RLS-12; Practitioner`

## Webhook Verification

- Clerk webhook routes stay public in middleware and authenticate by signature: `verifyWebhook()` or Svix on the raw body, within the tolerance window AUTHN-09 names. Invalid signatures and stale timestamps get 4xx with no side effect. The handler returns 2xx only after processing completes, and commits database effects in one transaction with the `svix-id` deduplication record, so a failed run leaves no record and its non-2xx brings a retry. A duplicate of a completed delivery gets 2xx with no repeated effect. `frameworks.md API-17, auth-clerk-supabase.md AUTHN-09; Standard`
- Handlers are idempotent and order-tolerant. They upsert by Clerk ID and ignore events older than the stored `updated_at`. A deletion keeps a tombstone (Clerk user ID and deletion event time), and an update older than the tombstone is ignored, so a delayed update cannot recreate a deleted profile. Handlers never grant a role from webhook data without re-reading the source. Prefer token claims over synced copies. `auth-clerk-supabase.md AUTHN-10; Practitioner`

## Service Role Rules

The secret key and the legacy `service_role` key are technical authority, not a user role. They bypass every RLS policy, so each path that uses them does its own authorization. `auth-clerk-supabase.md RLS-09; Practitioner`

- Request paths that act for a user use the publishable key with the Clerk token, so RLS applies. `auth-clerk-supabase.md RLS-09, AUTHN-12; Practitioner`
- Secret keys appear only in `server-only` modules for webhooks, cron jobs, migrations, and admin tools. Each query there carries an explicit filter per AUTHZ-02. No `NEXT_PUBLIC_` variable holds one. `auth-clerk-supabase.md RLS-09; Practitioner`
- Disable the legacy `anon` and `service_role` keys once publishable and secret keys replace them, before the removal date RLS-10 names. `auth-clerk-supabase.md RLS-10; Practitioner`
- Supabase refusing secret keys from a browser user agent is not a control. `auth-clerk-supabase.md RLS-09; Practitioner`

## Session Rules

- Clerk manages sessions. Do not build a custom session system or store auth tokens in browser storage. `auth-clerk-supabase.md AUTHN-15; Standard`
- A revoked session or changed role stays valid in issued tokens until they refresh, and longer in any server cache keyed by user. No cache holds identity or role past the token lifetime in AUTHN-11. That allowance covers ordinary session checks only; destructive org operations read current membership, so a demoted admin is denied at once. `red-team-methods.md PROBE-11, auth-clerk-supabase.md AUTHN-11; Practitioner`
- A valid session is never sufficient authorization. `web-and-api.md AUTHZ-01; Standard`

## Reverification

Sensitive actions require Clerk reverification at `strict` or `strict_mfa`: change email or password, add or remove MFA, delete an account or org, transfer ownership, change org roles, create API keys, export all data, and change billing or payout details. Route handlers return `reverificationErrorResponse()`, server actions return `reverificationError()`, and the client wraps the call in `useReverification()`. Check reverification in its own `has()` call. `auth-clerk-supabase.md AUTHN-08, AUTHN-06; Practitioner`

## Next.js Integration

- `clerkMiddleware()` handles sessions and UX redirects only. Access checks run in Server Components, server actions, and route handlers through `auth()`. `auth-clerk-supabase.md AUTHN-01; Practitioner`
- Build the server Supabase client per request with the Clerk token, and the browser client with `useSession()`. Never import a secret-key client from browser-reachable code. `auth-clerk-supabase.md AUTHN-12, RLS-09; Practitioner`
- Use `auth()` for authorization. Call `currentUser()` only when you need profile fields, since it calls the Clerk Backend API. `auth-clerk-supabase.md AUTHN-01; Practitioner`

## Environment Rules

- Local and Preview use the Clerk development instance (`pk_test_` keys), and only Production uses live keys. Preview reads its own Supabase project or branch. `red-team-methods.md PROBE-01, supply-chain-and-secrets.md SECRET-04; Practitioner`

## Validation Required

Auth-sensitive changes prove that the app:

- refuses unauthenticated, expired, and foreign-instance tokens on every protected entry point `red-team-methods.md PROBE-10; Practitioner`
- allows access only where intended, for owner, admin, member, and anonymous callers `red-team-methods.md PROBE-05; Standard`
- gives the AUTHZ-02 result in the server and in RLS for cross-tenant access and for other users' owner-private rows `red-team-methods.md PROBE-05; Standard`
- refuses forged and stale webhooks with no side effect, and acknowledges a replayed delivery with a 2xx and no repeated side effect `red-team-methods.md PROBE-17; Practitioner`
- refuses revoked sessions and demoted roles on ordinary session checks within the token lifetime, and denies a demoted admin's first destructive organization action after demotion with no such allowance `red-team-methods.md PROBE-11, auth-clerk-supabase.md AUTHN-11; Practitioner`

Before production, every tagged rule above holds. An audit finding cites the tag of the rule it breaks.

## Failure Conditions

Use the canonical P0 to P3 scale from the Severity Classes block in `ai-engineering/root/AGENTS.md`; these auth conditions refine that scale for authentication and authorization failures. A finding cites the condition's tag.

Classify as `P0 Critical`:

- a secret or `service_role` key exposed to the client `auth-clerk-supabase.md RLS-09; Practitioner`
- unauthenticated access to private data `auth-clerk-supabase.md AUTHN-01; Practitioner`
- cross-tenant data exposure `web-and-api.md AUTHZ-01, red-team-methods.md PROBE-05; Standard`
- missing authorization on protected mutations `web-and-api.md AUTHZ-01; Standard`
- RLS disabled on exposed sensitive tables `auth-clerk-supabase.md RLS-01; Practitioner`
- an unverified webhook that writes data `frameworks.md API-17, auth-clerk-supabase.md AUTHN-09; Standard`

Classify as `P1 High`:

- middleware-only or frontend-only authorization `auth-clerk-supabase.md AUTHN-01; Practitioner`
- an authorization decision on a user-writable claim or metadata field `auth-clerk-supabase.md AUTHN-07; Practitioner`
- the Clerk `supabase` JWT template or a shared Supabase JWT secret in use `auth-clerk-supabase.md AUTHN-12; Practitioner`
- Clerk SDKs below the AUTHN-04 floors `auth-clerk-supabase.md AUTHN-04; Practitioner`
- missing auth validation tests `red-team-methods.md PROBE-05, auth-clerk-supabase.md RLS-12; Standard`
- preview and production auth confusion `red-team-methods.md PROBE-01, supply-chain-and-secrets.md SECRET-04; Practitioner`
- two auth systems wired into one application `auth-clerk-supabase.md AUTHN-16; Practitioner`
- a non-default auth provider adopted without a documented exception `auth-clerk-supabase.md AUTHN-16; Practitioner`

## Legacy: Supabase Auth

For products still on Supabase Auth until they move to Clerk. The rules above on tenancy, service role, validation, and failure still apply.

- Use `createServerClient` from `@supabase/ssr` with `getAll` and `setAll` cookie methods, never the deprecated `@supabase/auth-helpers-nextjs`. `auth-clerk-supabase.md AUTHN-13; Practitioner`
- Server code never authorizes on `getSession()`. Protect pages and data with `getClaims()`, and call `getUser()` when revocation or current metadata matters. `auth-clerk-supabase.md AUTHN-13; Practitioner`
- The proxy refreshes the session through `getClaims()` and returns the response `setAll` built. Responses with `Set-Cookie` carry no-store cache headers. `auth-clerk-supabase.md AUTHN-13; Practitioner`
- Roles live in `app_metadata` or a table, never in user-writable `user_metadata`. `auth-clerk-supabase.md AUTHN-07; Practitioner`
- RLS uses `(select auth.uid())`, which fits here because Supabase Auth IDs are uuids. `auth-clerk-supabase.md RLS-03; Practitioner`

## Reference Implementation

A hardened reference lives at `examples/auth-reference/`: tenant model, deny-by-default RLS, server-side context helpers, an audited service-role boundary, reauthentication for sensitive actions, and a cross-tenant RLS test matrix. It runs on Clerk: RLS reads the Clerk claims through `auth.jwt()`, column grants protect the organization and owner columns, and the test matrix covers org switching and owner-private rows. Copy its tenancy, RLS, service-role, and test patterns.

## Final Standard

Frontend protects experience.

Server protects behavior.

Database protects data.
