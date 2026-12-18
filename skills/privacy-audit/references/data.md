# Personal data checks

Run in step 4. Paths are relative to the harness root (see `../SKILL.md`). Each line is one check: ID, what to check, and the `security/security-baseline.md` section that holds the rule. Read the section for the rule and the research file line for any value; never copy the value. A vendor setting held only in a dashboard is `not run: dashboard setting, ask the operator`.

## Inventory and retention
- PRIV-07: the `DESIGN.md` Personal data section lists every data item from the inventory with purpose and retention, and each vendor with its data processing agreement; no feature collects a field the section omits (Personal data).
- PRIV-01: hashed, salted, or HMAC'd identifiers sit in the inventory with the same access, retention, and deletion as the raw value (Personal data).
- PRIV-09: a scheduled job deletes personal data past its retention period (Personal data).
- PRIV-13: the privacy notice states how long backups keep deleted data (Personal data).

## Export and deletion
- PRIV-10: users export their data and delete their account in the app, and both paths reach every data item, vendors included (Personal data).
- PRIV-15: account deletion removes Storage objects explicitly (Personal data).
- PRIV-14: a deletion log of user IDs or their HMACs exists, and the restore runbook re-applies it (Personal data).

## Uploads and contact data
- PRIV-19: the server decodes and re-encodes every uploaded image before storage or display (Personal data).
- PRIV-20: stored upload names are server-generated random IDs (Personal data).
- PRIV-21: phone numbers are stored in E.164 (Personal data).
- PRIV-22: sign-up, sign-in, and reset return the same message, status code, and comparable timing whether or not the account exists, custom flows included (Personal data).

## Vendors and telemetry
- PRIV-08: no personal data in URLs, query strings, analytics events, or tracker payloads, and no contact details in analytics (Personal data).
- PRIV-17: Sentry init sets `dataCollection` explicitly with every field the rule lists off, or `sendDefaultPii: false` on an older SDK, and `Sentry.setUser` passes only the internal ID. An app that scrubs in `beforeSendTransaction` or a static `beforeSendSpan` sets `traceLifecycle: 'static'` and wraps `beforeSendSpan` with `withStaticSpan`; otherwise the SDK 11 default skips the scrubber (Personal data).
- PRIV-16, PRIV-18: Sentry Replay and PostHog replay mask every input with the settings the rule names, and each `unmask` selector carries a review note (Personal data).
- PRIV-24: local and preview databases load seed data only, and no script copies production data out (Personal data).

## Law and response
- PRIV-11, PRIV-25: the section records the laws counsel confirmed, and the code honors the Global Privacy Control signal and cookie consent where that answer requires it; confirm with counsel (Personal data).
- PRIV-12: a written breach plan names who decides, who is told, what starts it, and who assesses notice duties, and the alerts the rule lists feed it (Personal data).
