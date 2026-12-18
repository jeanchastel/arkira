# Method: inventory, threat model, code review, isolation

Run in steps 1 to 3, before the probe list. Paths are relative to the harness root (see `../SKILL.md`). These steps only read: source, migrations, policies, config, CI workflow files, and CI results already recorded. Nothing runs, starts, or sends a request until the operator approves the probe list in step 4.

## 1. Inventory the entry points

One row per entry point, each with a file path: route handlers (each method), exported server actions, pages and layouts that read private data, tables and views in exposed schemas, RPC functions, storage buckets, webhook routes, server fetches of user-influenced URLs, cached functions, AI features (model calls, tools, indexes), and CI workflows. Compare with the repo's own generated inventory under API-15. An entry point found in one source and not the other is a lead. A path missing here is a path the audit skipped. A row may record intentional public access, such as a health endpoint; it fails only when observed access differs from what AUTHZ-02 gives each identity.

## 2. Threat model

Keep it short; it orders the review, it is not a deliverable of its own.

- **Assets:** private user data, tenant data, credentials, money paths, admin powers, AI tool powers.
- **Trust boundaries:** browser to server, browser to PostgREST with the user's token, server to database with a secret key, provider to webhook, server to outbound URL, untrusted content to model, CI to secrets.
- **Per boundary:** the STRIDE letters that apply and the check IDs that cover them, as AUTHZ-18 asks of a spec.
- **Attack tree:** "read another user's or another tenant's data", with one leaf per inventoried path. Compare with the product's own diagram and tree under AUTHZ-19.
- **Identities:** the roles the product has, mapped to the fixture in `probes.md`.

## 3. Code review by family

Order by yield: `authz-rls.md` first, then `authn.md`, `input-api.md`, `secrets-supply.md`, `platform.md` (the PLAT checks), and `ai.md` only when the product has an LLM feature. Each line in those files is one check; score it pass, fail with a finding, or not run with a reason.

**The access evidence rule.** Before reading the code for a resource, write down what AUTHZ-02 gives each fixture identity for it, and what AUTHZ-05 lets each one read. Then find, for every path to that resource, the control that enforces that result on that path:

- a path through a server action or route handler: the server check at file:line, or RLS under the user's token at file:line;
- a path through the browser client or PostgREST: RLS and grants alone, at file:line, since no server code runs;
- a service-role or secret-key path: its own filter at file:line, since RLS does not apply (RLS-09).

A path with no control fails, unless its inventory row records intentional public access and AUTHZ-02 gives that result. A control that gives a different result from the one written down fails, in either direction: a working shared-row edit that the code blocks is also a finding. Judge privileged column writes per RLS-07, on insert and on update.

**Volatile values.** Patch floors, CVE IDs, windows, lifetimes, and dates live only in the research files under `governance/security-research/`. For a check that holds one, read that one check line at audit time and compare. A version passes only against the floor for its own major; a major the check does not list goes to the advisories it names. The report cites the check ID and the installed version, never the floor.

**Dashboard settings.** A setting held only in a vendor dashboard (Clerk, Supabase, Vercel, GitHub) is a question in the step 4 stop. Until answered it is `not run: dashboard setting`, never assumed on.

## 4. Isolation check

Every target, local and preview, from config and platform settings, never by sending a request. Any doubt counts as a fail. Record each result for the report. Never read a secret value (SECRET-10): do not open `.env*` files or print keys.

**Local.** In step 3, record the project the running app actually loads, across its env files in load order and any value the dev script or shell sets, from a redacted identifier only: the Supabase URL host or project ref, never a key. In the step 4 stop, with the probe list approval and no extra question, the operator confirms that every loaded Supabase key and secret belongs to that project and that no production database secret is set. The check passes only when that project is the local stack or a non-production project and the operator confirms. If the identifier and confirmation cannot establish the effective target, every probe that reaches the database is `not run: local isolation unknown`.

**Provider credentials.** This covers every planned operation that can reach an external provider (email, SMS, payments, model providers, outbound webhooks, other third-party APIs), on any target, not only probes marked *side effect*: fixture setup (creating a user can send confirmation mail), cache and AI probes (a miss can call a paid model), and any probe step. The probe list names each such operation and the provider it can reach. Its credential scope, non-production or sandbox mode, comes from a non-secret setting or the operator's confirmation in the step 4 stop, never from reading the secret. An operation whose scope is production or unknown is skipped: `not run: provider credential unconfirmed`.

**Preview.** Only when the draft probe list has a preview target:

- the preview's Supabase project ref differs from production's, or the preview reads a Supabase branch;
- Preview scope holds the Supabase URL and keys, with non-production values;
- on a Clerk product, the preview's Clerk keys are development-instance keys;
- Preview scope holds no production database, payment, or email-sending secret (SECRET-04).

Every condition that applies to the product holds, or the preview's probes move to the local stack, and only when the local check passed; otherwise they are not run. The sentinel row read that confirms isolation is itself a probe (PROBE-01 in `probes.md`): it goes first on the list and runs first after approval.

## 5. Draft the probe list

From `probes.md`, one line per probe the product needs: ID, target, identities, what it sends, and cleanup. Name every planned operation that can reach an external provider, fixture setup included, with that provider (section 4). Add every tool that will run (scanners, test suites, the local stack) and any data a tool sends off the machine, such as a dependency list to an advisory service or synthetic prompts to the product's model provider. A tool that by default verifies secrets live, calls a public OAST host, or sends telemetry runs only with that mode off; when the installed tool's help cannot confirm the mode, leave it off the list.
