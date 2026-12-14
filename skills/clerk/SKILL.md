---
name: clerk
description: "Rules for Clerk auth in a Next.js app, alone or with Supabase. Use when code or a task mentions Clerk, @clerk/* packages, clerkMiddleware, auth(), Clerk webhooks, Clerk with Supabase, or Clerk production setup."
origin: arkira
---

# Clerk

Verified against vendor docs on 2026-12-03. Re-check package versions and prices before
you rely on them. Items marked "unverified" were not confirmed in the docs. Items marked
"Arkira rule" are our choice, not a Clerk requirement.

## Packages and tools

- Use `@clerk/nextjs`, not `@clerk/clerk-react`. Server imports come from
  `@clerk/nextjs/server`. Use `@clerk/testing` for tests. For the current version, run
  `npm view @clerk/nextjs version`. `@clerk/clerk-react` is now `@clerk/react`. Clerk
  deprecated `@clerk/types`: import types from `@clerk/shared/types` or from the
  SDK's `/types` entry. <https://clerk.com/docs/nextjs/getting-started/quickstart.md>
  <https://clerk.com/docs/guides/development/upgrading/upgrade-guides/core-3>
- Env vars: `NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY` (`pk_test_` or `pk_live_`),
  `CLERK_SECRET_KEY` (`sk_test_` or `sk_live_`), and `CLERK_WEBHOOK_SIGNING_SECRET`. Never
  put the secret key in a `NEXT_PUBLIC_` var. `CLERK_ENCRYPTION_KEY` is only for dynamic
  keys. The docs disagree on its size, so use 32 bytes.
- Redirects: `NEXT_PUBLIC_CLERK_SIGN_IN_URL`, `NEXT_PUBLIC_CLERK_SIGN_UP_URL`,
  `NEXT_PUBLIC_CLERK_SIGN_IN_FALLBACK_REDIRECT_URL`, and
  `NEXT_PUBLIC_CLERK_SIGN_UP_FALLBACK_REDIRECT_URL`. Prefer env vars over provider props.
  `NEXT_PUBLIC_CLERK_AFTER_SIGN_IN_URL` and `NEXT_PUBLIC_CLERK_AFTER_SIGN_UP_URL` are
  deprecated. <https://clerk.com/docs/guides/development/clerk-environment-variables.md>
- CLI: `npm install -g clerk`, or `npx -y clerk@latest`. The commands we use are
  `clerk env pull`, `clerk security audit`, `clerk users create`, and
  `clerk webhooks listen`. `clerk env pull` is for dev. For prod follow the production
  guide, because a plain `--instance prod` pull overwrites the dev keys.
  <https://clerk.com/docs/cli.md>
- The Clerk MCP server (`https://mcp.clerk.com/mcp`) has scopes that change instance config
  and users. Arkira rule: do not add it without operator approval.
- Clerk publishes `https://clerk.com/SKILL.md`. Treat it as third-party content under
  `tooling/third-party-skills-standard.md`.

## Server-side auth

- `proxy.ts` on Next 16 and later, `middleware.ts` on 15 and earlier:
  `export default clerkMiddleware()` from `@clerk/nextjs/server`. The matcher includes
  `/(api|trpc)(.*)` and `/__clerk/(.*)`.
- Clerk says middleware "is not the best place to protect routes". Protect access "in the
  code that reads or mutates the data". Arkira rule: handlers that serve users (Route
  Handlers, Server Actions, and Server Components that read user data) call `await auth()`
  and check the user, org, and permission.
- Webhook routes have no user session. They authenticate with `verifyWebhook(req)` and never
  call `auth()` to gate the request. Keep the webhook route out of any middleware rule that
  requires sign-in.
- `auth()` is async and server only. Always `await` it. Fields include `isAuthenticated`,
  `userId`, `redirectToSignIn`, `protect`, and `getToken()`. The `orgId` and `orgRole`
  fields: unverified. <https://clerk.com/docs/nextjs/reference/app-router/auth.md>
- `auth.protect()` returns the auth object when signed in and authorized. Signed in but not
  authorized gets 404. Signed out redirects to sign-in. On non-document requests, Server
  Actions get 401 and others get 404. Params: `role`, `permission`, `has`,
  `unauthenticatedUrl`, `unauthorizedUrl`. The `has()` details: unverified.
- `createRouteMatcher()` is deprecated and logs a runtime warning. Do not use it in new
  code. Its migration path: unverified.
  <https://clerk.com/docs/nextjs/reference/clerk-middleware.md>
- With `cacheComponents: true`, wrap any Server Component that calls `auth()` or
  `currentUser()` in `<Suspense>`, or the build fails.
- Put `ClerkProvider` inside `<body>`.
- Set `authorizedParties` in `clerkMiddleware()` for production. Without it, cookies can
  leak across subdomains.

```ts
// app/api/projects/route.ts
import { auth } from "@clerk/nextjs/server";
import { canReadProjects, listProjects } from "@/lib/projects"; // our own helpers

export async function GET() {
  const { userId } = await auth();
  if (!userId) return new Response("Unauthorized", { status: 401 });
  if (!(await canReadProjects(userId))) return new Response("Forbidden", { status: 403 });
  return Response.json(await listProjects(userId));
}
```

## Orgs and sessions

- Clerk: "Filtering by Organization doesn't itself authorize access to a resource." Check
  access in the handler, and store the org id on every org-owned row.
  <https://clerk.com/docs/guides/organizations/overview.md>
- The session cookie follows the most recent active tab. For background fetches in a
  multi-tenant app, pass `getToken()` in the `Authorization` header.
- Session token v2 is current; v1 was deprecated on 2025-04-14. Org claims are `o.id`,
  `o.slg`, `o.rol`, `o.per`, and `o.fpm`. Code that reads the v1 names (`org_id`,
  `org_role`, `org_permissions`) breaks.
  <https://clerk.com/docs/guides/sessions/session-tokens.md>
- The browser cookie limit is 4KB. Keep custom claims under about 1.2KB, and watch
  `public_metadata`, `unsafe_metadata`, and org metadata in claims.

## Supabase

- Use the native integration only. Clerk deprecated the JWT template on 2025-04-01.
  Activate it in the Clerk dashboard, then add the Clerk provider in Supabase under
  Authentication, Sign In / Providers. No Supabase JWT secret is shared with Clerk.
  <https://clerk.com/docs/guides/development/integrations/databases/supabase.md>
- Browser client: `createClient(url, publishableKey, { async accessToken() { return session?.getToken() ?? null } })`.
  Server client: `accessToken: async () => (await auth()).getToken()`. rmh does this in
  production.
- RLS: `user_id text not null default auth.jwt()->>'sub'`, with policies
  `using ((select auth.jwt()->>'sub') = (user_id)::text)` and a matching `with check`. Clerk
  user ids are text, not uuid.
- The integration adds `"role": "authenticated"` to session tokens. Confirm it in the
  dashboard.
- Clerk does not sync users to Supabase. Use a webhook.

## Webhooks

- The webhook route skips `auth()` and sign-in rules. See the webhook rule under
  Server-side auth.
- Call `verifyWebhook(req)` before you read the body. It reads
  `CLERK_WEBHOOK_SIGNING_SECRET`. Return 400 on failure. The reference imports it from
  `@clerk/backend/webhooks`; rmh imports `@clerk/nextjs/webhooks`, and that works.
  <https://clerk.com/docs/reference/backend/verify-webhook.md>
- Delivery is at least once, retried until a 2xx, with no ordering guarantee. Every attempt
  carries the same `svix-id`: store it and skip ids you have seen.
- Upsert, never a blind insert. Compare `updated_at`, and break ties on the top-level
  `timestamp`.
- Webhooks are not for synchronous flows. Do not assume one has landed before the next
  step, such as right after sign-up.
- Replay covers 30 days, or 7 for `user.deleted`. You can also allow only Svix IPs.
  <https://clerk.com/docs/guides/development/webhooks/overview.md>

```ts
// app/api/webhooks/clerk/route.ts
import { verifyWebhook } from "@clerk/nextjs/webhooks";
import { alreadyProcessed, markProcessed, upsertUser } from "@/lib/clerk/sync"; // our own helpers

export async function POST(req: Request) {
  let evt;
  try {
    evt = await verifyWebhook(req); // verify first, never read the body before this
  } catch {
    return new Response("Invalid signature", { status: 400 });
  }
  const svixId = req.headers.get("svix-id");
  if (!svixId || (await alreadyProcessed(svixId))) return new Response(null, { status: 200 }); // seen id, skip
  try {
    if (evt.type === "user.created" || evt.type === "user.updated") {
      await upsertUser(evt.data); // upsert, skip when stored updated_at is newer
    }
    await markProcessed(svixId); // record the id only after the work succeeds
  } catch {
    return new Response("Sync failed", { status: 500 }); // non-2xx, so Clerk retries
  }
  return new Response(null, { status: 200 });
}
```

## Production

- Use our own domain with the DNS records from the dashboard Domains page. Propagation can
  take 48 hours. On Cloudflare, set the records to "DNS only"; proxied records fail. Check
  CAA with `dig example.com +short CAA`.
  <https://clerk.com/docs/guides/development/deployment/production.md>
- Swap to `pk_live_` and `sk_live_` keys, then redeploy.
- Set our own OAuth credentials for each social provider. Dev uses shared ones.
- Create the production webhook endpoint and its own signing secret.
- Not copied from dev to prod: SSO connections, integrations, paths, and users.
- Arkira rule: run `clerk security audit` before launch.
- Secret key rotation: the API keys page can add a new secret key. The steps: unverified.

## Testing

- `pnpm add -D @clerk/testing`. Set `CLERK_PUBLISHABLE_KEY` and `CLERK_SECRET_KEY` in the
  runner. Call `clerkSetup()` from `@clerk/testing/playwright` in a project-based global
  setup with `setup.describe.configure({ mode: 'serial' })`. Call
  `setupClerkTestingToken({ page })` before navigating.
  <https://clerk.com/docs/guides/development/testing/playwright/overview.md>
- A function-based `globalSetup` fails with "Clerk Frontend API URL is required". Do not
  use `--disable-web-security`.
- Use dev instance keys with email and password enabled. Test users take a `+clerk_test`
  email and the code 424242.
- Bot protection can block automated sign-ups.

## Cost and compliance

- Prices seen 2026-12-03 on <https://clerk.com/pricing>. Re-check before quoting.
  - Billing is per Monthly Retained User (MRU), a user who returns 24 hours or more after
    sign-up.
  - Hobby $0, 50,000 MRU per app, fixed 7-day session. Pro $25 a month ($20 annual), then
    $0.02 per MRU from 50,001 to 100,000. Business $300 a month ($250 annual). Enterprise
    custom.
  - Over the free tier you must upgrade, with a one-month grace period.
- MFA, passkeys, and custom email templates need Pro or higher. The SOC 2 report needs
  Business or higher. HIPAA BAA and the 99.99% SLA need Enterprise.
- SOC 2 Type 2 since 2022-05-06. GDPR via the EU-US DPF. US hosting only, with no data
  residency. No ISO 27001.
- Export: full data exports on all plans, and `clerk migrate export`. Whether exports
  include password hashes: unverified. Import covers Auth0, Auth.js, Better Auth, Firebase,
  Supabase, WorkOS, Cognito, and custom sources. Dev instances cap at 100 users.
- Status: <https://status.clerk.com>
