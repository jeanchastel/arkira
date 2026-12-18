# Platform and operations checks

Run in step 2. Paths are relative to the harness root (see `../SKILL.md`). Each line is one check: ID, what to check, and the `security/security-baseline.md` section that holds the rule. Review intervals and schedules live in the check lines of `governance/security-research/privacy-and-identity.md`; read the line at audit time and never copy the value. Settings held only in a platform dashboard or DNS are questions for the step 4 stop; one the operator does not confirm is `not run: dashboard setting, ask the operator`.

## Backups and response (PLAT)
- PLAT-12: production has backups and point-in-time recovery on, and the operator tested a restore to a new project on the schedule (Platform and operations).
- PLAT-09, PLAT-11: serious security events alert a named owner, and the operator tested an incident response plan on the schedule (Platform and operations).
- PLAT-08, PLAT-10: a separate system logs authentication and authorization failures, and logs exclude passwords, tokens, payment data, ID numbers, and raw personal data (Errors and logging, Platform and operations).

## Accounts and agents
- PLAT-05, PLAT-13: the GitHub, Vercel, Supabase, Clerk, and Stripe accounts use MFA and least-privilege roles, with enforcement on where offered (Platform and operations).
- PLAT-06: the operator reviews members and tokens on the PLAT-06 interval (Platform and operations).
- PLAT-07: an offboarding checklist removes a leaver from every platform account and revokes their tokens and keys the same day (Platform and operations).
- PLAT-03, PLAT-04: no AI agent or MCP config connects to a production database except an approved session that is read-only, scoped to one project, and has a minimal tool set; agent writes and deploys need human approval (Platform and operations).

## Email, payments, and testing
- PLAT-01: every sending domain has SPF, DKIM, and a DMARC record that passes with From: alignment (Platform and operations).
- PRIV-23, PLAT-02: card entry uses the payment provider's hosted page or elements only, and payment pages meet HEADER-01 (Platform and operations).
- PLAT-14: a product that verifies identity or handles money has an outside penetration test before launch (Platform and operations).
