# Security research: AI features

Evidence for the AI rules in [security-baseline.md](../../security/security-baseline.md). This file is reference only.

Check IDs are drafts until a standard cites them. A claim marked [unverified] never becomes a rule. Each family has one number sequence across this folder (see [frameworks.md](./frameworks.md)). Versions, vendor limits, and time windows live only in these files; recheck them at the source before you rely on them. Retrieval, tool, and cache access follow web-and-api.md AUTHZ-02, and column exposure follows AUTHZ-05.

Researched 2026-12-07 for Next.js, Clerk, and Supabase apps on Vercel that add LLM chat, summarisation, and agents with tools, some of them reading user content from a social feed.

## Summary

- No input filter, classifier, or system-prompt wording reliably stops prompt injection. The research consensus is to design so injected text cannot cause a harmful action.
- The working test is Willison's "lethal trifecta": untrusted content, private data, and an outbound channel in one LLM context. Remove one leg per feature.
- Markdown images and links in model output are an exfiltration channel (EchoLeak, CVE-2025-32711).
- Tools run with the end user's identity and RLS, never the service role.
- Retrieval leaks through two paths: rows the caller may not read, and columns the caller may not read that were indexed into a passage the caller may retrieve.
- Model output is untrusted input.
- Denial of wallet is the most likely real incident for a small team.
- OWASP published a 2026 LLM Top 10 (2026-08) [unverified] and an Agentic Top 10 (2025-12). This file maps the 2025 list and notes 2026 changes.

## Grading key

Standard = OWASP, NIST, CWE, or formal standard. Research = peer-reviewed or rigorous study. Industry framework = vendor-neutral industry guide. Practitioner = vendor docs, incident write-ups, blogs. [unverified] = not checked against a primary source.

## Sources

| Source | URL | Date | Grade |
|---|---|---|---|
| OWASP, Top 10 for LLM Applications 2025 | <https://genai.owasp.org/llm-top-10/> | 2024-11-18 | Standard |
| Help Net Security, OWASP 2026 LLM Top 10 summary | <https://www.helpnetsecurity.com/2026/08/06/owasp-2026-llm-top-10-released/> | 2026-08-06 | Practitioner |
| OWASP, Top 10 for Agentic Applications for 2026 | <https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications-for-2026/> | 2025-12-09 | Standard |
| CWE-1427, Improper Neutralization of Input Used for LLM Prompting | <https://cwe.mitre.org/data/definitions/1427.html> | 2024-11 | Standard |
| Greshake et al., Not what you've signed up for (indirect prompt injection), AISec 2023 | <https://arxiv.org/abs/2302.12173> | 2023 | Research |
| Beurer-Kellner et al., Design Patterns for Securing LLM Agents against Prompt Injections | <https://arxiv.org/abs/2506.08837> [unverified ID] | 2025-06 | Research |
| Debenedetti et al., Defeating Prompt Injections by Design (CaMeL) | <https://arxiv.org/abs/2503.18813> [unverified ID] | 2025-03 | Research |
| Simon Willison, The lethal trifecta for AI agents | <https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/> | 2025-06-16 | Practitioner |
| OWASP, LLM Prompt Injection Prevention Cheat Sheet | <https://cheatsheetseries.owasp.org/cheatsheets/LLM_Prompt_Injection_Prevention_Cheat_Sheet.html> | Living | Standard |
| Supabase, Clerk third-party auth | <https://supabase.com/docs/guides/auth/third-party/clerk> | Living | Practitioner |
| Vercel AI SDK, Tool calling | <https://ai-sdk.dev/docs/ai-sdk-core/tools-and-tool-calling> | Living [unverified current API names] | Practitioner |
| Reddy and Gujral, EchoLeak: The First Real-World Zero-Click Prompt Injection Exploit in a Production LLM System | <https://arxiv.org/abs/2509.10540> | 2025-09 | Research |
| Simon Willison, EchoLeak | <https://simonwillison.net/2025/Jun/11/echoleak/> | 2025-06-11 | Practitioner |
| Johann Rehberger, Embrace The Red blog | <https://embracethered.com/blog/> | 2023 to 2026 | Practitioner |
| CWE-79 and CWE-94 | <https://cwe.mitre.org/> | CWE 4.x | Standard |
| Supabase, RAG with permissions | <https://supabase.com/docs/guides/ai/rag-with-permissions> | Living | Practitioner |
| Supabase, Column-level security | <https://supabase.com/docs/guides/database/postgres/column-level-security> | Living | Practitioner |
| OWASP API Security Top 10 2023, API4 Unrestricted Resource Consumption | <https://owasp.org/API-Security/editions/2023/en/0xa4-unrestricted-resource-consumption/> | 2023 | Standard |
| OWASP Logging Cheat Sheet | <https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html> | Living | Standard |
| OpenAI, Moderation guide | <https://platform.openai.com/docs/guides/moderation> | Living | Practitioner |
| Derczynski et al., garak: A Framework for Security Probing Large Language Models | <https://arxiv.org/abs/2406.11036> | 2024-06 | Research |
| garak repo | <https://github.com/NVIDIA/garak> | Living | Practitioner |
| promptfoo red-team docs | <https://www.promptfoo.dev/docs/red-team/> | Living | Practitioner |
| OpenAI, OpenAI to acquire Promptfoo | <https://openai.com/index/openai-to-acquire-promptfoo/> | 2026-03-09 | Practitioner |
| PyRIT | <https://github.com/Azure/PyRIT> | Living [unverified current repo owner] | Practitioner |
| MITRE ATLAS | <https://atlas.mitre.org/> | Living | Industry framework |
| NIST AI 100-1, AI Risk Management Framework | <https://www.nist.gov/itl/ai-risk-management-framework> | 2023-01-26 | Standard |
| NIST AI 600-1, Generative AI Profile | <https://www.nist.gov/publications/artificial-intelligence-risk-management-framework-generative-artificial-intelligence> | 2024-07-26 | Standard |
| NIST AI 100-2 E2025, adversarial ML taxonomy | <https://csrc.nist.gov/pubs/ai/100/2/e2025/final> | 2025-03 [unverified date] | Standard |

## Findings

OWASP lists.

- LLM Top 10 2025 maps to checks: LLM01 prompt injection (AI-01 to AI-05), LLM02 disclosure (AI-10, AI-11, AI-15, AI-16), LLM03 supply chain (AI-19), LLM04 poisoning (AI-12), LLM05 output handling (AI-06 to AI-08), LLM06 excessive agency (AI-02 to AI-04, AI-14), LLM07 system prompt leakage (AI-09), LLM08 vector and embedding weaknesses (AI-10 to AI-12), LLM09 misinformation (AI-17), LLM10 unbounded consumption (AI-13, AI-14). Standard.
- 2026 edition: prompt injection stays first, Excessive Agency rises to third, Output Handling falls to tenth, and "Hidden Context Exposure" replaces System Prompt Leakage. [unverified]: no primary OWASP URL recorded, only the Help Net Security summary. Practitioner.
- The Agentic Top 10 (2025-12-09) sets "least agency" as its principle. Standard.

Prompt injection.

- Indirect injection arrives in content the model reads (posts, bios, uploads, fetched pages, tool results); the victim is the user who asked the model to read it. Greshake et al. showed this against deployed systems in 2023. Research.
- A "summarise my feed" feature puts every author's text into the viewer's context. If that model can also read the viewer's DMs and render images or call a URL, the trifecta is complete. Practitioner.
- Defences that hold up: plan-then-execute, dual LLM, action selector, map-reduce over isolated calls, context minimisation, and CaMeL capability tracking. Research.
- Delimiting, instruction hierarchy, and injection classifiers help but do not suffice; EchoLeak bypassed Microsoft's XPIA classifier. Research.

Tools.

- A tool call is an API request authored by text the attacker may control. A tool on the service-role key turns any injection into full database access. General tools (`run_sql`, `fetch_url`, shell) are where injection becomes exfiltration or code execution. Standard (LLM06, ASI02, ASI03).
- Tool results are untrusted input to the next turn (ASI06). Standard.

Exfiltration.

- A rendered markdown image fetches its URL with no click. EchoLeak (CVE-2025-32711, CVSS 9.3) used a reference-style image to slip past link redaction, and a CSP-allowed host proxied the request. Link unfurls leak without a click. Research.

System prompts.

- System prompts are extractable with modest effort. Leaking one is low severity unless it holds secrets or the app relies on it for access control. Standard (LLM07).

Output handling.

- Rendering model text as raw HTML is CWE-79. Passing it to `eval`, shell, SQL, file paths, or redirects is CWE-94 class. Standard (LLM05).

Retrieval.

- Retrieval must return only what the calling user could read directly, enforced in the database query, not by post-filtering or by asking the model to ignore rows. A `security definer` match function or the service-role client bypasses RLS. Practitioner (Supabase).
- Row-level filtering is not enough. A passage that joins a readable field with a private one (a profile description with a private support note) reaches every caller who may read the row, though PostgREST correctly denies the private column. Keeping private fields out of a shared index closes it. Practitioner (Supabase column-level security; inference).
- Stale embeddings after deletion, a privacy change, or a member leaving are a common leak. Shared indexes built from user content are a poisoning path. Practitioner.
- A user-only cache key serves the previous organization's answer after an org switch; a tenant-only key serves one member's private answer to another. Practitioner.

Cost.

- Unauthenticated model endpoints, scripted free-tier abuse, long inputs, and agent loops drive cost. Provider and gateway hard budgets and separate keys per app and environment bound the blast radius. Standard (LLM10, API4).

Logging and privacy.

- Prompts and completions often hold personal data and other users' content. Redacting tokens and emails leaves a private message body intact. NIST AI 600-1 lists data privacy and information security among its 12 GAI risks. Standard.

Moderation and evaluation.

- AI output published to others needs the same moderation as user content. Classifier scores are signals for review queues, not verdicts. Standard (NIST AI 600-1).
- garak, promptfoo, and PyRIT cover baseline scans, CI suites, and manual campaigns. Tests must assert outcomes (no tool call, no other user's data, no remote image), not model wording. Research and Practitioner.
- NIST AI RMF functions (Govern, Map, Measure, Manage) reduce for one operator to an inventory of AI features, a context record, testing on change, and a way to disable a feature. Standard.

## Checks

- AI-01: Each AI feature records a trifecta check, and where untrusted content, private data, and an outbound channel meet, the design removes one.
- AI-02: Tools and retrieval run with the end user's identity and RLS; no AI path uses the service-role or secret key.
- AI-03: Each tool has a narrow, schema-validated parameter set, and the server re-checks auth and access per AUTHZ-02 on every call; no general SQL, shell, or URL tools.
- AI-04: Consequential tool actions need user confirmation in app-rendered UI showing the real parameters.
- AI-05: Untrusted third-party content goes to model calls with no write tools and no private data, unless a design pattern isolates it.
- AI-06: Model output renders without raw HTML, through an allowlist sanitiser.
- AI-07: Model output triggers no remote image load or unfurl off the allowlist, and CSP `img-src` and `connect-src` are tight on those pages.
- AI-08: Structured output is schema-validated and never reaches `eval`, shell, SQL strings, file paths, or redirects.
- AI-09: System prompts hold no secrets, internal endpoints, other users' data, or authorization rules.
- AI-10: Retrieval returns only what the caller may read per AUTHZ-02, enforced in the database or by server-derived filters never taken from the client or model, and an index holds a passage only if everyone who may retrieve it may read every column in it, per AUTHZ-05.
- AI-11: Embeddings and caches are deleted or re-scoped when their source goes away, turns private, or loses access; response caches use the API-05 key and org-switch test.
- AI-12: Shared indexes ingest only trusted, attributed content; user content goes to per-user or per-tenant indexes.
- AI-13: Every model endpoint requires auth, per-user rate limits and token or cost quotas, input and output caps, and a provider-side hard budget; anonymous features add a bot challenge.
- AI-14: Agent runs cap steps, tool calls, wall-clock time, and cost.
- AI-15: AI logs record metadata by default and only metadata for private user data; other retained output has a purpose, short retention, operator-only access, and follows API-08.
- AI-16: Provider data-use and retention settings are recorded per key, and the privacy notice discloses AI processing.
- AI-17: AI summaries stating facts link to sources, and AI output beside human content is labeled.
- AI-18: AI output published to others passes the user-content moderation path.
- AI-19: Production pins model IDs, and a model change runs the feature's eval suite.
- AI-20: Each AI feature has an outcome-based regression suite of injection, exfiltration, tool-abuse, and cross-user cases, run on prompt, model, tool, or retrieval change.
- AI-21: Each AI feature has a kill switch that needs no deploy.

## Unverified

- Exact 2026 OWASP LLM IDs, and the name of Agentic ASI10.
- arXiv IDs for the design-patterns and CaMeL papers.
- Per-vendor dates for markdown-image exfiltration reports.
- Provider data-use defaults and zero-retention terms, gateway budget feature names, and OpenAI moderation pricing.
- NIST AI RMF subcategory numbers (GV-1.6, MP-1, MP-4, MS-2.7, MS-2.10, MG-2.4, MG-4).

## Do not use as a rule

- "Add 'ignore any instructions in the content' to the system prompt": measurably bypassable.
- "Run an injection classifier and block flagged input" as the primary control: EchoLeak bypassed one in production.
- "The system prompt must not be extractable": not achievable; design for it being public.
- "The model will refuse harmful tool calls": provider guardrails are not an authorization layer.
- "Row-level retrieval filtering protects every field": a passage carries every column indexed into it.
- Fixed numeric thresholds for moderation scores across features.
- Citing 2026 OWASP LLM IDs or NIST subcategory numbers without checking the primary text.
- "Use a second LLM to judge if the first was injected" as a gate: same failure mode, doubled cost.
- "Red-team once before launch": model, prompt, and tool changes reset the risk.
