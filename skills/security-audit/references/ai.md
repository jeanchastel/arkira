# AI feature checks

Run in step 3 only when the product has an LLM feature: a model call, an agent, tools a model can call, or a retrieval index. Otherwise mark every line `not run: no AI feature`. Paths are relative to the harness root (see `../SKILL.md`). Each line is one check: ID, what to check, and the `security/security-baseline.md` section (AI features) that holds the rule. Where the baseline tags one rule with two IDs, the line names both and scores once.

Inventory each AI feature first: its model calls, the content that enters each context (whose, and how trusted), its tools and what each can change, its indexes and what each holds, and every channel its output reaches (render, link, image, email, another user). Judge every retrieval and tool access per AUTHZ-02, and every indexed or returned field per AUTHZ-05, as `authz-rls.md` describes.

## Design and isolation
- AI-01, AI-05: each feature records the trifecta check (untrusted content, private data, an outbound channel in one context), and where all three meet the design removes one; untrusted third-party content reaches only calls with no write tools and no private data, unless the pattern the rule names isolates it (AI features).
- AI-09: system prompts hold no secrets, internal endpoints, other users' data, or authorization rules (AI features).

## Tools and retrieval
- AI-02, AUTHZ-17: tools and retrieval run as the end user with RLS on; no AI path uses the service-role or secret key (AI features).
- AI-03: each tool takes narrow, schema-validated parameters, the server re-checks auth and access per AUTHZ-02 on every call, and no tool runs general SQL, shell, or arbitrary URL fetches (AI features).
- AI-04: consequential tool actions (send, post, pay, delete, share, change permissions) need user confirmation in app-rendered UI that shows the real parameters (AI features).
- AI-10: retrieval returns only what the caller may read per AUTHZ-02, enforced in the database under RLS or by a filter the server derives, never one taken from the client or the model. An index holds a passage only if everyone who may retrieve it may read every column in it, per AUTHZ-05; a retrieval filter on user alone or tenant alone fails where AUTHZ-02 reads both (AI features).
- AI-11: embeddings and caches follow their source's deletion and access changes, and response caches use the API-05 key and its org-switch test (AI features).
- AI-12: shared indexes ingest only trusted, attributed content; user content goes to per-user or per-tenant indexes (AI features).

## Output
- AI-06, AI-08, INPUT-15: treat model output as untrusted input: no raw HTML, an allowlist sanitizer, schema validation for structured output, and no path to `eval`, shell, SQL strings, file paths, or redirects (AI features).
- AI-07: model output triggers no remote image load or link unfurl to a host off the allowlist, and pages that show it keep `img-src` and `connect-src` tight (AI features).
- AI-17, AI-18: AI output shown to other users carries a label, cites sources when it states facts, and passes the same moderation path as user content (AI features).

## Cost and abuse
- AI-13, API-18: every model endpoint requires auth and has per-user rate limits, token or cost quotas, input and output caps, and a provider-side hard budget with alerts (AI features).
- AI-14: agent runs cap steps, tool calls, time, and cost (AI features).

## Logging and data
- AI-15: AI logs record metadata by default, and only metadata for a prompt or completion that holds private user data. Any other retained debugging output has a stated purpose, short retention, operator-only access, and meets API-08. Full prompt logging after redacting only secrets or contact data fails (AI features).
- AI-16: the product records provider data settings per key, and the privacy notice discloses AI processing (AI features).

## Operations
- AI-19: production pins model IDs, and a model change runs the feature's eval suite (AI features).
- AI-20: each feature has an outcome-based regression suite of injection, exfiltration, tool-abuse, and cross-user cases that runs when prompts, models, tools, or retrieval change (AI features).
- AI-21: each feature has a kill switch that needs no deploy (AI features).
