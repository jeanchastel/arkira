# Trust and safety research: user-facing security

Evidence for the User-facing security rules in [trust-safety-standard.md](../trust-safety-standard.md). This file is reference only. Audits never load it. Auth mechanics belong to the app security work, not to this file.

The ACCT check IDs below are drafts. A check becomes a rule only when the standard cites it. A claim marked [unverified] never becomes a rule. Rejected claims sit only in the "Do not use as a rule" list. OWASP and NIST sources have the grade Standard.

Researched 2026-12-07. Scope: social products on Next.js with Clerk (identity, MFA, sessions) and Supabase Postgres with RLS. Markets: US, EU, UK, Canada, Australia.

## Summary

- Credential stuffing is the main account takeover (ATO) vector for consumer apps. NIST SP 800-63B-4 (final, July 2025) and OWASP ASVS 5.0 agree on the defences: breached-password blocklists, throttling, no composition rules, and phishing-resistant options.
- Passkeys are now the recommended default. NIST 800-63B-4 folds syncable authenticators (synced passkeys) into the main guidance at AAL2. SMS codes remain allowed but restricted, and CISA advises against them where better options exist.
- Clerk covers a lot out of the box: HIBP breached-password checks, lockout, Device Trust (second factor on new device when MFA is off), new-device sign-in emails with a revoke button, an active devices list, reverification for sensitive actions, passkeys, TOTP, and backup codes. MFA and passkeys need a paid plan (Pro) [plan details partly unverified].
- The app must still build: an MFA prompting strategy, recovery that resists social engineering beyond Clerk's flows, "sign out everywhere" in its own UI if it uses custom components, application data export and deletion, privacy defaults in its own schema, and EXIF stripping.
- Data rights deadlines: GDPR and UK GDPR one month (Art 12), CCPA 45 days. Apple and Google stores require in-app account deletion for apps that allow account creation.
- Privacy by default (GDPR Art 25) is a legal duty in the EU and UK, so the most private sensible setting must be the default for location, contact discovery, and profile visibility.

## Grading key

Standard = law, regulator code, NIST, or formal standard. Research = peer-reviewed or rigorous study. Industry framework = multi-company or professional body framework, or binding store policy. Practitioner = vendor or platform docs, blogs. [unverified] = not checked against the primary source in this pass.

## Core sources

| Source | URL | Date | Grade |
|---|---|---|---|
| NIST SP 800-63B-4, Authentication and Authenticator Management | <https://csrc.nist.gov/pubs/sp/800/63/b/4/final> | 2025-07 (final); supersedes 800-63B (2017, updated 2020) and withdraws the 2024 syncable supplement | Standard |
| NIST 800-63-4 web version, syncable authenticators section | <https://pages.nist.gov/800-63-4/sp800-63b/syncable> | 2025 | Standard |
| OWASP ASVS 5.0 (V6 Authentication, V7 Session Management) | <https://owasp.org/www-project-application-security-verification-standard/> | 5.0.0 released 2025-05 [unverified chapter numbering] | Standard |
| OWASP Credential Stuffing Prevention Cheat Sheet | <https://cheatsheetseries.owasp.org/cheatsheets/Credential_Stuffing_Prevention_Cheat_Sheet.html> | Living doc | Standard |
| OWASP Forgot Password Cheat Sheet | <https://cheatsheetseries.owasp.org/cheatsheets/Forgot_Password_Cheat_Sheet.html> | Living doc | Standard |
| CISA, Implementing Phishing-Resistant MFA (fact sheet) | <https://www.cisa.gov/sites/default/files/publications/fact-sheet-implementing-phishing-resistant-mfa-508c.pdf> | 2022-10 | Standard (government guidance, non-binding) |
| CISA, Mobile Communications Best Practice Guidance | <https://www.cisa.gov/resources-tools/resources/mobile-communications-best-practice-guidance> | 2024-12 [unverified date] | Standard (government guidance, non-binding) |
| CISA Secure by Design Pledge (MFA goal) | <https://www.cisa.gov/securebydesign/pledge> | 2024-05 | Standard (government guidance, non-binding) |
| FCC Report and Order on SIM swap and port-out fraud (WC 21-341) | <https://www.fcc.gov/document/fcc-adopts-rules-protect-consumers-cell-phone-accounts> | Adopted 2023-11, effective 2024-07 [unverified] | Standard |
| GDPR Arts 12, 15, 17, 20, 25 | <https://eur-lex.europa.eu/eli/reg/2016/679/oj> | 2016, applies 2018-05-25 | Standard |
| UK ICO, Right of access and Right to erasure guidance | <https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/individual-rights/> | Living | Standard (regulator guidance) |
| California CCPA as amended by CPRA, and CPPA regulations | <https://cppa.ca.gov/regulations/> | Regs effective 2023-03, amended [unverified] | Standard |
| Australian Privacy Principles (APP 11, 12, 13) | <https://www.oaic.gov.au/privacy/australian-privacy-principles> | Living | Standard |
| Canada PIPEDA, OPC guidance on access | <https://www.priv.gc.ca/en/privacy-topics/privacy-laws-in-canada/the-personal-information-protection-and-electronic-documents-act-pipeda/> | Living | Standard |
| Apple App Store Review Guideline 5.1.1(v) account deletion | <https://developer.apple.com/app-store/review/guidelines/#data-collection-and-storage> | Enforced from 2022-06-30 | Industry framework (binding store policy) |
| Google Play account deletion requirement | <https://support.google.com/googleplay/android-developer/answer/13327111> | 2023-12 enforcement [unverified] | Industry framework (binding store policy) |
| Clerk: password protection and rules (HIBP) | <https://clerk.com/docs/guides/secure/password-protection-and-rules> | Living | Practitioner |
| Clerk: user lockout | <https://clerk.com/docs/guides/secure/user-lockout> | Living | Practitioner |
| Clerk: Client Trust (now Device Trust) changelog | <https://clerk.com/changelog/2025-11-14-client-trust-credential-stuffing-killer> | 2025-11-14 | Practitioner |
| Clerk: Device Trust | <https://clerk.com/docs/guides/secure/device-trust> | Living | Practitioner |
| Clerk: sign-in emails from unrecognized devices | <https://clerk.com/changelog/2025-03-20-sign-in-emails> | 2025-03-20 | Practitioner |
| Clerk: unauthorized sign-in best practice | <https://clerk.com/docs/guides/secure/best-practices/unauthorized-sign-in> | Living | Practitioner |
| Clerk: reverification for sensitive actions | <https://clerk.com/docs/guides/secure/reverification> | GA 2025-03-31 | Practitioner |
| Clerk: force MFA | <https://clerk.com/docs/guides/secure/force-mfa> | Living | Practitioner |
| Clerk: passkeys GA; passkeys as a second factor | <https://clerk.com/changelog/2024-07-24-passkeys-ga> and <https://clerk.com/changelog/2026-10-29-passkey-second-factor> | 2024-07-24; 2026-10-29 | Practitioner |
| Clerk: new plans (MFA in Pro) | <https://clerk.com/changelog/2026-02-05-new-plans-more-value> | 2026-02-05 | Practitioner |
| Clerk: deleting users | <https://clerk.com/docs/users/deleting-users> | Living | Practitioner |
| Clerk: protections overview | <https://clerk.com/docs/guides/protect/protections/overview> | 2026 | Practitioner |
| Hagen et al., "All the Numbers are US: Large-scale Abuse of Contact Discovery in Mobile Messengers", NDSS | <https://www.ndss-symposium.org/ndss-paper/all-the-numbers-are-us-large-scale-abuse-of-contact-discovery-in-mobile-messengers/> | 2021 | Research |
| FIDO Alliance, passkeys | <https://fidoalliance.org/passkeys/> | Living | Industry framework |

## Account takeover: credential stuffing

Threat: attackers replay username and password pairs leaked from other breaches. Social accounts are then used for spam, scams to the victim's contacts, and sextortion leverage.

NIST 800-63B-4 points (password as a single factor) [section numbers and exact thresholds partly unverified]: minimum length 15 when the password is the only factor, 8 when used with another factor; allow at least 64 characters; no composition rules; no periodic forced change; compare against a blocklist of breached and common values; limit consecutive failed attempts (no more than 100); allow paste and password managers.

Clerk out of the box: HIBP check at password set, change, and sign-in (defaults differ by surface, check the dashboard); account lockout after failed attempts across password, reset, code, and TOTP attempts; Device Trust requires a second factor (email code or magic link) when a user enters a correct password from a new device and MFA is off, free on all plans, on by default for new apps; user enumeration protection; CAPTCHA and Device Intelligence on sign-up.

The app must build: nothing for basic stuffing defence if Clerk settings are on. It must verify the settings stay on in production.

Candidate checks:
- **ACCT-01** Production Clerk instances have breached-password rejection on for sign-up, password change, and sign-in.
- **ACCT-02** Clerk user lockout is on. The runbook documents the lockout duration and the unlock path.
- **ACCT-03** Device Trust is on. Instances created before it became default have it enabled from the dashboard Updates page.
- **ACCT-04** Password policy follows 800-63B-4: no composition rules, no forced rotation, minimum length at least 8 with MFA and 15 without, paste allowed.
- **ACCT-05** Sign-in and recovery responses do not reveal whether an identifier has an account (Clerk enumeration protection on, custom flows checked).

## Account takeover: SIM swap

Threat: an attacker ports the victim's number to take SMS codes. The FCC adopted rules in 2023 requiring US carriers to authenticate customers before SIM changes and port-outs and to notify them [unverified effective date]. This lowers but does not remove the risk.

NIST 800-63B-4 keeps PSTN (SMS and voice) out-of-band codes as a restricted authenticator: allowed, but the verifier must offer an alternative and tell users the risk [unverified exact wording]. CISA's 2024 mobile guidance advises against SMS MFA for high-value targets.

Candidate checks:
- **ACCT-06** SMS is never the only second factor offered. Users who choose SMS see a prompt to add a passkey or TOTP.
- **ACCT-07** SMS cannot be the sole account recovery method for an account that has MFA turned on.
- **ACCT-08** Changing the phone number on an account requires reverification and sends a notice to the primary email.

## Account takeover: phishing

Threat: fake login pages and fake "support" DMs collect passwords and one-time codes. One-time codes and push approvals can pass through an attacker in real time. Only origin-bound authenticators (passkeys, WebAuthn security keys) resist this.

Sources: CISA calls FIDO/WebAuthn the gold standard for phishing-resistant MFA. NIST 800-63B-4 requires verifiers at AAL2 to offer a phishing-resistant option [unverified exact wording] and permits syncable passkeys at AAL2.

Clerk out of the box: passkeys (Pro plan per 2024 changelog [unverified for current plans]); passkeys as a second factor since 2026-10-29, opt-in for apps created before 2026-07-08 [unverified date detail].

Candidate checks:
- **ACCT-09** Every user can sign in with a passkey. The app prompts passkey enrolment after sign-up and after a successful password sign-in.
- **ACCT-10** Staff, moderator, and admin accounts must use a phishing-resistant authenticator (passkey or security key). The app enforces this server-side before admin routes render.
- **ACCT-11** The product never asks users for codes or passwords in DMs or email, and states this in the help center and staff DM template.

## MFA prompting

Evidence: forced MFA for all consumers raises drop-off; targeted prompts lift adoption. CISA's Secure by Design pledge asks vendors to raise MFA adoption measurably. Practitioner reports from Google and Microsoft show passkey prompts after sign-in convert better than settings-page discovery [unverified figures, so no numbers here].

Clerk: MFA (TOTP, SMS, backup codes) on Pro since the 2026-02 plan change; "force MFA" is available. Prompting strategy is the app's job.

Candidate checks:
- **ACCT-12** The app prompts MFA or passkey enrolment at moments of high value: after first post, after gaining followers past a threshold, before first payment, and on promotion to moderator.
- **ACCT-13** Any account with moderator, admin, or payout permissions must use MFA.
- **ACCT-14** The app offers backup codes when a user enrols TOTP or SMS MFA, and the UI tells them to store the codes offline.

## Recovery flows that resist social engineering

Threat: attackers call or email support and claim a lockout. Recovery is often the weakest path in the system.

Sources: NIST 800-63B-4 adds an account recovery section; recovery methods include saved recovery codes, issued codes to a verified address, and re-proofing; the verifier should notify the subscriber of recovery events [unverified detail]. OWASP Forgot Password cheat sheet: consistent responses, time-limited single-use tokens, no security questions, do not auto-sign-in after reset, notify the user.

Clerk: password reset by email or phone code; reverification for sensitive actions. Support-assisted recovery is outside Clerk and the app must design it.

Candidate checks:
- **ACCT-15** Support staff cannot change an account's email, phone, or MFA settings on request alone. A documented support recovery runbook requires at least one proof the attacker would not have (for example, a backup code, access to a long-held verified email, or a waiting period with notices to all existing contact methods).
- **ACCT-16** After any recovery or change of primary email, phone, password, or MFA, the system notifies every previous contact method and offers a one-click "this was not me" path that locks the account.
- **ACCT-17** Account recovery that removes MFA triggers a hold period (for example 24 to 72 hours) before the change takes effect, with notices during the hold. Record the chosen hold.
- **ACCT-18** Security questions are not used.
- **ACCT-19** Admin tools that change auth factors log the staff actor and reason in an append-only audit table.

## Session visibility and sign out everywhere

Clerk out of the box: `<UserProfile />` shows active devices; `user.getSessions()` lists sessions; `session.revoke()` and `clerkClient.sessions.revokeSession()` revoke them. "Revoke session" is a protected action that needs recent reverification. Clerk handles session token expiry and refresh.

ASVS 5.0 session chapter expects: the user can view active sessions and end any or all of them; sessions end on logout server-side; password change offers to end other sessions [unverified chapter mapping].

The app must build: a "sign out of all other devices" button if it uses custom UI (iterate sessions and revoke), and cleanup of any app-side state cached against the session (for example Supabase JWT reuse). Clerk session tokens are short-lived, so revocation takes effect at next refresh [unverified current token lifetime, about 60 seconds].

Candidate checks:
- **ACCT-20** Users can see active sessions (device, approximate location, last active) and revoke any one or all others. Use `<UserProfile />` or an equivalent custom view.
- **ACCT-21** Password change, MFA removal, and recovery end all other sessions, or offer to with the default set to yes.
- **ACCT-22** Server routes and Supabase RLS trust only fresh Clerk session tokens. No app-issued long-lived token outlives a revoked Clerk session.
- **ACCT-23** Sensitive actions (email change, MFA change, account deletion, data export, session revocation) use Clerk reverification on the client and `auth.has()` reverification checks on the server.

## Login alerts

Clerk out of the box: an email on sign-in from an unrecognized device, with device, OS, IP, location, and method, plus a sign-out button that revokes the session where supported. On by default for new applications, off by default for existing instances created before 2025-03-20.

Candidate checks:
- **ACCT-24** The "Sign in from new device" email is on in production, and its template carries the product's name and a support link.
- **ACCT-25** Security-relevant changes (email, phone, password, MFA, passkey added or removed) send a notice to the account's verified email. Clerk sends some of these; the app sends the rest [unverified which events Clerk covers].

## Privacy settings and defaults

Law: GDPR and UK GDPR Art 25 require data protection by default, meaning the controller processes only data needed for each purpose, and personal data is not made accessible to an indefinite number of people without the person's action. The ICO Children's Code applies a high-privacy default for children (see minors.md).

Candidate checks:
- **ACCT-26** Profile fields beyond display name and avatar (real name, birthday, location, workplace, contact details) default to visible to no one or to connections only.
- **ACCT-27** Postgres stores privacy settings, and RLS enforces them on every read path, including search, feeds, notifications, and API routes. A UI-only check is not enough.
- **ACCT-28** Changing a setting from private to public shows a confirmation that says who will be able to see what.
- **ACCT-29** Users can opt out of email or phone search. For new public apps the default is off.

## Data export and deletion

Law: GDPR Art 15 access and Art 20 portability (machine-readable), Art 17 erasure, one-month response (Art 12). CCPA right to know and delete, 45 days with one extension. Australia APP 12 gives access and APP 13 correction, but no general erasure right. PIPEDA gives access within 30 days. Stores: Apple 5.1.1(v) requires in-app account deletion; Google Play requires in-app and web deletion paths.

Clerk: self-service account deletion in `<UserProfile />` (enabled in Dashboard; reverification protected); backend `deleteUser()`. Clerk deletes its own user record only. It does not export or delete application data in Supabase.

The app must build: export of the user's posts, comments, DMs they sent, profile, settings, and uploads as JSON or similar; deletion or anonymisation of the same in Supabase and storage; a Clerk `user.deleted` webhook handler so deletion in either place converges.

Candidate checks:
- **ACCT-30** A signed-in user can request a full export of their data from settings and receive a machine-readable file within one calendar month (GDPR and UK GDPR Art 12). Export requires reverification.
- **ACCT-31** Account deletion is available in-app (web and native) without contacting support, and completes within one calendar month (GDPR and UK GDPR Art 12).
- **ACCT-32** A Clerk `user.deleted` webhook (signature verified) deletes or anonymises the user's rows and storage objects in Supabase. A scheduled job reconciles missed webhooks.
- **ACCT-33** The deletion policy states what the product keeps and why (for example, moderation records, legal holds, CSAM preservation) and for how long.
- **ACCT-34** A written rule covers DMs sent by a deleted user (remove or show as "deleted user"), and the privacy notice states the rule.

## Location and contact privacy

Threats: photo EXIF GPS reveals home addresses; precise location features enable stalking; contact upload leaks non-users' numbers and enables enumeration. Hagen et al. (2021) showed contact discovery in major messengers allowed large-scale enumeration of phone numbers and profile data.

Candidate checks:
- **ACCT-35** The server strips EXIF and other location metadata from every uploaded image and video before storage.
- **ACCT-36** Location features are off by default, show coarse location (city) unless the user picks precise, and never show live location to non-connections.
- **ACCT-37** Contact upload is opt-in, rate-limited per account, stores only hashed identifiers needed for matching, and lets users delete uploaded contacts.
- **ACCT-38** Last-seen, online status, and read receipts are user-controllable, and hidden from non-connections by default.

## Profile and DM privacy

Candidate checks:
- **ACCT-39** Users choose who can DM them (everyone, people they follow, no one). The default on public apps is people they follow plus message requests.
- **ACCT-40** DMs from non-connections land in a separate requests folder. Images and links in requests are hidden until the recipient accepts.
- **ACCT-41** DM content is readable only by thread participants under RLS. Staff reach only reported threads, through the moderation tool, and the log records every staff read.
- **ACCT-42** Blocking hides the blocker's profile and content from the blocked account and removes existing DM threads from the blocked account's inbox.

## Clerk versus the app: responsibility map

| Capability | Clerk provides | App must build |
|---|---|---|
| Breached password check | Yes (HIBP) | Keep settings on |
| Lockout and throttling of auth attempts | Yes | Rate limits on app writes |
| Device Trust (new-device second factor) | Yes, free | Nothing |
| Passkeys, TOTP, SMS, backup codes | Yes, Pro plan for MFA [plan detail unverified] | Prompting strategy |
| Force MFA for roles | Partly (org or instance setting) [unverified per-role support] | Server-side role check |
| New-device email with revoke | Yes | Template branding |
| Active sessions list and revoke | Yes (`<UserProfile />`, APIs) | Custom UI if not using components; "all others" button |
| Reverification for sensitive actions | Yes | Wire into app actions |
| Recovery by email or phone | Yes | Support runbook, hold period, notices |
| Self-service account deletion | Clerk user record | All Supabase data and storage |
| Data export | No | All of it |
| Privacy settings, DM controls, blocking | No | All of it, in RLS |
| EXIF stripping | No | All of it |
| Bot protection on sign-up | Yes (CAPTCHA, Device Intelligence; network and IP limits on Business) | App write limits |

## Do not use as a rule

- Exact NIST thresholds marked [unverified] (reauthentication intervals, failed-attempt counts) until checked in the final PDF.
- Vendor passkey success-rate or conversion figures. Useful for motivation only.
- "Force MFA for all users" on a consumer social app. Evidence and practice favour targeted prompts; reserve forced MFA for privileged roles.
- Clerk plan and pricing details. They change often; check the live pricing page at implementation time.
- Security questions in any form.
- Periodic forced password changes. NIST 800-63B-4 says not to.
- Any claim marked [unverified] until checked against the primary source.
