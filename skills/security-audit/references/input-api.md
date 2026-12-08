# Input, API, and header checks

Run in step 3. Paths are relative to the harness root (see `../SKILL.md`). Each line is one check: ID, what to check, and the `security/security-baseline.md` section that holds the rule. Where the baseline tags one rule with two IDs, the line names both and scores once. Any access question inside these checks (who may fetch, upload, or read a cached result) is judged per AUTHZ-02 and AUTHZ-05 in `authz-rls.md`, not here.

## Input and output (INPUT)
- INPUT-01, INPUT-10: every action and handler validates input with a schema at the boundary, including route params, `searchParams`, headers, and `FormData` (Input and output).
- INPUT-02, INPUT-11: no string-built SQL. Raw queries bind parameters, plpgsql dynamic SQL quotes identifiers and literals, and PostgREST filter strings never interpolate unescaped input (Input and output).
- INPUT-03, INPUT-16: raw HTML from users or models renders only through a maintained sanitizer with a review comment at each use; no `rehype-raw` without `rehype-sanitize` (Input and output).
- INPUT-04, INPUT-05: user-supplied link and media URLs pass a scheme allowlist, and inline JSON in a `<script>` tag uses an escaper that handles a closing script tag (Input and output).
- INPUT-06, INPUT-07, INPUT-14: server fetches of user-influenced URLs go through one SSRF-safe helper as the section describes, and `images.remotePatterns` lists exact hosts (Input and output).
- INPUT-08, INPUT-17: uploads check magic bytes against an allowlist and a size cap on the server (trusting the uploader's MIME type or extension fails), never use the client filename as a path, go to a private bucket whose policies follow AUTHZ-02, and load from a non-app origin (Input and output).
- INPUT-09: signed download URLs are short-lived; signed upload URLs follow an authorization check and use a path the server chooses (Input and output).
- INPUT-12: a `catch` in an auth, authorization, or payment path never lets the request continue (Server entry points and authorization).
- INPUT-18: no `eval`, `new Function`, `child_process` with user data, or dynamic `import()` of a user-controlled path (Input and output).

## API, CSRF, CORS, and abuse limits (API)
- API-01, API-20: cookie-authenticated handlers that change state check `Origin` or `Sec-Fetch-Site` and require JSON; nothing changes state on GET (API, CSRF, CORS, and abuse limits).
- API-02: `serverActions.allowedOrigins` is unset or lists exact hosts, and never holds `'null'` (API, CSRF, CORS, and abuse limits).
- API-03, API-11: CORS uses a fixed origin allowlist; no handler that reads cookies or the Clerk session reflects `Origin` with credentials or sends a wildcard (API, CSRF, CORS, and abuse limits).
- API-04, API-13: per-user or per-org limits guard the paths the section lists, whatever the vendor plan provides; a platform rule covers IP floods (API, CSRF, CORS, and abuse limits).
- API-12: every list endpoint and action enforces a maximum page size and a server default (API, CSRF, CORS, and abuse limits).
- API-15: the repo keeps a generated inventory of route handlers, server actions, exposed schemas, and RPC functions, and a new entry triggers authorization review (Server entry points and authorization).
- API-16: third-party API responses are schema-validated, with timeouts and size limits (API, CSRF, CORS, and abuse limits).

## Caching
- API-05: cached functions that return user or org data key on every identity dimension AUTHZ-02 reads for the result, or use a private cache. A key on user alone or on tenant alone fails when the result depends on both. A test calls them as two users and as one user who switches orgs (Caching).
- API-06: responses that carry `Set-Cookie` or user data are private and not stored, and the build output shows authenticated routes as dynamic (Caching).

## Errors and logging
- API-07: client-facing errors are generic; no database detail or hint, stack trace, or SQL reaches the client (Errors and logging).
- API-08: logs and error reports exclude tokens, cookies, auth headers, keys, signed URLs, and private user data, including message bodies, profile fields, and request bodies with personal data. Database errors log only the allowlisted fields the section names; logging a raw database error object, its message, or its details fails. Auth and authorization failures, rate-limit hits, webhook verification failures, and admin actions are logged with user and resource IDs (Errors and logging).

## Headers (HEADER)
- HEADER-01: production sends the CSP the section describes, with a nonce or SRI scripts for apps with user content, and `'unsafe-eval'` only in development (Headers).
- HEADER-02: production sends HSTS with the settings HEADER-02 holds, plus the other headers the section lists, and no `X-Powered-By` (Headers).
- HEADER-03: a new or changed CSP ran in Report-Only with a reporting endpoint before enforcement (Headers).
