# Account safety and privacy checks

Run in step 7. Paths are relative to the harness root (see `../SKILL.md`). Each line is one check: ID, what to check, and the `governance/trust-safety-standard.md` section that holds the rule and its values. Clerk settings are read from the repo's config, runbooks, and custom flows; a setting held only in the Clerk dashboard is `not run: dashboard setting, ask the operator` in the conformance section, never assumed on. Auth mechanics (token trust, session handling, RLS keyed to Clerk IDs) belong to `security-audit`.

## Takeover and recovery (ACCT)
- ACCT-01: production Clerk rejects breached passwords on sign-up, password change, and sign-in (User-facing security).
- ACCT-02: Clerk user lockout is on, and the runbook documents the unlock path (User-facing security).
- ACCT-03: Device Trust is on (User-facing security).
- ACCT-04: the password policy has no composition rules or forced rotation (User-facing security).
- ACCT-05: sign-in and recovery never reveal whether an identifier has an account, custom flows included (User-facing security).
- ACCT-06: SMS is never the only second factor offered (User-facing security).
- ACCT-07: SMS is never the only recovery path for an account with MFA (User-facing security).
- ACCT-09: every user can sign in with a passkey, and the app prompts enrolment (User-facing security).
- ACCT-10: staff, moderator, and admin accounts use a passkey or security key, checked on the server before admin routes render (User-facing security).
- ACCT-12: MFA or passkey enrolment is prompted at moments of high value, not forced on every consumer account (User-facing security).
- ACCT-13: every account with moderator, admin, or payout permissions uses MFA (User-facing security).
- ACCT-15: support never changes email, phone, or MFA on request alone (User-facing security).
- ACCT-16: after a recovery or a change of email, phone, password, or MFA, every previous contact method gets a "this was not me" lock (User-facing security).
- ACCT-18: the recovery runbook needs a proof an attacker would not hold, and uses no security questions (User-facing security).

## Sessions
- ACCT-20: users see active sessions and can revoke any one or all others (User-facing security).
- ACCT-21: a password change, MFA removal, or recovery ends other sessions (User-facing security).
- ACCT-23: sensitive actions need reverification on client and server (User-facing security).
- ACCT-25: security-relevant changes send a notice to the verified email (User-facing security).

## Privacy and contact
- ACCT-26: profile fields beyond name and avatar default to private or connections only (User-facing security).
- ACCT-27: RLS enforces each privacy setting on every read path, search, feeds, notifications, and API routes included (User-facing security).
- ACCT-29: email and phone lookup is opt-in (User-facing security).
- ACCT-35: the server strips location metadata from every uploaded image and video before storage (User-facing security).
- ACCT-36: location is off by default and never live to non-connections (User-facing security).
- ACCT-37: contact upload is opt-in, stores hashed identifiers only, and can be deleted (User-facing security).
- ACCT-38: presence, last seen, and read receipts are hidden from non-connections by default (User-facing security).
- ACCT-40: DMs from non-connections land in requests with images and links hidden until acceptance (User controls).
- ACCT-41: DM content is readable only by participants under RLS; staff reach it only through a case (Operations).

## Export and deletion
- ACCT-30: users export their data from settings (User-facing security).
- ACCT-31: users delete their account in the app, web and native, without contacting support (User-facing security).
- ACCT-32: a signature-verified Clerk `user.deleted` webhook clears Supabase rows and storage, except data under an active preservation hold (User-facing security).
- ACCT-33: the deletion policy states what the product keeps and why (User-facing security).
