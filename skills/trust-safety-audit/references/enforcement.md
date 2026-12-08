# Reporting, enforcement, and operations checks

Run in step 5. Paths are relative to the harness root (see `../SKILL.md`). Each line is one check: ID, what to check, and the `governance/trust-safety-standard.md` section that holds the rule and its values. Suspension, ban, and feature-limit checks pass only with UI, API, and RLS evidence under `method.md` section 5. Moderator access cites `security/admin-access-and-lens-mode.md`; an access flaw a `security-audit` report holds is cited, not filed again.

## Reporting (RPT)
- RPT-01: reports on one target join one open case with target, reason, reporter, snapshot, and time (Reporting and enforcement).
- RPT-02: each reason maps to a policy rule and a priority band with a target response time (Reporting and enforcement).
- RPT-03: the reporter gets a receipt on submission and a decision notice with redress options (Reporting and enforcement).
- RPT-05: the reported user and non-moderator roles never see the reporter's identity (Reporting and enforcement).
- RPT-06: intake captures the notifier fields the section names, with name and email optional for CSAM reports (Reporting and enforcement).

## Enforcement (ENF)
- ENF-01: config defines the enforcement ladder, with zero-tolerance categories skipping to ban (Reporting and enforcement).
- ENF-02: every restriction sends the affected user a statement of reasons with the contents the section lists (Reporting and enforcement).
- ENF-04: a successful appeal reverses the action, restores content, and clears the strike (Reporting and enforcement).
- ENF-05: strikes expire after the configured period, except zero-tolerance strikes (Reporting and enforcement).
- ENF-06: suspension and ban hold on every write route and in RLS, the chat vendor bans the user, and Clerk revokes active sessions (Reporting and enforcement).
- ENF-07: a feature limit blocks only the affected actions on the server and in RLS; other features and sessions stay (Reporting and enforcement).
- ENF-08: every rate-limit or trust-tier refusal shows a clear, non-revealing message and writes an event row (Proactive safety).
- ENF-12: report count alone never removes content; mass reports on one target join one case (Reporting and enforcement).
- ENF-15: a report involving a minor and sexual content goes to the CSAM flow, not ordinary harassment handling (Minors).
- ENF-16: each NCII request logs request time, action time, and outcome, with an alert before the deadline; confirm the deadline with counsel (Illegal content duties).
- ENF-17: removed NCII images are hashed and re-uploads of matches are blocked (Illegal content duties).
- ENF-21: every moderation action writes actor, target, rule, evidence, action, and time to an append-only table (Operations).
- ENF-23: users can appeal a removal or suspension, and a different reviewer decides where staffing allows (Reporting and enforcement).
- ENF-24: moderators act through an admin tool gated by a staff role that RLS checks, never through direct database access (Operations).

## Operations (OPS)
- OPS-01: the server checks the moderator role on each action, and RLS limits moderation tables to moderators (Operations).
- OPS-02: the audit log records every moderation action and every moderator view of DM content, and no role can update or delete it (Operations).
- OPS-03: moderators reach DM content only through a case linked to a report or detection hit (Operations).
- OPS-04: the review UI blurs media and mutes audio by default, with reveal on click (Operations).
- OPS-05: a written escalation path names the on-call owner for CSAM, imminent harm, and NCII (Operations).
- OPS-06: staff never download, forward, or screenshot suspected CSAM; preserved copies sit in restricted, access-logged storage (Illegal content duties).
- OPS-07: each law enforcement request is logged with requester, legal basis, data produced, and dates; preservation discloses nothing (Operations).
- OPS-08: counts of actions by rule and detection method, appeals, and reversals come from the logs (Operations).
- OPS-09: policy documents carry a version, and each action records the version in force (Operations).
- OPS-10: a codes record maps each applicable regulator measure to its implementation or a recorded alternative (Risk assessment).
