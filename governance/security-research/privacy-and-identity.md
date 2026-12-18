# Security research: privacy, identity verification, and platform operations

Evidence for the Personal data, Identity data, and Platform and operations rules in [security-baseline.md](../../security/security-baseline.md). This file is reference only. It is not legal advice. Law is indexed, not summarized: a check names the duty and its primary source, and counsel confirms what applies before launch.

Check IDs are drafts until a standard cites them. A claim marked [unverified] never becomes a rule. This file adds three families, each with its own number sequence: PRIV (personal data in every product), IDV (identity verification), and PLAT (platform accounts and operations). PLAT is not OPS, which the trust and safety research uses for moderation operations. Plan limits, SDK versions, time windows, and statutory values live only in these files; recheck them at the source before you rely on them.

Researched 2026-12-17 for a one-operator fleet of Next.js, Clerk, Supabase, Vercel, Stripe, Sentry, PostHog, and Resend apps, some of which collect phone numbers, user images, and identity documents.

## Summary

- A hashed or HMAC'd identifier is still personal data. A plain or salted hash of an ID number, phone, or email can be reversed by hashing every possible value. A keyed MAC with a secret held outside the database is the regulator-named technique.
- Identity verification vendors can hold documents and selfies, return a result, and delete on request. The app keeps the vendor's ID and the result, and calls the vendor's delete or redact API.
- Biometric capture carries consent, retention, and no-sale duties in several US states and in the GDPR. Which apply is a question for counsel.
- Deletion reaches backups: data may stay in a backup until it ages out, but a restore brings deleted rows back. A deletion log re-applied after a restore closes that gap. Supabase Storage objects are not in database backups and are not removed by row deletion.
- Sentry collects user info, cookies, headers, and bodies by default unless the init narrows it. Session replay masks inputs by default in both Sentry and PostHog; PostHog leaves general text unmasked.
- Platform accounts (GitHub, Vercel, Supabase) can enforce MFA, but enforcement leaves non-compliant members in place and exempts some tokens, so members and tokens need a review.
- DMARC is now RFC 9989. Large mailbox providers require SPF, DKIM, and DMARC for bulk senders.
- Card data stays off app servers when the payment provider hosts entry. AI agents should not reach production databases; an approved exception connects read-only and scoped.

## Grading key

Standard = law, regulator guidance, NIST, OWASP, ITU, IETF, PCI SSC. Research = peer-reviewed or rigorous study. Industry framework = vendor-neutral guides and legislative indexes. Practitioner = vendor docs and mailbox-provider policy. Program decision = an operator choice recorded in an approved spec, not external evidence. [unverified] = not confirmed against a primary source.

## Sources

| ID | Source | URL | Date | Grade |
|---|---|---|---|---|
| S1.1 | GDPR Recital 26, Regulation (EU) 2016/679 (read via gdpr-info.eu) | <https://eur-lex.europa.eu/eli/reg/2016/679/oj> | Fetched 2026-12-17 | Standard |
| S1.2 | EDPB Guidelines 01/2025 on Pseudonymisation (consultation version) | <https://www.edpb.europa.eu/system/files/2025-01/edpb_guidelines_202501_pseudonymisation_en.pdf> | 2025-01-16 | Standard |
| S1.3 | ENISA, Pseudonymisation techniques and best practices | <https://www.enisa.europa.eu/publications/pseudonymisation-techniques-and-best-practices> | 2019-12-03 | Standard |
| S2.1 | NIST SP 800-63A-4, Identity Proofing and Enrollment | <https://pages.nist.gov/800-63-4/sp800-63a.html> | 2025-07-31 | Standard |
| S3.1 | Stripe, The Verification Sessions API | <https://docs.stripe.com/identity/verification-sessions> | Fetched 2026-12-17 | Practitioner |
| S3.2 | Stripe, Access verification results | <https://docs.stripe.com/identity/access-verification-results> | Fetched 2026-12-17 | Practitioner |
| S3.3 | Persona API reference, redact an inquiry and redact an account | <https://docs.withpersona.com/api-reference/inquiries/redact-an-inquiry> | Fetched 2026-12-17 | Practitioner |
| S3.4 | Onfido (Entrust Identity) API v3.6 | <https://documentation.identity.entrust.com/api/latest/> | Fetched 2026-12-17 | Practitioner |
| S4.1 | Illinois BIPA, 740 ILCS 14 | <https://www.ilga.gov/Legislation/ILCS/Articles?ActID=3004&ChapterID=57> | Fetched 2026-12-17 | Standard |
| S4.2 | Texas Bus. & Com. Code 503.001 (CUBI) | <https://statutes.capitol.texas.gov/Docs/BC/htm/BC.503.htm> | Fetched 2026-12-17 | Standard |
| S4.3 | Washington RCW 19.375 | <https://app.leg.wa.gov/RCW/default.aspx?cite=19.375&full=true> | Fetched 2026-12-17 | Standard |
| S4.4 | GDPR Article 9 (read via gdpr-info.eu) | <https://gdpr-info.eu/art-9-gdpr/> | Fetched 2026-12-17 | Standard |
| S5.1 | NCSL, Security Breach Notification Laws | <https://www.ncsl.org/technology-and-communication/security-breach-notification-laws> | 2022-01-17 | Industry framework |
| S5.2 | Washington RCW 19.255.005 and 19.255.010 (sample statute) | <https://app.leg.wa.gov/RCW/default.aspx?cite=19.255.010> | Fetched 2026-12-17 | Standard |
| S6.1 | OWASP ASVS 5.0.0, V14 Data Protection | <https://github.com/OWASP/ASVS/blob/master/5.0/en/0x23-V14-Data-Protection.md> | Fetched 2026-12-17 | Standard |
| S6.2 | NIST SP 800-122, Protecting the Confidentiality of PII | <https://csrc.nist.gov/pubs/sp/800/122/final> | 2010-04 | Standard |
| S6.3 | GDPR Articles 5, 17, 20, 25, 32, 33, 34 (indexed, not re-read) | <https://eur-lex.europa.eu/eli/reg/2016/679/oj> | 2016 | Standard |
| S6.4 | CCPA Regulations, Cal. Code Regs. tit. 11, effective 2026-01-01 | <https://cppa.ca.gov/regulations/pdf/ccpa_statute_eff_20260101.pdf> | 2026-01-01 | Standard |
| S6.5 | California AG, Sephora settlement | <https://oag.ca.gov/news/press-releases/attorney-general-bonta-announces-settlement-sephora-part-ongoing-enforcement> | 2022-08-24 | Standard |
| S7.1 | UK ICO, Right to erasure | <https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/individual-rights/individual-rights/right-to-erasure/> | Fetched 2026-12-17 | Standard |
| S7.2 | Supabase, Database Backups | <https://supabase.com/docs/guides/platform/backups> | Fetched 2026-12-17 | Practitioner |
| S8.1 | Sentry, Session Replay privacy (JavaScript) | <https://docs.sentry.io/platforms/javascript/session-replay/privacy/> | Fetched 2026-12-17 | Practitioner |
| S8.2 | Sentry, Next.js options and data collected | <https://docs.sentry.io/platforms/javascript/guides/nextjs/data-management/data-collected/> | Fetched 2026-12-17 | Practitioner |
| S8.4 | Sentry JavaScript SDK 11.27.0, `@sentry/core` type definitions (`options.d.ts`, `beforeSendSpan.d.ts`) | <https://www.npmjs.com/package/@sentry/core/v/11.27.0> | Read 2026-12-17 | Practitioner |
| S8.3 | PostHog, Session replay privacy controls | <https://posthog.com/docs/session-replay/privacy> | Fetched 2026-12-17 | Practitioner |
| S9.1 | OWASP File Upload Cheat Sheet | <https://cheatsheetseries.owasp.org/cheatsheets/File_Upload_Cheat_Sheet.html> | Living | Standard |
| S9.2 | OWASP ASVS 5.0 14.2.8 (see S6.1) | <https://github.com/OWASP/ASVS/blob/master/5.0/en/0x23-V14-Data-Protection.md> | Fetched 2026-12-17 | Standard |
| S10.1 | OWASP Authentication Cheat Sheet | <https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html> | Living | Standard |
| S10.2 | OWASP Forgot Password Cheat Sheet | <https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html> | Living | Standard |
| S10.3 | ITU-T E.164, international public telecommunication numbering plan | <https://www.itu.int/rec/T-REC-E.164/en> | Edition 02/26 | Standard |
| S11.1 | Google, Email sender guidelines | <https://support.google.com/a/answer/81126> | Fetched 2026-12-17 | Practitioner |
| S11.2 | Yahoo Sender Hub, Best practices | <https://senders.yahooinc.com/best-practices/> | Fetched 2026-12-17 | Practitioner |
| S11.3 | RFC 9989, DMARC | <https://datatracker.ietf.org/doc/rfc9989/> | 2026-05 | Standard |
| S12.1 | PCI SSC, Important updates for merchants validating to SAQ A | <https://blog.pcisecuritystandards.org/important-updates-announced-for-merchants-validating-to-self-assessment-questionnaire-a> | 2025-01-30 | Standard |
| S12.2 | Stripe, Integration security guide | <https://docs.stripe.com/security/guide> | Fetched 2026-12-17 | Practitioner |
| S13.1 | Supabase, Model context protocol (MCP) | <https://supabase.com/docs/guides/getting-started/mcp> | Fetched 2026-12-17 | Practitioner |
| S13.2 | OWASP GenAI, LLM06:2025 Excessive Agency | <https://genai.owasp.org/llmrisk/llm062025-excessive-agency/> | 2025 | Standard |
| S14.1 | GitHub Docs, Requiring 2FA in your organization | <https://docs.github.com/en/organizations/keeping-your-organization-secure/managing-two-factor-authentication-for-your-organization/requiring-two-factor-authentication-in-your-organization> | Fetched 2026-12-17 | Practitioner |
| S14.2 | Vercel, Two-factor Enforcement | <https://vercel.com/docs/two-factor-enforcement> | 2026-12-09 | Practitioner |
| S14.3 | Supabase, Enforce MFA on organization | <https://supabase.com/docs/guides/platform/mfa/org-mfa-enforcement> | Fetched 2026-12-17 | Practitioner |
| S14.4 | NIST SP 800-53 Rev 5, PS-4 Personnel Termination (read via FedRAMP OSCAL copy) | <https://csrc.nist.gov/pubs/sp/800/53/r5/upd1/final> | Fetched 2026-12-17 | Standard |
| S14.5 | CIS Controls v8.1, Controls 5 and 6 | <https://www.cisecurity.org/controls/cis-controls-list> | Fetched 2026-12-17 | Industry framework |
| S15.1 | OWASP ASVS 5.0, V16 Security Logging and Error Handling | <https://github.com/OWASP/ASVS/blob/master/5.0/en/0x25-V16-Security-Logging-and-Error-Handling.md> | Fetched 2026-12-17 | Standard |
| S15.2 | NIST SP 800-61 Rev. 3, Incident Response Recommendations | <https://csrc.nist.gov/pubs/sp/800/61/r3/final> | 2025-04 | Standard |
| S15.3 | OWASP Logging Cheat Sheet | <https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html> | Living | Standard |
| D1 | Operator decisions in the personal data standard design | [design spec](../../docs/specs/2026-12-17-personal-data-standard-design.md) | 2026-12-17 | Program decision |

## Findings

Identifiers and pseudonymisation.

- Pseudonymised data that can be attributed to a person with additional information is personal data, also when the data and the additional information sit with different parties. S1.1, S1.2 para 22. Standard.
- A pseudonymising transformation must involve a secret the controller keeps, with enough entropy to resist guessing. A plain SHA-256 of a name is reversible by hashing all known names and matching. S1.2 para 88, footnote 23. Standard.
- Suitable building blocks are keyed one-way functions such as HMACs. The secret must stay confidential, because whoever holds it can build lookup tables. S1.2 para 89, 107-108. Standard.
- ENISA names brute force, dictionary search, and guesswork as attacks on pseudonymisation. S1.3. Standard.

Identity proofing.

- NIST limits personal information in proofing to the minimum needed to validate the claimed identity, plus fraud mitigation. Knowing an SSN is not evidence of identity. S2.1 3.3.2. Standard.
- Procedures state retention, protection, and deletion for all personal, sensitive, and biometric data. Biometric use needs public information about all uses, explicit informed consent recorded on the account, a public deletion process, and a default retention period. S2.1 3.1, 3.11. Standard.

Identity verification vendors.

- Stripe Identity redacts a session through a `redact` endpoint. Redaction is asynchronous, cannot run while a session is processing, and reports completion through a webhook that reaches only endpoints subscribed to it explicitly. ID numbers and PII never go in session `metadata`. S3.1. Practitioner.
- Stripe's secret key cannot read ID numbers, dates of birth, or document and face images. Those need a restricted key and an explicit `expand`. An Identity-only restricted key can be rolled without touching other Stripe integrations. Redaction does not delete copies in the app's own systems. S3.2. Practitioner.
- Persona redacts an inquiry or an account with a `DELETE` call that cannot be undone. Entrust (Onfido) queues an applicant and all its documents, photos, and reports for deletion, restorable until permanent deletion. S3.3, S3.4. Practitioner.
- Program decision (2026-12-17): the verification vendor holds documents, photos, and selfies. The app stores the vendor's verification ID, the result, the date, and the vendor name, and never a raw ID number, only an HMAC-SHA256 of a normalized `country:region:doctype:NUMBER` string with a `key_id`. One server module talks to the vendor, so a vendor change touches only that module and the hash format stays the same. A vendor qualifies only with a deletion API, a signed webhook, a stated retention period, a data processing agreement, and biometric consent in its flow. D1.

Biometric law, indexed.

- Illinois 740 ILCS 14/15(a)-(e): a public written retention and destruction policy, written notice and release before collection, no sale or profit, disclosure limits, and a standard of care. Section 20 gives a private right of action; its values are in the statute. S4.1. Standard.
- Texas Bus. & Com. Code 503.001(b)-(d): notice and consent before capture for a commercial purpose, disclosure limits, reasonable care, and a destruction deadline. The attorney general enforces. S4.2. Standard.
- Washington RCW 19.375.020-.030: notice and consent, or a mechanism to prevent commercial use, before enrolment; disclosure limits; retention no longer than reasonably necessary. The attorney general enforces. S4.3. Standard.
- GDPR Art 9(1) makes biometric data used to identify a person special category data; Art 9(2)(a) is the explicit consent exception. S4.4. Standard.

Breach notification.

- Every US state, DC, and three territories have breach notification laws. A name with a driver's licence, state ID, or passport number is personal information in the sampled statute, as are biometric data and a full date of birth. S5.1, S5.2 19.255.005. Industry framework and Standard.
- In the sampled statute, encrypted data is exempt unless the key or other means to decipher it was also taken. S5.2 19.255.010(1). Standard.

Data protection in every app.

- ASVS V14: classify sensitive data and document its protection and retention; keep it out of URLs and away from untrusted parties such as trackers; delete it automatically by retention; strip sensitive metadata from user files. S6.1. Standard.
- GDPR indexes minimisation and storage limitation (Art 5(1)(c), (e)), erasure (Art 17), portability (Art 20), data protection by design (Art 25), security (Art 32), and breach notice (Art 33-34). S6.3. Standard.
- California regulations set requests to delete and to know (sections 7022, 7024), and require a business that sells or shares personal information to treat an opt-out preference signal as a valid opt-out (section 7025). The California AG enforced Global Privacy Control in the Sephora settlement. S6.4, S6.5. Standard.

Deletion and backups.

- The ICO says erasure covers backups as well as live systems. Data may stay in a backup until it is overwritten if it is put beyond use, and the controller is clear with the person. S7.1. Standard.
- Supabase daily backup and point-in-time recovery windows depend on plan and add-on. A restore replaces the current database, so rows deleted after the restore point return. Supabase recommends restoring to a new project first. Storage objects are not in database backups. S7.2. Practitioner.

Vendor data flows.

- Sentry Session Replay defaults to `maskAllText`, `maskAllInputs`, and `blockAllMedia` on; `unmask` selectors weaken it. Network bodies are opt-in. S8.1. Practitioner.
- Sentry's `dataCollection` option, when set, controls user info (including IP address), cookies, headers, bodies, URL query params, database query data, GenAI data, and stack frame variables, all collected by default. On SDKs without it, `sendDefaultPii` controls collection. The SDK sends the user's IP address by default. S8.2. Practitioner.
- Sentry SDK 11 defaults to `traceLifecycle: 'stream'`. In that mode the SDK never calls `beforeSendTransaction`, and it calls a `beforeSendSpan` callback only if the callback takes the streamed span format. A static-format callback needs `traceLifecycle: 'static'` and must be wrapped with `withStaticSpan`. S8.4. Practitioner.
- PostHog replay masks inputs by default and leaves general text unmasked. `maskTextSelector: "*"` masks all text, and the `ph-no-capture` class blocks an element. S8.3. Practitioner.

Image uploads.

- Decode and re-encode images to an allowed format, remove unnecessary metadata, and store under app-generated random names. Rewriting does not remove all malicious content. S9.1, S9.2. Standard.

Account enumeration and phone format.

- Sign-in, recovery, and sign-up return the same message whether or not the account exists. Response time and status codes leak too. S10.1, S10.2. Standard.
- E.164 is the international numbering plan. S10.3. Standard.

Email authentication.

- Google and Yahoo require SPF and DKIM, a DMARC policy of at least `p=none` that passes, and From: alignment for bulk senders. S11.1, S11.2. Practitioner.
- RFC 9989 (May 2026) obsoletes RFC 7489 for DMARC; aggregate and failure reporting moved to RFC 9990 and RFC 9991. S11.3. Standard.

Card data.

- SAQ A applies when account data functions are fully outsourced to a validated provider. The merchant confirms its site is not susceptible to script attacks that could affect its e-commerce systems. S12.1. Standard.
- Stripe-hosted entry keeps card data off app servers, and Stripe publishes CSP directives for Checkout and Stripe.js. S12.2. Practitioner.

AI agents and live databases.

- Supabase advises against connecting MCP to production data and offers `read_only`, `project_ref`, and `features` parameters. Prompt injection is the main risk, so manual tool-call approval stays on. S13.1. Practitioner.
- OWASP LLM06 calls for minimal extensions and permissions, such as a read-only database identity, and human approval for high-impact actions. S13.2. Standard.

Platform accounts.

- GitHub, Vercel, and Supabase each offer org-level 2FA or MFA enforcement. Members without it lose access but keep membership or a seat; Vercel integration tokens and Supabase personal access tokens are not covered. S14.1, S14.2, S14.3. Practitioner.
- NIST PS-4 disables a leaver's access within an organization-defined period and revokes their credentials. CIS Controls 5 and 6 cover account and access management, including revoking credentials. S14.4, S14.5. Standard and Industry framework.
- Program decision (2026-12-17): MFA and least-privilege roles on every platform account, a leaver loses access the same day, production backups on with a scheduled restore test, and an outside penetration test before launch for a product that verifies identity or handles money. D1.

Logging and incident response.

- ASVS V16 logs authentication attempts, failed authorization, and bypass attempts, protects logs, and sends them to a separate system for detection and alerting. It does not require alerting itself. S15.1. Standard.
- The OWASP Logging Cheat Sheet says to alert the responsible team on serious events and to keep session IDs, passwords, PII, and payment data out of logs. S15.3. Standard.
- NIST SP 800-61 Rev. 3 is the current incident response guide and maps to CSF 2.0. S15.2. Standard.

## Checks

- PRIV-01: A hashed, salted, or HMAC'd identifier is personal data with the same access, retention, and deletion duties as the raw value. (S1.1, S1.2)
- PRIV-02: No plain or salted hash of a low-entropy identifier (ID number, phone, email) serves as a lookup key. (S1.2, S1.3)
- PRIV-03: A deterministic lookup key for such an identifier is a keyed MAC (HMAC-SHA256) whose key lives outside the database, never in a table or migration. (S1.2)
- PRIV-04: A rotation and replacement plan exists for the pseudonymisation key and algorithm. (S1.2)
- PRIV-05: The breach plan classifies a name plus a driver's licence, passport, or state ID number as breach-notifiable personal information. (S5.1, S5.2)
- PRIV-06: The app encrypts such fields at rest with a key stored apart from the data. (S5.2)
- PRIV-07: Each app keeps a data inventory of every personal-data table, column, bucket, log, and vendor, with purpose and retention, and each vendor entry names its data processing agreement. A feature collects only fields the inventory lists. (S6.1, S6.3, S2.1, D1)
- PRIV-08: Personal data never appears in URLs, query strings, analytics events, or third-party tracker payloads. (S6.1)
- PRIV-09: A scheduled job deletes personal data past its retention period. (S6.1, S6.3)
- PRIV-10: The app has an in-app export path and an in-app delete-account path, each reaching every store that holds the user's data, vendors included. (S6.3, S6.4)
- PRIV-11: An app that sells or shares personal information honours the Global Privacy Control signal as an opt-out where the law requires it. (S6.4, S6.5)
- PRIV-12: A written breach plan names who decides, who is told, what starts it, and who assesses notification duties. (S6.3, S5.1, S15.2)
- PRIV-13: The privacy notice states the backup retention window, and deleted data leaves backups when they age out. (S7.1, S7.2)
- PRIV-14: The app keeps a deletion log of user IDs, or their HMACs per PRIV-03, and re-applies it after any backup or point-in-time restore. (S7.1, S7.2)
- PRIV-15: Account deletion removes Storage objects explicitly. (S7.2)
- PRIV-16: Sentry Replay keeps `maskAllText`, `maskAllInputs`, and `blockAllMedia` on, and any `unmask` selector carries a review note. (S8.1)
- PRIV-17: Sentry init sets `dataCollection` explicitly with `userInfo`, `cookies`, `httpHeaders`, `httpBodies`, `urlQueryParams`, `databaseQueryData`, `stackFrameVariables`, `genAI`, `graphQL`, `mcp`, and `queues` off (or `sendDefaultPii: false` on an SDK without `dataCollection`). Errors, stack traces, breadcrumbs, and performance data stay on. The app identifies a user to Sentry only by internal ID with `Sentry.setUser({ id })`, never by email or IP. An app that scrubs in `beforeSendTransaction` or a static `beforeSendSpan` sets `traceLifecycle: 'static'` and wraps `beforeSendSpan` with `withStaticSpan`, because the SDK 11 default skips both. (S8.2, S8.4)
- PRIV-18: PostHog replay sets `maskTextSelector: "*"` or marks personal-data regions `ph-no-capture`, and never sets `maskAllInputs: false`. (S8.3)
- PRIV-19: User-uploaded images are decoded and re-encoded on the server, dropping EXIF, GPS, and other metadata, before storage or display. (S9.1, S9.2)
- PRIV-20: Stored upload names are server-generated random IDs. (S9.1)
- PRIV-21: Phone numbers are stored in E.164 form. (S10.3)
- PRIV-22: Sign-up, sign-in, and password reset return the same message, status code, and comparable timing whether or not the account exists. (S10.1, S10.2)
- PRIV-23: Card entry uses the payment provider's hosted page or elements only; no card number reaches app servers, logs, Sentry, or PostHog. (S12.1, S12.2)
- PRIV-24: Local and preview databases hold seed data only; production personal data never leaves production. (S6.3, D1)
- PRIV-25: Before launch, counsel confirms which privacy laws apply, including opt-out signal, cookie consent, and privacy notice duties, and the inventory records the answer. (S6.3, S6.4, D1)
- IDV-01: Collect only the identity attributes the stated purpose needs, and record purpose and retention per attribute. (S2.1)
- IDV-02: Publish a biometric use statement, obtain explicit consent before capture, and store the consent record against the account. (S2.1)
- IDV-03: Keep a documented default retention period and deletion process for identity evidence and biometric data, and support deletion on request. (S2.1)
- IDV-04: The app stores only the vendor's verification ID, the result, the date, and the vendor name; no ID number, date of birth, document image, or selfie enters app storage. (S3.1, S3.2, D1)
- IDV-05: One server module calls the vendor with a vendor-scoped restricted key, expands only the fields it needs, and never uses an account-wide secret key. (S3.2, D1)
- IDV-06: Account deletion and the end of the retention period call the vendor's redact or delete API and confirm completion by webhook or status. (S3.1, S3.3, S3.4)
- IDV-07: The webhook endpoint subscribes explicitly to the redaction-complete event where the vendor requires it. (S3.1)
- IDV-08: Before any face, fingerprint, voice, or liveness capture, record which biometric statutes apply and link the legal review; this file does not decide applicability. (S4.1, S4.2, S4.3, S4.4)
- IDV-09: An app that captures biometrics has a public retention and destruction policy and a per-user consent record, checked by counsel against 740 ILCS 14/15(a)-(b), Tex. Bus. & Com. Code 503.001(b)-(c), and RCW 19.375.020. (S4.1, S4.2, S4.3)
- IDV-10: Biometric data is never sold, leased, or shared for profit, and every disclosure maps to a statutory exception. (S4.1, S4.2, S4.3)
- IDV-11: A raw ID number is never stored. The app stores an HMAC-SHA256 of the normalized `country:region:doctype:NUMBER` string with a `key_id`, and the key is a server-only secret outside the database. (S1.2, D1)
- IDV-12: The server computes the hash when the result arrives from a verified webhook or a server call, then drops the raw value. It never reaches logs, error reports, analytics, AI prompts, vendor metadata, or the browser. (S3.1, S6.1, S15.3, D1)
- IDV-13: A vendor qualifies only with a deletion API, a signed webhook, a stated retention period, a data processing agreement, and biometric consent in its flow. (S2.1, S3.1, S3.3, S3.4, D1)
- PLAT-01: Every sending domain publishes SPF, DKIM, and a DMARC record that passes with From: alignment. Cite RFC 9989 for DMARC. (S11.1, S11.2, S11.3)
- PLAT-02: An SAQ A merchant confirms its site is not susceptible to attacks from scripts that could affect its e-commerce systems. (S12.1, S12.2)
- PLAT-03: AI agents and MCP servers do not connect to production databases. An approved exception sets `read_only=true`, `project_ref`, and a minimal `features` list. (S13.1, S13.2)
- PLAT-04: Agent tool calls that write to a database or deploy need human approval. (S13.1, S13.2)
- PLAT-05: The GitHub org, Vercel team, and Supabase org each enforce 2FA or MFA. (S14.1, S14.2, S14.3)
- PLAT-06: Because enforcement leaves non-compliant members in place and exempts some tokens, the operator reviews members and tokens quarterly. (S14.1, S14.2, S14.3)
- PLAT-07: An offboarding checklist removes a leaver from every platform account and revokes their tokens and keys within a defined period. (S14.4, S14.5, D1)
- PLAT-08: Authentication attempts, failed authorization, and bypass attempts are logged to a separate system. (S15.1)
- PLAT-09: Defined serious security events raise an alert to a named owner. (S15.3)
- PLAT-10: Logs exclude passwords, session tokens, payment data, ID numbers, and raw personal data. (S15.1, S15.3)
- PLAT-11: Each app has an incident response plan aligned to NIST SP 800-61 Rev. 3, tested on a schedule the operator sets. (S15.2)
- PLAT-12: Production has backups and point-in-time recovery on, and the operator restores to a new project on a schedule. (S7.2, D1)
- PLAT-13: Every platform account that holds production access or data uses MFA and least-privilege roles. (S14.1, S14.2, S14.3, S14.5, D1)
- PLAT-14: A product that verifies identity or handles money gets an outside penetration test before launch. (D1)

## Unverified

- EDPB Guidelines 01/2025: the final adopted version is not confirmed; this file uses the consultation version.
- ENISA 2019 report: the hash versus HMAC detail in the PDF was not read.
- NIST SP 800-122: section numbers on minimisation, and whether a revision is in progress.
- GDPR Articles 5, 17, 20, 25, and 32 to 34 were linked, not re-read. Recital 26 and Article 9 were read through gdpr-info.eu, not EUR-Lex.
- California Civ. Code 1798.105 and 1798.110 text, and the breach statute Civ. Code 1798.82, were not read.
- The GPC header name `Sec-GPC`: the GPC spec was not fetched.
- Cookie consent duties, such as the ePrivacy Directive: not researched in this pass. PRIV-25 leaves them to counsel.
- E.164 15-digit maximum: not stated on the ITU landing page.
- PCI SAQ A eligibility wording for iframe versus redirect integrations: the SAQ PDF returned 403. Whether the script criterion covers the whole site or only the payment page is disputed.
- NIST SP 800-53 PS-4 was read from FedRAMP's OSCAL copy, not csrc.nist.gov. CIS Controls v8.1 safeguard numbers are not confirmed.
- No regulator or standard source names EXIF GPS specifically; PRIV-19 rests on "metadata" in ASVS 14.2.8 and the OWASP cheat sheet.
- Clerk user-enumeration protection settings: not researched.
- ASVS 5.0 IDs were read from the master branch; confirm against the v5.0.0 tag.
- Sentry SDK version numbers for `dataCollection`, as stated in the docs on the fetch date.
- An annual incident response test cadence: a house choice, not from S15.2.

## Do not use as a rule

- "Hashed, so it is anonymous": a hash of a known-format identifier is reversible by enumeration and stays personal data.
- "A salted hash of the ID number is enough": the value space is small, and the salt sits next to the hash.
- "The vendor redacted it, so it is gone": redaction does not reach copies in the app's own systems.
- "Deleted rows stay deleted": a restore brings them back unless the deletion log is re-applied.
- "MFA enforcement is on, so every account has MFA": members without it stay in the org, and some tokens are exempt.
- "Cite RFC 7489 for DMARC": RFC 9989 obsoletes it.
- Statutory damages, penalty amounts, notice deadlines, and destruction deadlines: they live in the statutes, and counsel confirms them.
- Vendor plan retention windows and SDK version numbers as fixed facts: recheck them at the source.
- A fixed incident response test interval as if a standard set it.
