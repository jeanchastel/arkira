# Authorization and RLS checks

Run first in step 3, on every entry point in the inventory. Paths are relative to the harness root (see `../SKILL.md`). Each line is one check: ID, what to check, and the section that holds the rule, in `security/security-baseline.md` (baseline) or `security/auth-standard.md` (auth). Where the baseline tags one rule with two IDs, the line names both and scores once.

Judge every access decision per AUTHZ-02, every column exposure per AUTHZ-05, and every privileged column write per RLS-07. Use the access evidence rule in `method.md` section 3. Never pass or demand a generic "owner or organization" test: write down what AUTHZ-02 gives each fixture identity for that resource and compare. Severity for an access failure follows the auth standard's Failure Conditions.

## Server entry points (AUTHZ)
- AUTHZ-01, AUTHZ-09: every server action, route handler, and page that reads private data checks identity and access to the specific resource per AUTHZ-02 in its own body. A page or layout check does not cover its actions. Signed webhook handlers have no user session; score them under AUTHN-09 instead (baseline, Server entry points and authorization).
- AUTHZ-02, AUTHZ-10: every surface (table, storage object, query by a client-supplied ID, AI retrieval, cache key) gives each identity the AUTHZ-02 result. Actions take IDs, not objects, and re-read the row or rely on RLS with the user's token (baseline, The access rule).
- AUTHZ-03, API-14: admin and moderator functions check a permission on the server, never a request field, and a test proves the server refuses a member. Destructive org operations also meet AUTHN-11 (baseline, Server entry points and authorization).
- AUTHZ-04, AUTHZ-11: writes pick fields from an explicit allowlist; no request body or `FormData` is spread into a write. Privileged columns are also scored under RLS-07, since a server allowlist does not cover direct writes (baseline, Server entry points and authorization).
- AUTHZ-05, AUTHZ-12: no column the caller may not read reaches a response, prop, direct PostgREST read, retrieved passage, or cache entry, per AUTHZ-05. Responses are DTOs with named fields. A view or a `select` that omits the column does not pass while a table-level grant still lets the caller read it (baseline, The access rule).
- AUTHZ-06, AUTHZ-15: privileged database clients, secret-bearing modules, and secret environment reads live in `server-only` modules, each service-role client with a comment saying why it bypasses RLS. The browser client with the publishable key and the Clerk token passes (baseline, Server entry points and authorization).
- AUTHZ-07, AUTHZ-13: with middleware or `proxy.ts` deleted, private data stays protected (baseline, Server entry points and authorization).
- AUTHZ-18: specs for features that add an entry point, table, policy, role, upload, outbound fetch, LLM call, or integration hold a threat note (baseline, Design and threat modeling).
- AUTHZ-19: the product keeps one data-flow diagram and one attack tree for cross-user and cross-tenant reads, current with its architecture (baseline, Design and threat modeling).

## Row level security (RLS)
- RLS-01, AUTHZ-14: RLS is on for every table in every exposed schema, each with a policy keyed on token claims; the security advisor result is a dashboard question (auth, RLS on Clerk Claims).
- RLS-02: every policy names its role and its command; no `for all` policy covers user data (auth, RLS on Clerk Claims).
- RLS-03: ownership compares the Clerk user claim to a `text` owner column; no `auth.uid()` with Clerk (auth, RLS on Clerk Claims).
- RLS-04, AUTHZ-16: org-scoped tables carry a non-null organization column compared to the org claim RLS-04 names, with any older-token fallback only while those tokens exist; `storage.objects` policies read the same claims and follow AUTHZ-02 (auth, RLS on Clerk Claims; Clerk to Supabase Third-Party Auth).
- RLS-05: policy role checks read the claim RLS-05 names, and a test proves a member cannot pass an admin policy (auth, RLS on Clerk Claims).
- RLS-06: `insert` and `update` policies state a `with check` that applies AUTHZ-02 to the new row, for owner-private and shared rows alike (auth, RLS on Clerk Claims).
- RLS-07: the database protects privileged columns on insert and on update per RLS-07. Read the table-level grants as well as any column grants and triggers; a server allowlist alone fails (auth, RLS on Clerk Claims).
- RLS-08, INPUT-13: views in exposed schemas run as the invoker; definer functions sit outside exposed schemas, fix their search path, and check the caller (auth, RLS on Clerk Claims).
- RLS-09: secret keys appear only in `server-only` modules for webhooks, cron, migrations, and admin tools, each query there filters per AUTHZ-02, and request paths that act for a user use the publishable key with the Clerk token (auth, Service Role Rules).
- RLS-10: the project disables legacy `anon` and `service_role` keys before the date RLS-10 holds; a dashboard question (auth, Service Role Rules).
- RLS-11: tables gated on MFA carry the restrictive policy RLS-11 describes (auth, RLS on Clerk Claims).
- RLS-12: each RLS change ships a test as user A in org A that expects the AUTHZ-02 result for other users' owner-private rows, shared org A rows, and org B rows (auth, RLS on Clerk Claims).
