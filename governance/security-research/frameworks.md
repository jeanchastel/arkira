# Security research: frameworks

Evidence for the rules in [security-baseline.md](../../security/security-baseline.md) and [auth-standard.md](../../security/auth-standard.md). This file is reference only.

Check IDs are drafts until a standard cites them. A claim marked [unverified] never becomes a rule. Each family (AUTHN, AUTHZ, RLS, INPUT, API, HEADER, SECRET, SUPPLY, PROBE, AI) has one number sequence across the six files in this folder. Patch floors, CVE IDs, versions, vendor limits, and time windows live only in these files; recheck them at the source before you rely on them. Access decisions follow web-and-api.md AUTHZ-02. This file's AUTHZ, INPUT, and API checks were renumbered from the source report to avoid collisions: old AUTHZ plus 8, old INPUT plus 9, old API plus 10.

Researched 2026-12-07. Scope: web apps on Next.js App Router (route handlers, server actions, middleware or `proxy.ts`), Clerk auth, Supabase Postgres with RLS, Vercel hosting, GitHub Actions CI. One operator; AI agents write most code.

## Summary

- OWASP ASVS 5.0.0 (released 2025-05-30) is the best single requirement catalogue: 17 chapters, about 350 requirements. OWASP says most applications should target Level 2. This is the edition the baseline maps to.
- OWASP Top 10:2025 keeps Broken Access Control at A01, now including SSRF, and adds A03 Software Supply Chain Failures and A10 Mishandling of Exceptional Conditions.
- CWE Top 25 (2025) ranks Missing Authorization (CWE-862) fourth; five of the 25 are authorization or access control weaknesses.
- For this stack the highest-yield review target is authorization at every server entry point, including direct PostgREST access with the anon key. Middleware is not an authorization boundary (CVE-2025-29927).
- OWASP API Security Top 10 2023 and the LLM Top 10 2025 each map to code review checks. NIST SSDF SP 800-218 v1.1 is the process frame; the v1.2 draft is not final.
- Threat modeling: the Four Question Frame with STRIDE as a prompt list, scaled to the feature.

## Grading key

Standard = OWASP, NIST, CWE, SLSA, or a formal standard. Research = peer-reviewed or rigorous study. Industry framework = vendor-neutral industry guide. Practitioner = vendor docs, blogs. [unverified] = not checked against the primary source in this pass.

## Sources

| Source | URL | Date | Grade |
|---|---|---|---|
| OWASP ASVS 5.0.0 | <https://github.com/OWASP/ASVS/tree/master/5.0/en> | 2025-05-30 | Standard |
| ASVS 5.0 "What is the ASVS" (levels) | <https://github.com/OWASP/ASVS/blob/master/5.0/en/0x03-What-is-the-ASVS.md> | 2025-05 | Standard |
| ASVS 5.0 V8 Authorization | <https://github.com/OWASP/ASVS/blob/master/5.0/en/0x17-V8-Authorization.md> | 2025-05 | Standard |
| OWASP Top 10:2025 | <https://top10.owasp.org/2025/0x00_2025-Introduction> | RC 2025-11; final status vs. preview write-up disputed by press [unverified exact final date] | Standard |
| OWASP API Security Top 10 2023 | <https://owasp.org/API-Security/editions/2023/en/0x11-t10/> | 2023-06 | Standard |
| OWASP Top 10 for LLM Applications 2025 | <https://genai.owasp.org/resource/owasp-top-10-for-llm-applications-2025/> | 2024-11-17 | Standard |
| CWE Top 25 Most Dangerous Software Weaknesses 2025 | <https://cwe.mitre.org/top25/archive/2025/2025_cwe_top25.html> | 2025-12 (page updated 2025-12-15) | Standard |
| NIST SP 800-218 SSDF v1.1 | <https://csrc.nist.gov/pubs/sp/800/218/final> | 2022-02 | Standard |
| NIST SP 800-218r1 ipd (SSDF v1.2 draft) | <https://csrc.nist.gov/pubs/sp/800/218/r1/ipd> | 2025-12-17, comments closed 2026-01-30; final not confirmed | Standard (draft) |
| Threat Modeling Manifesto | <https://www.threatmodelingmanifesto.org/> | 2020-11 [unverified date] | Industry framework |
| OWASP Threat Modeling Cheat Sheet | <https://cheatsheetseries.owasp.org/cheatsheets/Threat_Modeling_Cheat_Sheet.html> | Living | Standard |
| Shostack, Four Question Frame | <https://github.com/adamshostack/4QuestionFrame> | 2019+ [unverified date] | Practitioner |
| Shevchenko et al., Threat Modeling: A Summary of Available Methods (CMU SEI) | <https://insights.sei.cmu.edu/library/threat-modeling-a-summary-of-available-methods/> | 2018-07 [unverified] | Research |
| Schneier, Attack Trees | <https://www.schneier.com/academic/archives/1999/12/attack_trees.html> | 1999-12 | Research |
| Next.js, How to think about data security | <https://nextjs.org/docs/app/guides/data-security> | Updated 2026-11-11 | Practitioner |
| CVE-2025-29927 Next.js middleware bypass (NVD) | <https://nvd.nist.gov/vuln/detail/CVE-2025-29927> | 2025-03-21 | Standard |
| Supabase, Clerk third-party auth | <https://supabase.com/docs/guides/auth/third-party/clerk> | Living | Practitioner |

## Findings

ASVS 5.0.

- Levels: L1 holds about 20% of requirements, L2 about 70% cumulative, L3 the rest. "Most applications should be striving to achieve" L2, and each organization picks its level from its own risk analysis. Standard.
- V8 Authorization matters most here: 8.2.1 function-level, 8.2.2 data-specific (IDOR, BOLA), 8.2.3 field-level (BOPLA), 8.3.1 enforce at a trusted service layer, 8.4.1 cross-tenant controls. Then V4 API, V2 Validation, V1 Encoding, V13 Configuration, and V16 Logging. V6, V7, V9, and V10 are mostly delegated to Clerk. Standard.
- Social apps need field-level access (8.1.2, 8.2.3) because profile and post visibility rules are field-level. Most V8 L3 items assume adaptive controls a solo operator will not run. Standard.

Top 10:2025.

- An awareness list, not a test standard; OWASP points to ASVS for verification. A10 covers fail-open catch blocks, such as an auth check whose `catch` continues. Standard.

API Security Top 10 2023.

- Server actions are public POST endpoints, and PostgREST exposes every table in exposed schemas to anyone with the anon key. Both are APIs. API1, API3, API4, API5, API7, API9, and API10 each map to a check. Standard.

LLM Top 10 2025.

- Applies twice: to LLM features in the product (LLM01, LLM05, LLM06, LLM10) and to the agents that write the code (LLM03 hallucinated packages, LLM06 agents with deploy or database credentials). Standard.

CWE Top 25 (2025).

- Seven entries are memory-safety bugs that do not apply to TypeScript app code. The other 18 do. CWE IDs serve as finding tags. Standard.

NIST SSDF.

- Four practice groups: PO, PS, PW, RV. Practices that map here: PO.1 and PO.3 requirements and toolchain, PS.1 and PS.2 code protection and release integrity, PW.1 design, PW.4 reuse, PW.7 and PW.8 review and test, RV.1 to RV.3 vulnerability response. A checklist for the harness and CI, not for code review. Standard.

Threat modeling.

- Four Question Frame: what are we building, what could go wrong, what will we do about it, did we do a good enough job. STRIDE is a prompt list for the second question. Attack trees suit one high-value asset. Industry framework.
- Manifesto: "Threat modeling should fit an organization's development practices and proceed in iterations of manageable scope." Industry framework.
- No study quantifies threat-modeling effort for solo teams. The recommendation: none for copy, styling, or client-only UI; a short note for any feature that crosses a trust boundary; one data-flow diagram and one attack tree per product. Practitioner (recommendation).

Stack facts the frameworks do not state.

- Next.js says to verify authentication and authorization inside each server action, and not to rely on closure encryption alone. Practitioner.
- CVE-2025-29927 (2025-03-21) let callers skip middleware on self-hosted Next.js 14.x before 14.2.25 and 15.x before 15.2.3. The lesson is structural: middleware is not the authorization layer. Standard (NVD).
- The Supabase anon key is public by design, so RLS is the real boundary for exposed tables. Practitioner.

## Checks

- AUTHZ-09: Every server action and route handler that touches user data checks authorization inside its own body; a page-level check does not cover its actions.
- AUTHZ-10: Every query by a client-supplied ID scopes per AUTHZ-02, in the predicate or by RLS.
- AUTHZ-11: Writes accept an explicit field allowlist.
- AUTHZ-12: Reads return DTOs, and hidden columns are protected per AUTHZ-05.
- AUTHZ-13: Authorization never depends on middleware or `proxy.ts` alone.
- AUTHZ-14: Every table in an exposed schema has RLS and at least one policy keyed on token claims, never a client-supplied column.
- AUTHZ-15: Service-role clients live only in `server-only` modules, each with a comment stating why it bypasses RLS.
- AUTHZ-16: Multi-tenant tables carry a tenant column, and policies apply AUTHZ-02.
- AUTHZ-17: Tools exposed to an in-product LLM run with the end user's permissions and RLS.
- AUTHZ-18: A spec that adds an entry point, table, role, or integration holds a threat note: boundaries, STRIDE letters, covering check IDs.
- AUTHZ-19: Each product keeps one data-flow diagram and one attack tree for cross-user or cross-tenant access, reviewed on architecture change.
- INPUT-10: Every server action, route handler, and `[param]` segment validates input with a schema.
- INPUT-11: No string-built SQL.
- INPUT-12: No `catch` in an auth, authorization, or payment path lets the request continue.
- INPUT-13: RPC functions are `SECURITY INVOKER` unless a comment justifies definer, and definer functions set `search_path` and check the caller.
- INPUT-14: Server fetches of user-supplied URLs use a host allowlist or a resolver check against private ranges, and re-check redirects.
- INPUT-15: LLM output is treated as untrusted input before render, SQL, shell, `eval`, or fetch.
- INPUT-16: No raw HTML render of user content without a maintained sanitizer.
- INPUT-17: Uploads check type by content, cap size, use private storage, and never use the client filename as a path.
- INPUT-18: No `eval`, `new Function`, `child_process` with user data, or dynamic `import()` of a user path.
- API-11: No wildcard CORS on handlers that read cookies or the Clerk session.
- API-12: Every list endpoint and action enforces a maximum page size and a server default.
- API-13: Expensive or abusable actions have per-user and per-IP rate limits.
- API-14: Admin and moderator functions check role on the server, never from a request field; destructive org operations follow AUTHN-11.
- API-15: The repo keeps a generated inventory of route handlers, server actions, exposed schemas, and RPC functions, and a new entry triggers authorization review.
- API-16: Third-party API and webhook responses are schema-validated, with timeouts and size limits.
- API-17: Webhook handlers verify the provider signature on the raw body and reject stale timestamps before any side effect.
- API-18: Every LLM call has a per-user quota, a max token setting, and a timeout.
- API-19: Before merge, each agent-added dependency is checked for existence, history, and intended name.
- API-20: Cookie-authenticated handlers that mutate state reject `GET` and check `Origin`.
- API-21: CI pins third-party actions to full SHAs and sets least-privilege `permissions`.
- API-22: The repo commits the lockfile and CI installs frozen.

## Unverified

- The exact date the Top 10:2025 write-up left preview.
- ASVS requirement IDs outside V8, including the V4 and V13 IDs behind API-11 and AUTHZ-15.
- LLM Top 10 2025 names LLM02 to LLM09 (from general knowledge), and a reported 2026 revision with a different order.
- The Supabase splinter lint name behind INPUT-13.
- Dates of the Threat Modeling Manifesto and the Four Question Frame, and the SEI summary's rating of heavier methods.
- No rigorous study on threat-modeling return for teams of one to three people.

## Do not use as a rule

- "Comply with the OWASP Top 10." It is an awareness list.
- "Achieve ASVS Level 3." Most L3 items assume adaptive controls and a security team.
- "Middleware protects the route." Refuted by CVE-2025-29927 and the Next.js guide.
- "Server action IDs are unguessable, so actions are private." Next.js says to treat them as reachable.
- "RLS enabled means safe." A table with RLS and a `using (true)` policy is public.
- CWE rank order as a priority list for TypeScript code.
- A fixed threat-modeling time budget presented as evidence. It is a recommendation.
- LLM Top 10 rank order from the reported 2026 revision until someone checks it.
- SSDF v1.2 practice IDs (PO.6, PW.10) as requirements until NIST publishes the final.
