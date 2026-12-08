# Legal duty checks

Run in step 6 for each market the product serves; mark a line for an unserved market `not run: market not served`. Paths are relative to the harness root (see `../SKILL.md`). Each line is one check: ID, the engineering evidence to look for, the `governance/trust-safety-standard.md` section, the market, and whether the duty binds at all sizes or is size-gated.

Every LAW ID is pending counsel review: the legal reference that holds its deadline, hold period, threshold, or age has not shipped. So:

- Report what the code and records show, then "confirm with counsel". Never write "compliant", "non-compliant", or "meets the law".
- Put no deadline, hold period, threshold, or age in a finding until the legal reference ships.
- A size-gated line checks that the data is captured from launch. Whether the duty applies at the user counts from step 1 is a "confirm with counsel" item.
- No deviation waives a LAW check or anything in Illegal content duties.

## European Union
- LAW-01: anyone, without an account, can report an item, including a private one by identifying information (Reporting and enforcement; EU and UK; all sizes).
- LAW-02: the reporter gets a receipt and a decision with redress options (Reporting and enforcement; EU; all sizes).
- LAW-03: every restriction stores and sends a statement of reasons with a timer (Reporting and enforcement; EU; all sizes).
- LAW-04: terms list prohibited content, moderation tools, sanctions, and appeals (Reporting and enforcement; EU; all sizes).
- LAW-05: a runbook with an on-call owner reports threats to life or safety to law enforcement (Illegal content duties; EU; all sizes).
- LAW-06: contact points are published, and an EU legal representative is recorded where required (Illegal content duties; EU; all sizes).
- LAW-07: appeals stay open for a configured window (Reporting and enforcement; EU; size-gated, adopted at all sizes).
- LAW-08: repeat posters of manifestly illegal content and repeat unfounded notifiers are suspended after a written warning (Reporting and enforcement; EU; size-gated).
- LAW-09: transparency report counts can be produced from the logs (Illegal content duties; EU; size-gated).
- LAW-10: statements of reasons can be exported for Transparency Database submission (Illegal content duties; EU; size-gated).
- LAW-11: monthly active recipients and enterprise size are tracked, with an alert before a threshold (Risk assessment; EU; all sizes).
- LAW-36: trusted flagger priority and the Article 25 and 28 duties can be switched on (Illegal content duties; EU; size-gated).
- LAW-37: systemic risk assessment, audit, and crisis response are planned for when the size requires them (Illegal content duties; EU; size-gated).

## United Kingdom
- LAW-12: a harms register per surface follows the regulator's method, covers the priority offence groups, and has re-run triggers (Risk assessment; UK; all sizes).
- LAW-13: a codes record and the deviation records exist (Risk assessment, Deviations; UK; all sizes).
- LAW-14: one named person is accountable for illegal content safety (Risk assessment; UK; all sizes).
- LAW-15: a children's access assessment exists per part of the service, with evidence for each negative conclusion (Risk assessment; UK; all sizes).
- LAW-16: where children are likely to access a part, a children's risk assessment exists and the named content is gated by age assurance (Risk assessment; UK; all sizes).
- LAW-17: CSEA content with a UK link is reported through the UK route as well (Illegal content duties; UK; all sizes).
- LAW-18: users can appeal content and account actions, and a human decides (Reporting and enforcement; UK; all sizes).
- LAW-38: categorised service duties are planned for when the product is categorised (Illegal content duties; UK; size-gated).

## United States
- LAW-19: on knowledge of CSAM, access is blocked, a report goes to the required route, and evidence is preserved (Illegal content duties; US; all sizes).
- LAW-20: the same flow covers child sex trafficking and online enticement (Illegal content duties; US; all sizes).
- LAW-21: an NCII removal page without an account collects the required fields and removes known identical copies (Illegal content duties; US; all sizes).
- LAW-22: removed NCII images are hashed to block re-upload, with request and action times logged (Illegal content duties; US; all sizes).
- LAW-23: the signup age screen refuses ages below the minimum. Where this law requires deletion, the personal data of an account confirmed below the minimum is deleted on discovery, except what law requires keeping, such as data under an active preservation hold, as MINOR-28 states (Minors; US; all sizes).
- LAW-24: every public safety claim maps to a metric that proves it (Illegal content duties; US; all sizes).
- LAW-25: a DMCA agent is registered and the takedown and counter-notice flow exists (Illegal content duties; US; all sizes).
- LAW-26: a jurisdiction register of minors' laws has a counsel review date (Minors; US; per each law's coverage test).

## Australia
- LAW-27: eSafety removal notices reach a monitored, registered contact, and a runbook times the response (Illegal content duties; Australia; all sizes).
- LAW-28: a self-assessment records whether the product is an age-restricted social media platform, with under-age account steps if so (Risk assessment, Minors; Australia; all sizes).
- LAW-29: a record names the industry code that applies and its risk tier (Risk assessment; Australia; all sizes).

## Canada
- LAW-30: the CSAM flow notifies the Canadian route for Canadian cases and preserves evidence (Illegal content duties; Canada; all sizes).

## Privacy where it touches safety
- LAW-32: a retention schedule covers reports, evidence, statements of reasons, appeals, and legal holds (Illegal content duties, Operations; EU and UK; all sizes).
- LAW-33: reporter identity stays hidden, and data requests are met within the cited response time (Reporting and enforcement, User-facing security; EU and UK; all sizes).
- LAW-34: an automated account termination offers human review and is marked automated (Reporting and enforcement; EU and UK; all sizes).
- LAW-35: a legitimate interests assessment for proactive moderation is recorded before launch (Operations; EU and UK; all sizes).
