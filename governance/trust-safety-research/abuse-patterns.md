# Trust and safety research: abuse patterns

Evidence for the Proactive safety and Reporting and enforcement rules in [trust-safety-standard.md](../trust-safety-standard.md). This file is reference only. Audits never load it.

The PRO and ENF check IDs below are drafts. A check becomes a rule only when the standard cites it. A claim marked [unverified] never becomes a rule. Rejected claims sit only in the "Do not use as a rule" list. ENF and PRO numbers continue the sequence in [moderation-operations.md](./moderation-operations.md): this file holds ENF-08 to ENF-25 and PRO-09 to PRO-41. The map at the end gives the report's original numbers.

Researched 2026-12-07. Scope: members-only community apps (feed, comments, DMs) and new public social apps on Next.js, Clerk, and Supabase Postgres with RLS. Markets: US, EU, UK, Canada, Australia.

## Summary

- Most abuse on a small or new social product arrives through three doors: new accounts, links, and DMs. Controls on those three doors carry most of the value.
- Friction tied to account age and earned trust (rate limits, link limits, DM gates) is the cheapest control that works at small scale. Discourse trust levels and Stack Overflow privileges are mature public models.
- Clerk already blocks a large share of bot signups (CAPTCHA, device checks, disposable email, subaddress blocking). Per-IP and per-domain signup limits need the Business plan, so the app must add its own write-side limits.
- Law now sets hard timelines: US TAKE IT DOWN Act (48-hour NCII removal, enforced since 2026-05-19), EU TCO Regulation (1-hour terrorist content removal orders), US 18 USC 2258A (report apparent CSAM to NCMEC).
- Hash matching is the standard control for known CSAM, NCII, and terrorist content. Small apps can get it through free vendor tools (Cloudflare CSAM scanning, StopNCII partner hashes) before they qualify for GIFCT.
- Grooming and sextortion share one product pattern: an unknown adult moves a young or isolated user into private DMs, then off-platform. Stranger-contact limits and DM friction are the documented controls.
- Every enforcement action needs a reason, a record, and an appeal path. The EU DSA (Arts 16, 17, 20, 23) and the UK OSA codes require this, and it also protects against false positives.

## Grading key

Standard = law, regulator code, NIST, or formal standard. Research = peer-reviewed or rigorous study. Industry framework = multi-company or professional body framework. Practitioner = vendor or platform docs, blogs. [unverified] = not checked against the primary source in this research pass.

## Core sources

| Source | URL | Date | Grade |
|---|---|---|---|
| EU Digital Services Act, Reg. (EU) 2022/2065 | <https://eur-lex.europa.eu/eli/reg/2022/2065/oj> | 2022-10-19, platform duties from 2024-02-17 | Standard |
| Ofcom Illegal Content Codes of Practice (user-to-user) | <https://www.ofcom.org.uk/online-safety/illegal-and-harmful-content/statement-protecting-people-from-illegal-harms-online> | Issued 2024-12-16, in force 2025-03-17 [unverified date] | Standard |
| Ofcom Additional Safety Measures statement (safety defaults for child users, anti-grooming) | <https://www.ofcom.org.uk/online-safety/illegal-and-harmful-content/online-safety-additional-safety-measures> | 2026 [unverified exact date] | Standard |
| US TAKE IT DOWN Act and FTC compliance guide | <https://www.ftc.gov/business-guidance/resources/complying-take-it-down-act> | Signed 2025-05-19, enforced 2026-05-19 | Standard |
| FTC blog: TAKE IT DOWN Act enforcement starts now | <https://ftc.gov/business-guidance/blog/2026/05/take-it-down-act-enforcement-starts-now-what-know-about-ftc-tida> | 2026-05 | Standard (regulator guidance) |
| 18 USC 2258A (provider reporting to NCMEC), as amended by REPORT Act | <https://www.law.cornell.edu/uscode/text/18/2258A> | REPORT Act signed 2024-05-07 | Standard |
| EU Terrorist Content Online Regulation (EU) 2021/784 | <https://eur-lex.europa.eu/eli/reg/2021/784/oj> | Applies from 2022-06-07 | Standard |
| Australia Online Safety Act 2021 and Basic Online Safety Expectations | <https://www.esafety.gov.au/industry/basic-online-safety-expectations> | 2022, amended 2024 [unverified] | Standard |
| GIFCT Hash-Sharing Database | <https://gifct.org/?p=2973> | Ongoing; 2025 annual report published 2026-05 | Industry framework |
| GIFCT membership criteria | <https://gifct.org/documents/12/GIFCT_IAC_Criteria_FINAL.pdf> | Undated | Industry framework |
| Tech Against Terrorism, TCAP and mentorship | <https://techagainstterrorism.org> | Ongoing | Industry framework |
| Tech Coalition Lantern (cross-platform child safety signal sharing) | <https://www.technologycoalition.org/lantern> | Launched 2023-11 [unverified] | Industry framework |
| Digital Trust and Safety Partnership, Safe Framework | <https://dtspartnership.org/safe-framework/> | 2021, updated [unverified] | Industry framework |
| OWASP Automated Threats to Web Applications (OAT-019 Account Creation, OAT-008 Credential Stuffing) | <https://owasp.org/www-project-automated-threats-to-web-applications/> | v1.2 [unverified] | Standard |
| StopNCII.org (adult NCII hashing) | <https://stopncii.org> | Ongoing | Industry framework |
| NCMEC Take It Down (minor intimate image hashing) | <https://takeitdown.ncmec.org> | Launched 2023 | Industry framework |
| Clerk Protect launch and protections overview | <https://clerk.com/changelog/2026-10-23-introducing-clerk-protect> and <https://clerk.com/docs/guides/protect/protections/overview> | 2026-10-23 | Practitioner |
| Discourse trust levels | <https://blog.discourse.org/2018/06/understanding-discourse-trust-levels/> | 2018 | Practitioner |
| Stack Overflow privileges | <https://stackoverflow.com/help/privileges> | Ongoing | Practitioner |
| Katsaros, Yang, Fratamico, "Reconsidering Tweets: Intervening during Tweet Creation Decreases Offensive Content", ICWSM | <https://ojs.aaai.org/index.php/ICWSM/article/view/19308> | 2022 | Research |
| Kumar, Hamilton, Leskovec, Jurafsky, "Community Interaction and Conflict on the Web", WWW | <https://dl.acm.org/doi/10.1145/3178876.3186141> | 2018 | Research |
| Snyder et al., "Fifteen Minutes of Unwanted Fame: Detecting and Characterizing Doxing", IMC | <https://dl.acm.org/doi/10.1145/3131365.3131385> | 2017 | Research |
| Cao et al., "Aiding the Detection of Fake Accounts in Large Scale Social Online Services" (SybilRank), NSDI | <https://www.usenix.org/conference/nsdi12/technical-sessions/presentation/cao> | 2012 | Research |
| FTC Consumer Sentinel Data Book 2024 | <https://www.ftc.gov/reports/consumer-sentinel-network-data-book-2024> | 2025-03 | Standard (regulator data) |
| FBI IC3 Internet Crime Report 2024 | <https://www.ic3.gov/AnnualReport/Reports/2024_IC3Report.pdf> | 2025-04 | Standard (government data) |
| Thorn and NCMEC, "Trends in Financial Sextortion" | <https://www.thorn.org/research/library/financial-sextortion/> | 2024-06 [unverified] | Research |

## Cross-cutting: the new-account trust ladder

How it shows up: on a small product, nearly every spam wave, scam campaign, and brigade uses fresh accounts. Established members almost never spam.

Industry practice: Discourse gives new users trust level 0, which limits links, images, attachments, mentions, and DMs until the user has read and posted for a while. Stack Overflow gates actions on reputation earned from peers. Both models are public and well tested.

Signals: account age; verified email or phone; posts or comments that received no reports; time spent reading; reactions received from established members; invite source.

Candidate checks:
- **PRO-09** Every account has a server-side trust tier stored in Postgres (for example `new`, `basic`, `trusted`, `staff`). RLS policies or server actions read it. The client never sets it.
- **PRO-10** New-tier accounts get lower write limits than trusted accounts on posts, comments, DMs, reactions, follows, and reports. The server enforces limits per user and per IP, not the UI.
- **PRO-11** Promotion from `new` needs at least two independent signals (for example, account age plus engagement with no upheld reports). A single action never promotes.
- **PRO-12** Demotion is automatic when a report against the user is upheld, and the user sees which privileges they lost.
- **ENF-08** Every rate-limit or trust-tier refusal returns a clear, non-revealing message and writes an event row (user, action, rule, time) for review.

## Spam

How it shows up: link drops in comments, keyword-stuffed profiles, mass DMs with the same link, and reply spam under popular posts. Members-only apps see it through compromised accounts or invite abuse.

Signals: posts with links from new accounts; same text or URL across many users; high message fan-out to non-connections; link domains seen on blocklists; bursts within seconds of signup.

Controls that work: per-tier rate limits, link limits for new accounts, duplicate-content detection, URL reputation checks, and a quarantine (shadow review) queue. The DSA Art 23 requires platforms to suspend users who frequently provide manifestly illegal content, after a warning.

Candidate checks:
- **PRO-13** New-tier accounts cannot post external links, or can post at most one per item, until promoted. Links render with `rel="nofollow ugc noopener"`.
- **PRO-14** The server hashes normalized post and DM text. Identical or near-identical content sent to many recipients in a short window goes to review.
- **PRO-15** The server checks outbound links against a URL reputation source (for example Google Safe Browsing or an equivalent) at write time, and refuses blocked domains.
- **ENF-09** Repeat spam leads to warning, then temporary suspension, then ban. The record of each step holds the evidence item IDs.

## Scams and fraud (romance, investment, impersonation)

How it shows up: an account builds rapport in DMs, then moves the target to WhatsApp, Telegram, or a crypto platform. Investment and "pig butchering" scams combine romance with fake trading sites. FTC data puts 2024 reported consumer fraud losses above USD 12.5 billion, with investment scams the largest category at about USD 5.7 billion [unverified figures, check the Data Book]. FBI IC3 reported about USD 16.6 billion in 2024 losses [unverified].

Signals: early request to move off-platform; phone numbers, messaging handles, or crypto wallet addresses in DMs; fresh accounts with stock or AI-generated photos; many outbound first DMs with few replies; profile claims of military, medical, or oil-rig work (known romance scam scripts per FTC consumer alerts [unverified]).

Controls that work: DM gating for new accounts; in-DM safety notices when off-platform contact details or payment terms appear; a one-click report that includes the conversation context; reverse image checks on profile photos at scale is costly and optional.

Candidate checks:
- **PRO-16** New-tier accounts cannot start DMs with users who do not follow them or share a group, or have a low daily cap on new DM threads.
- **PRO-17** When a DM contains a phone number, external messaging handle, payment link, or crypto address, the recipient sees a contextual safety notice. The message is not blocked by default.
- **PRO-18** The DM report flow captures the reported message plus a bounded window of prior messages in the thread, with the reporter's consent shown in the UI.
- **ENF-10** Upheld fraud reports remove the account and all its open DM threads from recipients' inboxes, with a notice to recipients that the platform removed the sender for fraud.

## Fake and sock-puppet accounts

How it shows up: one person runs several accounts to upvote themselves, evade bans, or fake consensus. In a small community this distorts votes and polls fast.

Signals: shared device or IP across accounts; accounts created in sequence; accounts that only interact with each other; matching writing style; same payment instrument or invite chain. SybilRank-style graph research shows fake accounts cluster with weak links to the honest graph (Cao et al. 2012).

Controls that work: one verified email or phone per account; Clerk subaddress and disposable email blocking; device signals; invite trees that link new accounts to inviters; votes from new-tier accounts carry low or no weight.

Candidate checks:
- **PRO-19** Clerk "Block email subaddresses" and "Block disposable email addresses" are on in production.
- **PRO-20** Votes, likes, and poll answers from new-tier accounts do not count toward ranking or public totals until promotion.
- **PRO-21** Each account records signup IP, user agent, and Clerk session metadata in a restricted table readable only by staff roles, with a stated retention period.
- **ENF-11** Ban evasion (a new account linked to a banned user by device, identifier, or invite chain) leads to removal of the new account without a fresh warning cycle.

## Bot signups

How it shows up: scripted signups to seed spam, farm referral rewards, or pump SMS verification costs (SMS pumping).

Clerk out of the box (verified 2026-12-07): CAPTCHA challenge for suspicious signups (all plans, on for new apps); Device Intelligence checks (all plans, on for instances created on or after 2026-10-27); minimum ClerkJS version; subaddress and disposable email blocking; identifier blocklist (Pro or higher); account lockout after failed attempts; user enumeration protection. Business plan only: block VPN, Tor, proxy, and hosting networks; residential proxy challenge; country block or allow lists; per-IP, per-domain, and shared-infrastructure hourly signup limits; risky email domain blocking. Clerk also rate-limits signup and signin requests on every plan.

Candidate checks:
- **PRO-22** Production Clerk instances keep "Challenge suspicious sign-ups" and "Require Device Intelligence checks" on. Custom signup flows include the CAPTCHA widget DOM node.
- **PRO-23** If the product uses SMS verification, it restricts SMS to the countries it serves, to limit SMS pumping cost.
- **PRO-24** On plans without Clerk per-IP signup limits, the app adds its own rate limit on the first profile or first post write per IP and per device.

## Coordinated harassment and brigading

How it shows up: users from another community, or a group chat, pile onto one member's posts or DMs. Kumar et al. (2018) found that on Reddit a small share of communities start most inter-community conflicts, and the attackers are often a small, highly active group.

Signals: spike in replies or reports on one user's content from accounts with no prior interaction; many new accounts arriving through one referrer link; mass reporting of one target (report brigading).

Controls that work: per-target throttles on replies and DMs from non-connections; "limit interactions" or "crowd control" modes that hide replies from new or non-connected accounts (Reddit Crowd Control and Instagram Limits are public examples [Practitioner, unverified details]); pre-posting nudges. Katsaros et al. (2022) found that prompting users to reconsider likely offensive replies led a meaningful share to revise or delete them and reduced later offensive replies.

Candidate checks:
- **PRO-25** Users can turn on a temporary mode that hides replies, mentions, and DM requests from accounts that are new or not connected to them.
- **PRO-26** The system detects a reply or mention spike on one target from unconnected accounts and auto-enables the limit mode, telling the target and moderators.
- **PRO-27** Users can block and mute. Block stops the blocked account from viewing the blocker's profile and content, replying, mentioning, or sending DMs, and RLS enforces it on every read path.
- **ENF-12** The system groups mass-report events on one target into one case. Reports do not auto-remove content by count alone.

## Doxxing

How it shows up: posting a member's home address, workplace, phone number, real name behind a pseudonym, or family details, often during a harassment campaign. Snyder et al. (2017) found doxing files commonly include addresses, phone numbers, and family members, and target accounts saw more abuse after release.

Signals: posts with street address or phone patterns naming another member; screenshots of identity documents; reports tagged as private information.

Candidate checks:
- **PRO-28** The report menu has a "private information about me" reason. These reports go to the top of the queue and the item is hidden pending review.
- **PRO-29** Uploaded images have EXIF and GPS metadata stripped on the server before storage or display.
- **ENF-13** Confirmed doxxing leads to immediate removal of the content and suspension of the poster, with no warning step.

## Impersonation

How it shows up: copying a member's or moderator's name and photo to scam their contacts, or posing as staff in DMs to phish credentials.

Signals: display name or avatar close to an existing account, especially staff; new account DMing the impersonated user's followers; "support" language in DMs.

Candidate checks:
- **PRO-30** Staff and moderator accounts carry a visible badge that ordinary users cannot get. Staff never ask for passwords or codes in DMs, and the UI says so.
- **PRO-31** Display names that closely match a staff account or a verified account fail or get a flag at write time.
- **PRO-32** Any verification badge states what the platform verified (for example "identity verified" or "staff"), and the platform publishes the criteria.
- **ENF-14** The impersonation report flow lets the impersonated person or their agent report without having an account.

## Sextortion

Level of detail: product signals and controls only.

How it shows up: an offender, often posing as a peer, builds trust, obtains an intimate image, then threatens to share it unless paid. Thorn and NCMEC research reports that financial sextortion mainly targets teenage boys, moves fast, and often begins on social platforms before moving to messaging apps [unverified detail].

Signals: new account with few connections sending many first DMs; quick requests to switch apps; requests for images; later, payment demands, gift card or crypto mentions, and threats referencing the victim's followers or contacts.

Controls that work: hide follower and friend lists from non-connections (offenders use them as leverage); DM limits from strangers; in-chat safety notices; fast report paths with "someone is threatening me" as a reason; links to NCMEC Take It Down (minors) and StopNCII (adults).

Candidate checks:
- **PRO-33** Follower, following, and member lists are not visible to accounts the user is not connected with, unless the user opts in.
- **PRO-34** The report menu includes "threatening to share my images" and the confirmation screen links to Take It Down and StopNCII with plain guidance.
- **ENF-15** Any report involving a minor and sexual content follows the CSAM and NCMEC rule (ENF-19), not handled as ordinary harassment.

## Non-consensual intimate imagery (NCII)

How it shows up: an ex-partner or harasser posts or DMs intimate images, including AI-generated ones.

Law: US TAKE IT DOWN Act requires covered platforms to run a notice-and-removal process and remove the image and known identical copies within 48 hours of a valid request. The FTC began enforcing on 2026-05-19; civil penalties are USD 53,088 per violation. The notice must be clear and conspicuous. UK OSA treats intimate image abuse as priority illegal content. Australia's eSafety image-based abuse scheme issues removal notices with 24-hour deadlines [unverified period]. Canada Criminal Code s.162.1 criminalizes distribution.

Candidate checks:
- **PRO-35** A public, plain-language NCII removal request page has a link in the footer and the report menu. A requester does not need an account.
- **ENF-16** Staff act on valid NCII requests within 48 hours, with a timer and an alert at 24 hours. The system records request time, action time, and outcome.
- **ENF-17** On removal, the system stores a perceptual hash (for example PDQ) of the removed image and blocks re-upload of matches.
- **PRO-36** The product evaluates StopNCII hash matching when it hosts user images at scale.

## Grooming signals

Level of detail: product signals and controls only. Applies to any product that admits users under 18, or where minors may be present despite an adults-only policy.

Product signals: an adult account contacting many young accounts with no shared group; repeated first DMs to accounts flagged as minors; requests to move off-platform; gifting or offers of money; requests for secrecy; age gap disclosed in profile. Lantern lets member companies share signals about accounts that violate child safety policies across platforms.

Controls in regulator codes: Ofcom's Illegal Content Codes say services at risk of grooming should stop strangers from contacting children, keep child accounts out of connection suggestions, and hide child accounts' connection lists. The 2026 additional measures add "safety defaults for child users" for high-risk and large medium-risk services [unverified detail].

Candidate checks:
- **PRO-37** Accounts known or estimated to be minors do not appear in "people you may know" and search results shown to adults who are not connected to them.
- **PRO-38** Adults cannot start DMs with minor accounts unless an existing connection the minor accepted exists (see MINOR rules).
- **ENF-18** Any account flagged for contacting multiple minor accounts with no shared connection goes to human review before further DMs send.

## CSAM duty (all products)

Law: US providers must report apparent CSAM to NCMEC's CyberTipline once they know of it (18 USC 2258A). The REPORT Act (2024) extended evidence preservation to one year and added child sex trafficking and enticement to reportable categories [unverified scope]. EU and UK law impose parallel duties.

Candidate checks:
- **ENF-19** Staff can report apparent CSAM to NCMEC from the moderation tool. The tool removes the content from view, preserves it in restricted storage for the legal period, and never viewed further than needed.
- **PRO-39** The server matches image uploads against a known-CSAM hash list (for example Cloudflare's CSAM Scanning Tool or PhotoDNA through an approved program) before they become visible.

## Hate and violent extremism

How it shows up: recruitment content, livestream clips of attacks, slurs and coded symbols, and links to off-platform propaganda.

Industry practice: GIFCT runs a Hash-Sharing Database of perceptual hashes for known terrorist and violent extremist content; only members can use it. Membership requires criteria such as public policies, transparency reporting, and civil society engagement. Tech Against Terrorism mentors small platforms toward membership, and TCAP URLs tied to UN-sanctioned entities feed the database. GIFCT also runs a Content Incident Protocol for live attacks [unverified details].

Law: the EU TCO Regulation requires removal within one hour of a removal order from a competent authority. The DSA requires a notice-and-action mechanism and statements of reasons.

Candidate checks:
- **PRO-40** The product names a point of contact for EU TCO removal orders and can act on one within one hour, including outside business hours.
- **PRO-41** The product records its path to GIFCT membership or a hash-matching vendor once it hosts public user media.
- **ENF-20** Staff remove content that matches a terrorist hash list and preserve it for the legal period. They review the uploader for a ban.

## Enforcement process (applies to all patterns)

DSA duties for hosting services and platforms: Art 16 notice and action, Art 17 statement of reasons to the affected user, Art 20 internal complaint handling for at least six months after a decision, Art 23 suspension for misuse. Note: DSA Art 19 exempts micro and small enterprises from Arts 20 to 28 (except Art 24(3)), so a small EU-facing app still owes Arts 16 and 17 but not the internal complaint system. Ofcom's codes also expect a content moderation function, a complaints process, and terms that explain enforcement.

Candidate checks:
- **ENF-21** Every moderation action records actor, target, rule broken, evidence IDs, action, and time in an append-only table that ordinary users cannot read.
- **ENF-22** The affected user receives a statement of reasons naming the rule, the action, whether automation took part, and how to appeal.
- **ENF-23** Users can appeal a removal or suspension. A different reviewer from the original decider handles the appeal where staffing allows.
- **ENF-24** Moderators can act on content and accounts without database access, through an admin tool gated by a staff role that RLS checks.
- **ENF-25** The reporter gets an acknowledgement and then the outcome.

## Do not use as a rule

- Specific numeric rate limits from any one platform. Tune per product and record the chosen values.
- Fraud loss figures from FTC or IC3 as thresholds. They motivate controls; they do not set them.
- "Reverse image search every avatar." Costly, privacy-sensitive, and unproven at small scale.
- Automatic removal triggered by report count alone. It invites report brigading.
- Shadow bans with no record or appeal. They conflict with DSA Art 17 statements of reasons.
- Text classifiers for grooming built in-house. Use vendor or consortium tools, and only with legal review.
- GIFCT membership as a launch requirement. It is a maturity goal; small apps usually start with vendor hashing.
- Any claim marked [unverified] above until checked against the primary source.

## Check ID map

The report numbered its checks PRO-01 to PRO-33 and ENF-01 to ENF-18. Those numbers collided with moderation-operations.md, so this file renumbers them. Add 8 to an old PRO number and 7 to an old ENF number.

| Old | New |
|---|---|
| PRO-01 to PRO-33 | PRO-09 to PRO-41 |
| ENF-01 to ENF-18 | ENF-08 to ENF-25 |
| ENF-12 (CSAM report), cited by minors.md MINOR-11 | ENF-19 |
