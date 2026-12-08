# Authentication checks

Run in step 3. Paths are relative to the harness root (see `../SKILL.md`). Each line is one check: ID, what to check, and the section that holds the rule, in `security/auth-standard.md` (auth) or `security/security-baseline.md` (baseline). Floors, windows, and token lifetimes live in the check line of `governance/security-research/auth-clerk-supabase.md`; read that line at audit time and never copy the value. Severity follows the auth standard's Failure Conditions.

A product still on Supabase Auth scores AUTHN-13 and the legacy section, and marks the Clerk-only lines `not run: Supabase Auth product`. Moving it to Clerk is its own decision, never a finding.

## Identity and organizations (AUTHN)
- AUTHN-01: every route handler, server action, and page that reads private data calls Clerk `auth()` and rejects a null user. Middleware, layouts, and client components do not count (auth, Clerk Identity and Organizations; Next.js Integration).
- AUTHN-02: user and org identity come only from the verified token; no body, param, or action argument names the actor (auth, Clerk Identity and Organizations).
- AUTHN-03: no `createRouteMatcher` decides access. Any use also checks in the handler and meets the floor AUTHN-03 holds for its own `@clerk/nextjs` major (auth, Clerk Identity and Organizations).
- AUTHN-04: each `@clerk/nextjs` and `@clerk/backend` version in the lockfile meets the floor AUTHN-04 holds for that package's own major. A higher major never passes against a lower major's floor; a major the check does not list goes to the advisories it names (auth, Clerk Identity and Organizations; baseline, Framework currency and deployments).
- AUTHN-05: `authorizedParties` is an exact origin allowlist for each environment: production origins in Production, preview origins in Preview, the local origin in development (auth, Clerk Identity and Organizations).
- AUTHN-06: checks use custom permissions; no server-side check of a system permission; reverification sits in its own `has()` call; role checks need an active org, and an org switch fetches a fresh token (auth, Clerk Identity and Organizations).
- AUTHN-07: no authorization decision reads `unsafeMetadata`, `user_metadata`, or another user-writable claim. Platform roles live in an app table or backend-only metadata, apart from org roles (auth, Platform Roles vs Tenant Roles).
- AUTHN-08: the sensitive actions the Reverification section lists require reverification at the level it names, with the server error response and the client wrapper it names (auth, Reverification).
- AUTHN-11: destructive org operations read current membership and permission from the Clerk Backend API or the database, never from the token's role alone. Reverification does not replace that read. No server cache keeps identity or role past the lifetime AUTHN-11 holds (auth, Clerk Identity and Organizations; Session Rules).
- AUTHN-15: Clerk manages sessions; no custom session system and no auth token in browser storage (auth, Session Rules).
- AUTHN-16: one application runs one auth system, and a provider other than Clerk has a documented exception (auth, Default Auth Stack).

## Clerk to Supabase
- AUTHN-12: Supabase trusts Clerk through third-party auth, in the project and in local config. supabase-js uses the publishable key with the Clerk session token callback. No Clerk `supabase` JWT template and no shared Supabase JWT secret (auth, Clerk to Supabase Third-Party Auth).
- AUTHN-14: sign-up, invite, and other write paths the app owns carry app-side rate limits that do not rely on the Clerk plan's limits (baseline, API, CSRF, CORS, and abuse limits).

## Webhooks
- AUTHN-09: every webhook handler verifies the signature on the raw body within the window AUTHN-09 holds, answers bad and stale requests with 4xx before any side effect, returns 2xx only after processing completes, commits database effects with the delivery ID record in one transaction, and answers a duplicate of a completed delivery with 2xx and no repeated effect. A handler that stores the delivery ID before its write commits fails (auth, Webhook Verification; baseline, API, CSRF, CORS, and abuse limits).
- AUTHN-10: handlers upsert by Clerk ID, ignore events older than the stored one, keep a deletion tombstone so a delayed update cannot recreate a deleted profile, and never grant a role from webhook data without re-reading the source (auth, Webhook Verification).
- API-17: webhooks from other providers (payments, email) meet the same rule as AUTHN-09 (baseline, API, CSRF, CORS, and abuse limits).

## Environments and legacy
- AUTHN-13: Supabase Auth products only: the legacy section's client, claims, proxy, and cache rules hold (auth, Legacy: Supabase Auth).
The Environment Rules section (Clerk development keys in local and Preview, live keys only in Production) is scored under SECRET-04 in `secrets-supply.md`.
