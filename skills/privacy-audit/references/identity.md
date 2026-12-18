# Identity data checks

Run in step 5, only when the product verifies identity. Paths are relative to the harness root (see `../SKILL.md`). Each line is one check: ID, what to check, and the `security/security-baseline.md` section that holds the rule. Vendor settings held only in the vendor dashboard are `not run: dashboard setting, ask the operator`.

## What the app stores
- IDV-04, IDV-01: app tables, buckets, and logs hold only the vendor's verification ID, the result, the date, and the vendor name, plus attributes the stated purpose needs; no document image, selfie, date of birth, or ID number (Identity data).
- IDV-11, PRIV-02, PRIV-03: the app stores no raw ID number and no plain or salted hash of one; it stores an HMAC-SHA256 of the normalized string the rule names, with a `key_id` (Identity data).
- PRIV-03, PRIV-04: the HMAC key is a server-only secret, absent from tables, migrations, and client bundles, and a rotation plan covers it (Identity data).

## The server path
- IDV-12: the server computes the hash from a verified webhook or a server call, and the raw value never reaches logs, error reports, analytics, AI prompts, vendor metadata, or the browser (Identity data).
- IDV-05: one server module calls the vendor, with a vendor-scoped restricted key that expands only the fields it needs (Identity data).

## Deletion and vendor
- IDV-03, IDV-06, IDV-07: account deletion and the end of retention send a vendor redact or delete request and confirm it by webhook or status, and the app deletes its own rows (Identity data).
- IDV-13: the vendor has a deletion API, a signed webhook, a stated retention period, a data processing agreement, and biometric consent in its flow (Identity data).

## Consent and law
- IDV-02, IDV-10: a public biometric use statement exists, the app records consent on the account before capture, and no code shares biometric data for profit (Identity data).
- IDV-08, IDV-09, PRIV-05: the `DESIGN.md` section records counsel's answer on biometric statutes, breach notice duties for ID numbers, and the privacy notice; confirm with counsel (Identity data).
