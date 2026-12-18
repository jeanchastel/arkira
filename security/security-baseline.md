# Security Baseline

The harness app security standard. It covers attacks on the product itself: broken authorization, injection, token trust, leaked secrets, poisoned dependencies, and abuse of AI features. It also covers the personal data and identity data a product holds, and the platform accounts it runs on. It targets the fleet stack of Next.js App Router, Clerk, Supabase Postgres with RLS, Vercel, and GitHub Actions. Harm between users belongs to the [trust and safety standard](../governance/trust-safety-standard.md). New work follows this standard at design time, and audits judge against it.

## Scope and sources

Every rule ends with a tag: research file, check ID, and evidence grade. The research files sit in `governance/security-research/`: [frameworks](../governance/security-research/frameworks.md), [auth-clerk-supabase](../governance/security-research/auth-clerk-supabase.md), [web-and-api](../governance/security-research/web-and-api.md), [supply-chain-and-secrets](../governance/security-research/supply-chain-and-secrets.md), [red-team-methods](../governance/security-research/red-team-methods.md), [ai-features](../governance/security-research/ai-features.md), and [privacy-and-identity](../governance/security-research/privacy-and-identity.md). Each check family has one number sequence across those files.

Grades: Standard (OWASP, NIST, CWE, SLSA, formal standards), Research, Industry framework, Practitioner, and Program decision (an operator choice recorded in an approved spec). Audit severity follows the consequence, not the grade. A claim the research marks [unverified] never becomes a rule. The rules map to OWASP ASVS Level 2, the level OWASP sets for most applications. frameworks.md names the edition.

This standard indexes volatile values instead of copying them. Patch floors, CVE IDs, version numbers, vendor plan limits, and time windows live only in the research files. A rule names the check that holds the value, and the reader takes the value from there.

Links, not restated: identity, sessions, Clerk claims, RLS, webhooks, and the service role follow the [auth standard](./auth-standard.md). Secret scans follow the [secret scanning standard](./secret-scanning-standard.md). Environment variable naming, scoping, and documentation follow the [environment variable standard](./environment-variable-standard.md). Platform admin, support access, and impersonation follow [admin access and lens mode](./admin-access-and-lens-mode.md).

Do not use as a rule, for the reasons each research file gives: "comply with the OWASP Top 10", "achieve ASVS Level 3", "middleware protects the route", "server action IDs are private", "RLS enabled means safe", "Zod validation prevents IDOR", "has provenance, so it is safe", "zero `npm audit` findings", "nonce CSP is free", an injection classifier or a system prompt line as the prompt injection control, and any numeric default the research marks as proposed.

## The access rule (AUTHZ-02)

AUTHZ-02 is the single access rule for every surface: tables, storage objects, AI retrieval and indexed passages, cache keys, and probes. Every other rule that touches access points here instead of restating it.

- A caller reaches a resource only under that resource's own policy. An owner-private resource needs ownership and the active organization. A shared organization resource needs active membership in its organization, plus the role or permission where the action needs one. No surface uses a generic "owner OR organization" test. `web-and-api.md AUTHZ-02, frameworks.md AUTHZ-10; Standard`
- A column the caller may not read is never exposed through any surface: a response, a prop, a direct PostgREST read, a retrieved passage, or a cache entry. `web-and-api.md AUTHZ-05, frameworks.md AUTHZ-12; Standard`

## Design and threat modeling

- A spec for a feature that adds an entry point (route handler, server action, RPC, webhook), a table or policy, a role, an upload, an outbound fetch, an LLM call, or a third-party integration holds a short threat note: trust boundaries crossed, the STRIDE letters that apply, and the covering check IDs. Copy, styling, and client-only UI with no new data flow need none. `frameworks.md AUTHZ-18; Standard`
- Each product keeps one data-flow diagram and one attack tree for "read another user's or tenant's data", reviewed on each architecture change. `frameworks.md AUTHZ-19; Industry framework`

## Server entry points and authorization

- Every server action, route handler, and page that reads private data checks identity and the caller's right to the specific resource, per AUTHZ-02, inside its own body. A page or layout check does not cover an action. `web-and-api.md AUTHZ-01, frameworks.md AUTHZ-09; Standard`
- Middleware or `proxy.ts` is never the only authorization layer. A reviewer can delete it and private data stays protected. `web-and-api.md AUTHZ-07, frameworks.md AUTHZ-13; Standard`
- Actions and handlers take resource IDs, never resource objects, and re-read the row per AUTHZ-02, or rely on RLS with the user's token. `web-and-api.md AUTHZ-02, frameworks.md AUTHZ-10; Standard`
- Writes pick fields from an explicit allowlist. No request body or `FormData` is spread into an insert or update. `web-and-api.md AUTHZ-04, frameworks.md AUTHZ-11; Standard`
- Return values and Client Component props are DTOs with named fields. No `select('*')` row reaches the client. A private column is protected in the database, not only left out of responses, and a test reads it directly through PostgREST and expects denial, per AUTHZ-05. `web-and-api.md AUTHZ-05, frameworks.md AUTHZ-12; Standard`
- Privileged database clients (service role or secret key), secret-bearing modules, and secret `process.env` reads live in `server-only` modules. The browser Supabase client with the publishable key and the Clerk token is allowed. `web-and-api.md AUTHZ-06; Practitioner`
- Admin and moderator functions check a permission on the server, never a request field, and a test proves the server refuses a member. `web-and-api.md AUTHZ-03, frameworks.md API-14; Standard`
- A `catch` block in an auth, authorization, or payment path never lets the request continue. Errors there fail closed. `frameworks.md INPUT-12; Standard`
- The repo keeps a generated inventory of route handlers, exported server actions, exposed schemas, and RPC functions. A new entry in a diff triggers authorization review. `frameworks.md API-15; Standard`
- Missing authorization on a protected read or write is `P0 Critical`. `frameworks.md AUTHZ-09; Standard`

## Input and output

- Every action and handler validates input with a schema at the boundary, including route params, `searchParams`, headers, and `FormData`. `web-and-api.md INPUT-01, frameworks.md INPUT-10; Standard`
- No string-built SQL. Raw queries bind parameters, plpgsql dynamic SQL uses `format('%I')` with `%L` or `USING`, and PostgREST filter strings never interpolate unescaped input. `web-and-api.md INPUT-02, frameworks.md INPUT-11; Standard`
- Raw HTML from users or models renders only through a maintained sanitizer, and each use carries a review comment. No `rehype-raw` without `rehype-sanitize`. `web-and-api.md INPUT-03, frameworks.md INPUT-16; Standard`
- User-supplied link and media URLs pass a scheme allowlist. Inline JSON in `<script>` tags uses an escaper that handles `</script>`. `web-and-api.md INPUT-04, INPUT-05; Practitioner`
- No `eval`, `new Function`, `child_process` with user data, or dynamic `import()` of a user-controlled path. `frameworks.md INPUT-18; Standard`
- Server-side fetches of user-influenced URLs go through one SSRF-safe helper: https only, private ranges blocked after DNS resolution, redirects re-checked, size and time capped. `images.remotePatterns` lists exact hosts. `web-and-api.md INPUT-06, INPUT-07, frameworks.md INPUT-14; Standard`
- Uploads check magic bytes against an allowlist and a size cap on the server, never use the client filename as a path, go to a private bucket, and load from a non-app origin. Storage object policies follow AUTHZ-02. `web-and-api.md INPUT-08, frameworks.md INPUT-17; Standard`
- Signed download URLs are short-lived. The server issues signed upload URLs only after an authorization check and to a path it chooses. `web-and-api.md INPUT-09; Practitioner`

## API, CSRF, CORS, and abuse limits

- Cookie-authenticated route handlers that change state check `Origin` or `Sec-Fetch-Site` and require `application/json`. Nothing changes state on GET. `web-and-api.md API-01, frameworks.md API-20; Standard`
- `serverActions.allowedOrigins` is unset or lists exact hosts, and never holds `'null'`. `web-and-api.md API-02; Practitioner`
- CORS uses a fixed origin allowlist. No handler that reads cookies or the Clerk session reflects `Origin` with credentials or sends a wildcard. `web-and-api.md API-03, frameworks.md API-11; Standard`
- Per-user or per-org rate limits guard sign-up and invite paths the app owns, email sends, uploads, search, AI and paid API calls, and webhook receivers. A platform rule covers IP floods. The app owns these limits whatever its vendor plan provides. `web-and-api.md API-04, auth-clerk-supabase.md AUTHN-14; Standard`
- Every list endpoint and action enforces a maximum page size and a server-side default. `frameworks.md API-12; Standard`
- Third-party API responses are schema-validated before use, with timeouts and size limits. `frameworks.md API-16; Standard`
- Every webhook handler verifies the provider signature on the raw body and rejects bad signatures and stale timestamps with 4xx before any side effect. It returns 2xx only after processing completes, commits database effects in one transaction with the delivery-ID record, and answers a duplicate of a completed delivery with 2xx and no repeated effect. Clerk webhooks follow the auth standard. `frameworks.md API-17, auth-clerk-supabase.md AUTHN-09; Standard`

## Caching

- Cached functions (`use cache`, `unstable_cache`, cached `fetch`) that return user or org data key on every identity dimension that AUTHZ-02 reads for the result, or use `use cache: private`. A test calls them as two users, and as one user who switches orgs, and compares. `web-and-api.md API-05; Standard`
- Responses that carry `Set-Cookie` or user data send `Cache-Control: private, no-store`, and the build output shows authenticated routes as dynamic. `web-and-api.md API-06; Practitioner`

## Headers

- Production sends a CSP with `object-src 'none'`, `base-uri 'self'`, `frame-ancestors 'none'` or an explicit frame allowlist, and `form-action 'self'`. Apps with user content use a nonce with `'strict-dynamic'`, or SRI hashes where a page must render statically. `'unsafe-eval'` appears only in development. `web-and-api.md HEADER-01; Standard`
- Production sends HSTS with the settings in HEADER-02, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, and a `Permissions-Policy` that denies unused features. `X-Powered-By` is off. `web-and-api.md HEADER-02; Standard`
- A new or changed CSP runs in Report-Only with a reporting endpoint before enforcement. `web-and-api.md HEADER-03; Standard`

## Errors and logging

- Client-facing errors are generic. Supabase `details` and `hint`, stack traces, and SQL never reach the client. `web-and-api.md API-07; Standard`
- Logs and error reports exclude tokens, cookies, `Authorization` headers, keys, signed URLs, and private user data (message bodies, profile fields, request bodies with personal data). Database errors log only allowlisted fields (error code, constraint name, request ID), never `details` or `message`. Logs record auth and authorization failures, rate-limit hits, webhook verification failures, and admin actions with user and resource IDs. `web-and-api.md API-08; Standard`

## Framework currency and deployments

- Keep `next`, `react`, and `react-server-dom-*` at or above the patch floors in web-and-api.md AUTHZ-08, and `@clerk/backend` and `@clerk/nextjs` at or above the floors in auth-clerk-supabase.md AUTHN-04. Triage critical alerts on these packages first. `web-and-api.md AUTHZ-08, auth-clerk-supabase.md AUTHN-04; Practitioner`
- Preview deployments have Vercel Deployment Protection on, and `next dev` never binds to a public interface. `web-and-api.md API-10; Practitioner`

## Secrets and environments

- No secret sits in a `NEXT_PUBLIC_` variable or a client bundle. Only server code imports Supabase secret or service-role keys and the Clerk secret key, and CI greps the built client bundle for secret patterns. `supply-chain-and-secrets.md SECRET-03, web-and-api.md API-09; Standard`
- Production, Preview, and Development use different credentials. Preview never holds production database, payment, or email-sending secrets, and it reads its own Supabase project or branch. `supply-chain-and-secrets.md SECRET-04, web-and-api.md API-09; Practitioner`
- Mark production secrets in Vercel as Sensitive. Deploy and publish secrets live in GitHub Environments with protected-branch rules. `supply-chain-and-secrets.md SECRET-05, SECRET-06; Practitioner`
- A rotation runbook lists every credential class with its steps and owner. After a machine or CI job is compromised, rotate every credential it could reach, and do so before any history cleanup. `supply-chain-and-secrets.md SECRET-07; Practitioner`
- Tokens are fine-grained and expiring. No long-lived npm write token sits on a developer machine. Workflows never echo secrets or upload `.env` or `.npmrc` as artifacts. `supply-chain-and-secrets.md SECRET-08, SECRET-09; Practitioner`
- AI coding agents cannot read `.env*` files, secret stores, or credential files, and agent sessions never run with production credentials in the environment. `supply-chain-and-secrets.md SECRET-10; Practitioner`

## Personal data

These rules apply to every product. They name duties and their sources, never a legal value, and counsel confirms what applies before launch.

- The product's `DESIGN.md` has a Personal data section that lists each table, column, bucket, log, and vendor holding personal data, why the product needs it, and how long it keeps it. Each vendor entry names its data processing agreement. A feature collects only fields that section lists. `privacy-and-identity.md PRIV-07; Standard`
- A hashed, salted, or HMAC'd identifier counts as personal data, with the same access, retention, and deletion duties as the raw value. `privacy-and-identity.md PRIV-01; Standard`
- Retention covers backups and vendor copies. A scheduled job deletes personal data past its retention period. The privacy notice states how long backups keep deleted data. `privacy-and-identity.md PRIV-09, PRIV-13; Standard`
- Users export their data and delete their account in the app. Deletion removes the user's rows, removes their Storage objects explicitly (deleting a row does not remove them), and asks each vendor in the Personal data section to delete its copy. `privacy-and-identity.md PRIV-10, PRIV-15; Standard`
- The product keeps a deletion log of user IDs, or their HMACs, and re-applies it after any backup or point-in-time restore. `privacy-and-identity.md PRIV-14; Standard`
- The server decodes and re-encodes every uploaded image, which strips EXIF, GPS, and other metadata, before storage or display. Stored names are server-generated random IDs. `privacy-and-identity.md PRIV-19, PRIV-20; Standard`
- The app stores phone numbers in E.164. Sign-up, sign-in, and reset responses never reveal whether an email or phone is registered: same message, same status code, comparable timing. `privacy-and-identity.md PRIV-21, PRIV-22; Standard`
- Personal data never appears in URLs, query strings, analytics events, or tracker payloads. Analytics receives no contact details. `privacy-and-identity.md PRIV-08; Standard`
- Sentry init sets `dataCollection` explicitly with `userInfo`, `cookies`, `httpHeaders`, `httpBodies`, `urlQueryParams`, `databaseQueryData`, `stackFrameVariables`, `genAI`, `graphQL`, `mcp`, and `queues` off (or `sendDefaultPii: false` on an SDK without `dataCollection`). Errors, stack traces, breadcrumbs, and performance data stay on. The app identifies a user to Sentry only by internal ID with `Sentry.setUser({ id })`, never by email or IP. An app that scrubs in `beforeSendTransaction` or a static `beforeSendSpan` sets `traceLifecycle: 'static'` and wraps `beforeSendSpan` with `withStaticSpan`, because the SDK 11 default skips both. `privacy-and-identity.md PRIV-17; Practitioner, Program decision`
- Session replay masks every input. Sentry Replay keeps `maskAllText`, `maskAllInputs`, and `blockAllMedia` on, and each `unmask` selector carries a review note. PostHog replay sets `maskTextSelector: "*"` or marks personal-data regions `ph-no-capture`, and never sets `maskAllInputs: false`. `privacy-and-identity.md PRIV-16, PRIV-18; Practitioner`
- Production personal data never leaves production. Local and preview databases hold seed data only. `privacy-and-identity.md PRIV-24; Program decision`
- Where the law requires it, the product honors the Global Privacy Control signal as an opt-out and asks for consent before non-essential cookies. Counsel confirms which laws apply before launch, and the Personal data section records the answer. `privacy-and-identity.md PRIV-11, PRIV-25; Standard`
- A written breach plan names who decides, who is told, what starts it, and who assesses notification duties. Alerts on auth failures, rate-limit hits, webhook failures, and admin actions feed it. `privacy-and-identity.md PRIV-12, PLAT-09; Standard`

## Identity data

These rules apply when a product verifies identity.

- The verification vendor holds documents, photos, and selfies. The app stores only the vendor's verification ID, the result, the date, and the vendor name, and collects only the attributes the stated purpose needs. `privacy-and-identity.md IDV-01, IDV-04; Standard`
- The app never stores a raw ID number. It stores an HMAC-SHA256 of the normalized `country:region:doctype:NUMBER` string and a `key_id`. The key is a server-only secret, never in the database. A plain or salted hash is not allowed, because an attacker can hash every possible ID number and match. A rotation plan covers the key. `privacy-and-identity.md IDV-11, PRIV-02, PRIV-03, PRIV-04; Standard`
- The server computes the hash when the result arrives, from a verified webhook or a server call, and then drops the raw value. The raw value never reaches logs, error reports, analytics, AI prompts, vendor metadata, or the browser. `privacy-and-identity.md IDV-12; Standard`
- One server module talks to the vendor, with a vendor-scoped restricted key that expands only the fields it needs. A vendor change touches only that module, and the hash format stays the same. `privacy-and-identity.md IDV-05; Practitioner`
- Deletion covers both sides: the app's rows, and a vendor redact or delete request on account deletion and at the end of the retention period, confirmed by webhook or status. `privacy-and-identity.md IDV-03, IDV-06, IDV-07; Practitioner`
- A vendor qualifies only with a deletion API, a signed webhook, a stated retention period, a data processing agreement, and biometric consent in its flow. `privacy-and-identity.md IDV-13; Program decision`
- Biometric capture follows a public use statement and explicit consent recorded on the account. Biometric data is never sold or shared for profit. Before launch, counsel confirms which biometric statutes apply, the breach notice duties for ID numbers, and the privacy notice. `privacy-and-identity.md IDV-02, IDV-08, IDV-09, IDV-10, PRIV-05; Standard`

## Platform and operations

These rules apply to every product.

- Production has backups and point-in-time recovery on, and the operator tests a restore to a new project on a schedule. `privacy-and-identity.md PLAT-12; Practitioner`
- GitHub, Vercel, Supabase, Clerk, and Stripe accounts use MFA and least-privilege roles, with enforcement on where the platform offers it. The operator reviews members and tokens on the interval in PLAT-06, because enforcement leaves some members and tokens in place. `privacy-and-identity.md PLAT-05, PLAT-06, PLAT-13; Practitioner`
- A leaver loses access the same day. An offboarding checklist removes them from every platform account and revokes their tokens and keys. `privacy-and-identity.md PLAT-07; Standard`
- AI agents and MCP servers never connect to a production database without operator approval for that session, and then read-only, scoped to one project, with a minimal tool set. Agent writes and deploys need human approval. `privacy-and-identity.md PLAT-03, PLAT-04; Standard`
- Every sending domain has SPF, DKIM, and a DMARC record that passes with From: alignment. `privacy-and-identity.md PLAT-01; Standard`
- Card data stays on the payment provider's hosted page or elements. The app never receives a card number, and payment pages meet the CSP rule in Headers (HEADER-01). `privacy-and-identity.md PRIV-23, PLAT-02; Standard`
- Serious security events alert a named owner, and each product has an incident response plan tested on a schedule. `privacy-and-identity.md PLAT-09, PLAT-11; Standard`
- A product that verifies identity or handles money gets an outside penetration test before launch. `privacy-and-identity.md PLAT-14; Program decision`

## Supply chain

- The repo commits the lockfile, CI installs with a frozen lockfile, and the `packageManager` field pins pnpm. `supply-chain-and-secrets.md SUPPLY-01, frameworks.md API-22; Standard`
- pnpm keeps `strictDepBuilds` on with a named `allowBuilds` list, never `dangerouslyAllowAllBuilds`, and PR review covers each new entry. `supply-chain-and-secrets.md SUPPLY-02; Practitioner`
- `minimumReleaseAge` stays at or above the floor in SUPPLY-03, `trustPolicy` is `no-downgrade`, and `blockExoticSubdeps` stays on. Each exclude entry records a reason. `supply-chain-and-secrets.md SUPPLY-03, SUPPLY-04, SUPPLY-05; Practitioner`
- Every lockfile resolution points at the approved registry over HTTPS. `supply-chain-and-secrets.md SUPPLY-06; Practitioner`
- A new dependency passes an existence, age, repo-link, and name-similarity check before merge, with extra weight when an AI agent added it. `supply-chain-and-secrets.md SUPPLY-07, frameworks.md API-19; Research`
- Dependabot covers `npm` and `github-actions`, groups version updates, keeps the cooldown in SUPPLY-08, and leaves security updates immediate. `supply-chain-and-secrets.md SUPPLY-08; Practitioner`
- CI fails on high or critical advisories in production dependencies and on any malicious-package advisory. Dev-only findings go to triage, and every ignore carries a reason and an expiry. `supply-chain-and-secrets.md SUPPLY-09; Practitioner`
- Pin third-party actions to a full commit SHA with a version comment, and keep the pins current. Workflows set least-privilege `permissions`, never run PR-controlled code under `pull_request_target`, `workflow_run`, or `issue_comment`, pass untrusted values through `env:`, and set `persist-credentials: false` unless a later step pushes. `supply-chain-and-secrets.md SUPPLY-10 to SUPPLY-14, frameworks.md API-21; Standard`
- Workflows pass `zizmor` with no high findings, use OIDC where the provider supports it, and keep privileged caches out of reach of untrusted triggers. `supply-chain-and-secrets.md SUPPLY-15, SUPPLY-16, SUPPLY-18; Practitioner`
- The self-hosted runner serves private repos only, runs no fork-PR jobs, runs as a dedicated user without operator credentials, gives each job a fresh container without the host socket or home mounted, and alerts on unknown runner registrations. `supply-chain-and-secrets.md SUPPLY-17; Practitioner`
- Changes to AI agent config, hooks, and MCP config get the same review as code. `supply-chain-and-secrets.md SUPPLY-19; Industry framework`

## AI features

These rules apply when a product has an LLM feature.

- Each AI feature records a lethal trifecta check: untrusted content, private data, and an outbound channel in one model context. If all three meet, the design removes one. Untrusted third-party content goes to model calls with no write tools and no private data, unless a plan-then-execute or dual-model pattern isolates it. `ai-features.md AI-01, AI-05; Research`
- Tools and retrieval run as the end user with RLS on. No AI path uses the service-role or secret key. Tools take narrow, schema-validated parameters, the server re-checks auth and access per AUTHZ-02 on every call, and no tool runs general SQL, shell, or arbitrary URL fetches. `ai-features.md AI-02, AI-03, frameworks.md AUTHZ-17; Standard`
- Consequential tool actions (send, post, pay, delete, share, change permissions) need user confirmation in app-rendered UI that shows the real parameters. `ai-features.md AI-04; Standard`
- Treat model output as untrusted input: no raw HTML, an allowlist sanitizer, schema validation for structured output, and no path to `eval`, shell, SQL strings, file paths, or redirects. `ai-features.md AI-06, AI-08, frameworks.md INPUT-15; Standard`
- Model output triggers no remote image load or link unfurl to a host off the allowlist, and pages that show it keep `img-src` and `connect-src` tight. `ai-features.md AI-07; Research`
- System prompts hold no secrets, internal endpoints, other users' data, or authorization rules. `ai-features.md AI-09; Standard`
- RAG and vector queries return only what the caller may read per AUTHZ-02, enforced inside the database under RLS or by a filter the server derives. An index holds a passage only if everyone who may retrieve it may read every column in it, per AUTHZ-05; a private field stays out of a shared index. Embeddings and caches follow their source's deletion and access changes, response caches use the identity key and org-switch test in API-05, and shared indexes ingest only trusted, attributed content. `ai-features.md AI-10, AI-11, AI-12, web-and-api.md API-05, AUTHZ-05; Standard`
- Every model endpoint requires auth and has per-user rate limits, token or cost quotas, input and output caps, and a provider-side hard budget with alerts. Agent runs cap steps, tool calls, time, and cost. `ai-features.md AI-13, AI-14, frameworks.md API-18; Standard`
- AI logs record metadata by default, and only metadata for a prompt or completion that holds private user data. Any other retained debugging output needs a stated purpose, short retention, and operator-only access, and follows API-08. Record provider data settings per key, and disclose AI processing in the privacy notice. `ai-features.md AI-15, AI-16, web-and-api.md API-08; Standard`
- AI output shown to other users carries a label, cites its sources when it states facts, and passes the same moderation path as user content. `ai-features.md AI-17, AI-18; Standard`
- Pin model IDs. Each feature has an outcome-based regression suite of injection, exfiltration, tool-abuse, and cross-user cases that runs when prompts, models, tools, or retrieval change, and a kill switch that needs no deploy. `ai-features.md AI-19, AI-20, AI-21; Practitioner`

## Testing and probes

- Each product keeps an authorization matrix test (two members in tenant A, one member in tenant B, one privileged role, anonymous) that runs locally against every route handler, server action, exposed table, RPC, and bucket, with the expected result in each cell taken from AUTHZ-02. `red-team-methods.md PROBE-05; Standard`
- RLS tests run as `anon` and `authenticated`, never as a superuser, and an anon-key sweep of every exposed table and RPC fails on any private row. `red-team-methods.md PROBE-06, PROBE-07; Practitioner`
- Probes cover mass assignment, missing, expired, and foreign-instance tokens, and forged and stale webhooks. A mass-assignment probe passes when the privileged field stays unchanged, whether the app rejects the request or ignores the field. The app must refuse each token and webhook probe with no side effect, and acknowledge a replay of a completed webhook delivery with a 2xx and no repeated side effect. `red-team-methods.md PROBE-08, PROBE-10, PROBE-17; Standard`
- A server-action replay with another user's session expects denial for a resource ID outside that user's permitted scope under AUTHZ-02, and success for a shared resource that user may edit. `red-team-methods.md PROBE-09; Standard`
- CI runs the dependency audit, semgrep with the shared stack rules, zizmor, and the RLS-coverage query. `red-team-methods.md PROBE-19, PROBE-20, PROBE-21; Practitioner`
- The operator approves the probe list for every run, local or preview, before any probe. Probes run on a local stack by default. A preview probe also needs a recorded isolation check (its own Supabase project or branch, test Clerk keys, a sentinel row) before it starts. Production is never probed. `red-team-methods.md PROBE-01; Standard`
- No DoS, load, brute-force, full active scan, or intrusive template runs outside local, and no probe touches a third-party service. Tools that send data to third parties by default, such as live secret verification and public OAST servers, never run in that mode. `red-team-methods.md PROBE-02, PROBE-14; Standard`
- Each probe session leaves an evidence record and a cleanup log, test data carries a fixed prefix, and probes reach protected previews through the bypass header read from env. `red-team-methods.md PROBE-03, PROBE-04; Practitioner`

## Severity

Use the canonical P0 to P3 labels from the Severity Classes block in `ai-engineering/root/AGENTS.md`. The auth standard refines them for authentication and authorization failures.
