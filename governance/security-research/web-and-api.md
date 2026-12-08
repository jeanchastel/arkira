# Security research: web and API security for Next.js on Vercel

Evidence for the rules in [security-baseline.md](../../security/security-baseline.md). This file is reference only.

Check IDs are drafts until a standard cites them. A claim marked [unverified] never becomes a rule. Each family has one number sequence across this folder (see [frameworks.md](./frameworks.md)). Patch floors, CVE IDs, versions, vendor limits, and time windows live only in these files; recheck them at the source before you rely on them. The access rule and the column rule are defined only in security-baseline.md; AUTHZ-02 and AUTHZ-05 below point to them.

Researched 2026-12-07. Scope: Next.js App Router (route handlers, server actions, proxy or middleware, caching), React rendering, Supabase as the data layer, Vercel hosting. Identity and RLS mechanics live in auth-clerk-supabase.md.

## Summary

- Server actions are public POST endpoints. Next.js says to treat each one as an untrusted entry point and to authenticate, authorize, validate, and shape the return value inside it.
- Next.js published about 70 advisories from 2024 to 2026-11, including 5 middleware or proxy bypasses, 5 critical RCEs, and more than 10 cache poisoning or cross-user cache leaks in 2026. Framework version currency is a first-order control.
- Caching is the newest leak class: `use cache` keys, ISR, and CDN responses with `Set-Cookie` or user data can serve one user's data to another.
- Nonce-based CSP forces dynamic rendering of every page.
- Vercel WAF rate limits key on IP and JA4 only, with per-region counters. Per-user limits need code.

## Grading key

Standard = OWASP, NIST, CWE, or formal standard. Research = peer-reviewed or rigorous study. Industry framework = multi-company framework. Practitioner = vendor docs, advisories, blogs. [unverified] = not checked against the primary source in this pass.

## Sources

| Source | URL | Date | Grade |
|---|---|---|---|
| Next.js, Data security guide | <https://nextjs.org/docs/app/guides/data-security> | lastUpdated 2026-11-11 | Practitioner |
| Next.js, Server Actions guide (security section) | <https://nextjs.org/docs/app/guides/server-actions> | lastUpdated 2026-11-11 | Practitioner |
| Next.js, Content Security Policy guide | <https://nextjs.org/docs/app/guides/content-security-policy> | lastUpdated 2026-11-16 | Practitioner |
| Next.js, `use cache` directive | <https://nextjs.org/docs/app/api-reference/directives/use-cache> | lastUpdated 2026-12-04 | Practitioner |
| Next.js, Environment variables | <https://nextjs.org/docs/app/guides/environment-variables> | Living [unverified read] | Practitioner |
| Next.js security advisories (GitHub, full list) | <https://github.com/vercel/next.js/security/advisories> | Read 2026-12-07 via `gh api` | Practitioner (advisory) |
| GHSA-f82v-jwr5-mffw, CVE-2025-29927 middleware bypass | <https://github.com/vercel/next.js/security/advisories/GHSA-f82v-jwr5-mffw> | 2025-03-21 | Practitioner (advisory) |
| Vercel, Postmortem on Next.js middleware bypass | <https://vercel.com/blog/postmortem-on-next-js-middleware-bypass> | 2025-03 [unverified day] | Practitioner |
| React, Critical vulnerability in React Server Components (CVE-2025-55182) | <https://react.dev/blog/2025/12/03/critical-security-vulnerability-in-react-server-components> | 2025-12-03 [unverified URL slug] | Practitioner (advisory) |
| Next.js, CVE-2025-66478 notice (rejected as duplicate of CVE-2025-55182) | <https://nextjs.org/blog/CVE-2025-66478> | 2025-12 | Practitioner (advisory) |
| Vercel WAF rate limiting | <https://vercel.com/docs/vercel-firewall/vercel-waf/rate-limiting> | last_updated 2026-08-28 | Practitioner |
| Vercel rate limiting SDK (`@vercel/firewall`) | <https://vercel.com/docs/vercel-firewall/vercel-waf/rate-limiting-sdk> | Living [unverified read] | Practitioner |
| Upstash `@upstash/ratelimit` | <https://upstash.com/docs/redis/sdks/ratelimit-ts/overview> | Living [unverified read] | Practitioner |
| Vercel sensitive environment variables | <https://vercel.com/docs/environment-variables/sensitive-environment-variables> | Living [unverified read] | Practitioner |
| Supabase, Column-level security | <https://supabase.com/docs/guides/database/postgres/column-level-security> | Living | Practitioner |
| Supabase Storage access control | <https://supabase.com/docs/guides/storage/security/access-control> | Living [unverified read] | Practitioner |
| OWASP API Security Top 10 2023 (API1 BOLA, API3 BOPLA, API4 resource consumption, API5 BFLA, API7 SSRF) | <https://owasp.org/API-Security/editions/2023/en/0x11-t10/> | 2023 | Standard |
| OWASP Top 10 2025 | <https://owasp.org/Top10/> | 2025 [unverified final date] | Standard |
| OWASP cheat sheets: IDOR Prevention, Mass Assignment, XSS Prevention, SSRF Prevention, File Upload, CSRF Prevention, HTTP Headers, Content Security Policy, Logging, Error Handling, Secrets Management | <https://cheatsheetseries.owasp.org/> | Living | Standard |
| W3C Content Security Policy Level 3 | <https://www.w3.org/TR/CSP3/> | Working Draft | Standard |
| CWE-639, 862, 863, 915, 89, 79, 918, 434, 352, 942, 524, 209, 532, 200 | <https://cwe.mitre.org/> | CWE 4.x | Standard |

## Findings

Authorization.

- BOLA or IDOR (API1, CWE-639), BOPLA or mass assignment (API3, CWE-915), and BFLA (API5, CWE-285) are the main flaw classes for route handlers, server actions, and PostgREST. Standard.
- Next.js: a server action is "reachable to anyone who can send the same POST", and render-time gating "is not a security boundary". Action ID secrecy is not a control: CVE-2026-64643 disclosed internal Server Function endpoints. Closure encryption should not be relied on alone. Practitioner.
- Next.js's own IDOR example passes a whole object to an action. Its fix takes only the ID and re-reads the row under the caller's scope. Schema validation checks shape, not access. Practitioner.
- A generic "owner OR organization" predicate admits other members to owner-private drafts, and admits a creator to organization rows after they leave. The predicate must match the resource's own policy (AUTHZ-02). Practitioner (inference from CWE-639 and the Next.js example).
- Return values and Server-to-Client props are serialized. A full row leaks every column. Practitioner.
- With the user token and the publishable key, RLS is the BOLA control. With a secret key, the handler is the only control. RLS filters rows, not columns. Practitioner.
- Leaving a column out of app responses does not protect it: while `authenticated` holds table-level `select`, any caller who passes the row policy reads every column through PostgREST. The protection is the direct-read denial in AUTHZ-05: revoke table-level `select`, then grant only the readable columns, or move private columns to a separate table. Practitioner.

Middleware and proxy.

- CVE-2025-29927 (2025-03-21, critical) let a request with `x-middleware-subrequest` skip middleware; fixed per major in 15.x at 15.2.3, 14.x at 14.2.25, 13.x at 13.5.9, 12.x at 12.3.5; Vercel-hosted apps were shielded. It recurred: CVE-2024-51479, CVE-2026-44573, CVE-2026-44574, CVE-2026-44575, CVE-2026-45109, CVE-2026-64642, and Clerk's CVE-2026-41248. Practitioner (advisory).
- Path matching is fragile because one resource has many URL forms (`.rsc`, prefetch, locale, basePath, encoded params). Next.js 16 renamed middleware to `proxy.ts`; the risk is the same. Practitioner.

Injection and XSS.

- supabase-js parameterizes values. Remaining SQL risks: PostgREST filter strings built from input, string-built dynamic SQL in plpgsql, raw SQL from handlers, and `security definer` RPCs that take an owner ID. Standard (CWE-89).
- React escapes text. Escape hatches: `dangerouslySetInnerHTML`, `javascript:` URLs, `<iframe srcDoc>`, inline JSON in `<script>`, `beforeInteractive` scripts with untrusted input (CVE-2026-44580), and direct DOM writes. Standard (CWE-79).
- `react-markdown` drops raw HTML by default; `rehype-raw` without `rehype-sanitize` re-enables XSS. Practitioner.
- SVG is script-capable; the Next.js image optimizer had an SVG rejection bypass (CVE-2026-119347) and an SVG RCE (CVE-2026-96889). Practitioner (advisory).

SSRF.

- Surfaces: `next/image` remote patterns, link unfurls, import-by-URL, user-configured webhooks, input-driven `fetch`, renderers, dynamic rewrites. Standard (API7, CWE-918).
- Next.js SSRF advisories: CVE-2024-34351, CVE-2025-57822, CVE-2026-44578, CVE-2026-64645, CVE-2026-64649, CVE-2026-94483. Clerk CVE-2026-34076 leaked the Clerk secret key through `frontendApiProxy`. Practitioner (advisory).
- `images.remotePatterns` with `hostname: '**'` makes the optimizer an open fetch proxy and a cost vector. Practitioner.

File upload.

- Name, extension, and client `Content-Type` are untrusted; server-side magic-byte checks and size caps are the control. Standard (CWE-434).
- `storage.objects` uses RLS. An owner-only bucket policy lets an uploader keep access after leaving the organization, and an organization-only policy lets any member read an owner-private object; both fail AUTHZ-02. Practitioner.
- Public buckets serve any object to anyone with the URL. Signed URLs are bearer tokens. User files served from the app origin run with app cookies. Practitioner.
- Server actions cap bodies at 1 MB by default; CVE-2026-64646 was unbounded action payloads on Edge. Practitioner (advisory).

CSRF and CORS.

- Server actions get POST-only plus an `Origin` versus `Host` check. CVE-2026-27978 (2026-03) bypassed it with `Origin: null`. Practitioner (advisory).
- Route handlers have no built-in CSRF check. Lax cookies still go on top-level GET. Reflecting `Origin` with credentials is CWE-942. Standard.

Headers and CSP.

- Nonce CSP makes every page dynamic and disables static optimization, ISR, CDN caching, and PPR. `experimental.sri` keeps static generation. Practitioner.
- CVE-2026-44581 (2026-05) was an XSS in nonce handling; CVE-2026-119346 (2026-11) exposed HttpOnly cookies on Edge routes. Practitioner (advisory).
- OWASP HTTP Headers baseline includes HSTS at `max-age=63072000; includeSubDomains`, `nosniff`, `strict-origin-when-cross-origin`, `frame-ancestors 'none'`, and a restrictive `Permissions-Policy`. Standard.

Rate limiting.

- Vercel WAF rate limiting is on all plans: fixed window of 10 s to 10 min, keys IP and JA4, Hobby gets 1 rule, counters are per region. WAF keys cannot see a user ID. Practitioner.
- Framework DoS advisories (CVE-2025-55184, CVE-2026-23864, CVE-2026-23869, CVE-2026-23870, CVE-2026-64641) are fixed by patching, not by app limits. Practitioner (advisory).

Caching.

- In `use cache`, arguments and closed-over values form the key. A user-only key returns the previous organization's data after an org switch. `use cache: remote` is shared across users. Practitioner.
- Cross-user cache advisories: CVE-2026-119349, CVE-2026-119350, CVE-2026-119351, CVE-2026-119790, CVE-2026-103004, CVE-2026-94544, CVE-2026-94484, CVE-2026-94543, CVE-2025-49005, CVE-2024-46982, CVE-2025-32421, CVE-2026-44576, CVE-2026-44582. Practitioner (advisory).
- A cached `Set-Cookie` signs another user in as the wrong person (Supabase). Practitioner.

Secrets, errors, and logs.

- `NEXT_PUBLIC_*` is inlined into the client bundle. CVE-2025-55183 (2025-12) exposed Server Action source, including hard-coded secrets. Practitioner (advisory).
- Supabase errors carry `message`, `details`, `hint`, and `code`; `details` and `message` can echo submitted values. Standard (CWE-209, CWE-532).
- Next.js dev-server endpoints leaked data cross-origin (CVE-2025-48068, CVE-2026-27977, CVE-2026-94486). Practitioner (advisory).
- Patch floors as of the 2026-11-03 advisories, each for its own major only: `next` 16.x at 16.4.5, 15.x at 15.5.29. A 16.x release below 16.4.5 fails even though it is above 15.5.29. React2Shell (CVE-2025-55182, 2025-12-03, CVSS 10) was exploited within hours. Practitioner (advisory).

## Checks

- AUTHZ-01: Every server action and every mutating route handler that acts for a user calls `auth()` and checks access to the specific resource per AUTHZ-02 before acting. Signed webhook handlers have no user session and follow AUTHN-09 instead.
- AUTHZ-02: Every surface follows the access rule in security-baseline.md (AUTHZ-02). Actions take IDs, not objects.
- AUTHZ-03: Admin functions check a permission in the function itself, and a test proves a member is refused.
- AUTHZ-04: Writes use an explicit field allowlist; no request body or `FormData` spread into a write.
- AUTHZ-05: Every surface follows the column rule in security-baseline.md (AUTHZ-05); a test reads each private column through PostgREST and expects denial.
- AUTHZ-06: Privileged database clients and secret reads live in `server-only` modules.
- AUTHZ-07: Deleting `proxy.ts` leaves private data protected.
- AUTHZ-08: `next` is at or above the floor for its own major (as of 2026-11-03): 16.x at 16.4.5, 15.x at 15.5.29. A version passes only against its own major's floor. Floors for other `next` majors, and the per-major React and `react-server-dom-*` floors for the CVE-2025-55182 fix, are [unverified] here; the audit reads the Next.js and React advisories directly. Critical alerts on these and `@clerk/*` are triaged first.
- INPUT-01: Every action and handler validates input, including params, `searchParams`, headers, and `FormData`, with a schema.
- INPUT-02: No string-built SQL or unescaped PostgREST filter strings.
- INPUT-03: Raw HTML renders only through a maintained sanitizer, with a review comment.
- INPUT-04: User-supplied link and media URLs pass a scheme allowlist.
- INPUT-05: Inline JSON in `<script>` uses an escaper that handles `</script>`.
- INPUT-06: User-influenced server fetches go through one SSRF-safe helper.
- INPUT-07: `images.remotePatterns` lists exact hosts.
- INPUT-08: Uploads are magic-byte checked and size capped, stored in a private bucket whose policies follow AUTHZ-02, and served from a non-app origin.
- INPUT-09: Signed download URLs are short-lived; signed upload URLs follow an authorization check and use a server-chosen path.
- API-01: Cookie-authenticated state-changing handlers check `Origin` or `Sec-Fetch-Site` and require JSON; nothing changes state on GET.
- API-02: `serverActions.allowedOrigins` is unset or exact, and never holds `'null'`.
- API-03: CORS uses a fixed allowlist and never reflects `Origin` with credentials.
- API-04: Per-user or per-org rate limits guard expensive and abusable paths; a WAF rule covers IP floods.
- API-05: Cached functions returning user or org data key on every identity dimension AUTHZ-02 reads, or use `use cache: private`; a two-user and org-switch test compares results.
- API-06: Responses with `Set-Cookie` or user data send `Cache-Control: private, no-store`.
- API-07: Client-facing errors are generic.
- API-08: Logs exclude tokens, keys, signed URLs, and private user data, log database errors by an allowlist of fields, and record auth failures with user and resource IDs.
- API-09: No `NEXT_PUBLIC_` variable holds a secret; CI greps the client bundle.
- API-10: Previews have Deployment Protection on; `next dev` never binds publicly.
- HEADER-01: Production CSP sets `object-src`, `base-uri`, `frame-ancestors`, and `form-action`, with nonce or SRI scripts for apps with user content.
- HEADER-02: Production sends HSTS (2 years, `includeSubDomains`), `nosniff`, `strict-origin-when-cross-origin`, a restrictive `Permissions-Policy`, and no `X-Powered-By`.
- HEADER-03: A new or changed CSP runs Report-Only with a reporting endpoint before enforcement.

## Unverified

- Whether `.bind()` arguments to server actions are encrypted in current versions; treat them as tamperable.
- A published advisory for PostgREST filter injection.
- React 19 `javascript:` URL handling across 19.x, Supabase bucket MIME enforcement method, Vercel default HSTS scope, Edge Config limits, and the `__session` SameSite value.
- Proposed numeric defaults with no source: a 48-hour patch SLA (AUTHZ-08), 15-minute signed URLs (INPUT-09), one release in Report-Only (HEADER-03).

## Do not use as a rule

- "Server action IDs are secret, so unused or unlinked actions are safe." CVE-2026-64643 disclosed internal endpoints.
- "Closure encryption protects server action arguments." It covers closed-over values only.
- "Same-origin check stops all CSRF on actions." CVE-2026-27978 bypassed it with `Origin: null`.
- "Vercel hosting makes us immune." Most 2026 advisories list no host exemption.
- "Zod validation prevents IDOR." It checks shape, not access.
- "RLS covers mass assignment." RLS filters rows, not columns.
- "Nonce CSP is free." It disables static rendering, ISR, CDN caching, and PPR.
- "WAF rate limits are global." Counters are per region.
- The proposed numeric defaults listed under Unverified. They are drafting choices, not sourced requirements.
