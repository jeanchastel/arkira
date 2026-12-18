# Trust and Safety Standard

The harness-level trust and safety standard for social products. It covers harm between users: harassment, spam, scams, illegal content, unsafe contact, and the legal duties of a host of user content. Attacks on the product itself belong to the [security baseline](../security/security-baseline.md). New work follows this standard at design time, and audits judge against it. Findings are advisory, as with the [UX standard](./ux-standard.md). Nothing here fails a gate or blocks a merge. This standard is not legal advice. It names each legal duty and its source, and it says when to get counsel. It never says that a product is compliant. The per-market legal reference (deadlines, holds, thresholds) is pending counsel review; until it ships, confirm each legal value with counsel before launch in a market.

## Scope

The standard applies to any product where one user's content or actions reach another user. The product records its surfaces (profiles, posts, comments, DMs, groups, media, live audio or video) in the Safety section of its `DESIGN.md`. That section also records the markets, the user counts per market, the enterprise size, and the ages admitted.

Every rule ends with a tag: research file, check ID, and evidence grade. A rule that cites a LAW check also names its market and whether it binds at all sizes or is size-gated. The numbers stay in the LAW check, in the legal reference pending counsel review. The research files are [user-controls](./trust-safety-research/user-controls.md), [moderation-operations](./trust-safety-research/moderation-operations.md), [abuse-patterns](./trust-safety-research/abuse-patterns.md), [user-facing-security](./trust-safety-research/user-facing-security.md), and [minors](./trust-safety-research/minors.md). ENF and PRO numbers form one sequence across moderation-operations and abuse-patterns.

Grades: Standard (law, regulator code, court, NIST, OWASP), Research, Industry framework, Practitioner. Audit severity follows the consequence for users, not the grade. A claim the research marks [unverified] never becomes a rule. Markets: US first, then the EU, the UK, Canada, and Australia. Where the laws differ, the strictest one wins. Duties that protect users apply to every product from launch. Size-based duties apply only above the threshold that the cited LAW check states.

Links, not restated: safety copy and trust signals follow the Trust section of the [UX standard](./ux-standard.md). Moderator access follows [admin access and lens mode](../security/admin-access-and-lens-mode.md). Chat and its vendor moderation follow the [Stream skill](../skills/stream/SKILL.md). Do not use as a rule, for the reasons each research file gives: "Section 230 means no duties", "small services are exempt", an "I am an adult" checkbox as an adults-only gate, removal by report count alone, shadow bans with no record, Stream's block as enforcement, nudges in place of enforcement, and rate limits copied from another platform.

## Risk assessment

- Keep a harms register per surface in the `DESIGN.md` Safety section: harm, likelihood, severity, and control. Run it again on each change that LAW-12 names. `LAW-12 (pending counsel review); UK; all sizes; Standard`
- The register follows Ofcom's method and covers each priority offence group, including grooming, CSAM, and sextortion. `LAW-12 (pending counsel review), minors.md MINOR-23; UK; all sizes; Standard`
- Keep a codes record. It maps each applicable Ofcom code measure to its implementation, or records the alternative and why it is equivalent. `LAW-13 (pending counsel review), moderation-operations.md OPS-10; UK; all sizes; Standard`
- Record one named person who is accountable for illegal content safety. `LAW-14 (pending counsel review); UK; all sizes; Standard`
- Record a children's access assessment for each part of the service, with the evidence for each negative conclusion, and redo it when LAW-15 requires. `LAW-15 (pending counsel review); UK; all sizes; Standard`
- Where the access assessment finds children likely to access a part of the service, on an adults-only product too, record a children's risk assessment for that part and gate the content LAW-16 names behind the age assurance it requires. `LAW-16 (pending counsel review), minors.md MINOR-22; UK; all sizes; Standard`
- Record whether the product is an age-restricted social media platform under the test LAW-28 describes, and which industry code applies at which risk tier. `LAW-28, LAW-29 (pending counsel review); Australia; all sizes; Standard`
- Track EU monthly active recipients and enterprise size, and alert well before each threshold LAW-11 names. `LAW-11 (pending counsel review); EU; all sizes; Standard`

## User controls

A block, mute, or restriction decision counts only when the server route and RLS enforce it on every path that exposes the affected data or actions. A block that only hides content in the UI is a finding. `user-controls.md CTRL-06, CTRL-07, CTRL-12, moderation-operations.md ENF-06, ENF-07; Practitioner`

- Every post, comment, DM message, profile, and group has a report action that is easy to find and use, inside the chat view too. `user-controls.md CTRL-01; Standard`
- Product benchmark, not a legal threshold: the report action sits within two taps. `user-controls.md CTRL-01; Practitioner`
- Block works both ways. Neither party sees the other's content, profile, or membership lists, and neither can DM, mention, tag, invite, or follow the other. `user-controls.md CTRL-05; Practitioner`
- RLS enforces the block on every table that returns user content or profiles. A test proves that a blocked session reads zero rows. `user-controls.md CTRL-06; Practitioner`
- Every `security definer` function, service-role query, edge function, and API route that reads user content applies the same block predicate. Notifications, search, mention autocomplete, suggestions, and digests leave out blocked pairs. `user-controls.md CTRL-07, CTRL-08; Practitioner`
- Stream Chat blocks cover one-to-one channels only. The server syncs each block to Stream and refuses any channel that holds a blocked pair. `user-controls.md CTRL-09; Practitioner`
- The blocked user gets no notice. The block keeps prior history so the blocker can still report it, and block lists stay private. `user-controls.md CTRL-10, CTRL-11; Practitioner`
- Mute hides an account from the muter only, and the muted account never learns of it. `user-controls.md CTRL-12; Practitioner`
- Authors can hide replies and turn off comments per post. Users choose who can reply, mention, or tag them: everyone, people they follow, or nobody. `user-controls.md CTRL-14, CTRL-15, CTRL-23; Industry framework`
- One switch limits interactions for a chosen time: it hides comments, mentions, and DM requests from new or unconnected accounts. A harassment report offers it. `user-controls.md CTRL-16, CTRL-29; Practitioner`
- Muted words apply to feed, comments, notifications, and DM requests. Filters hide or collapse and never delete. `user-controls.md CTRL-17, CTRL-18; Research`
- A first DM from a non-connection goes to a requests inbox with no read receipt, and media stays hidden until acceptance. The default DM setting is "people I follow plus requests". `user-controls.md CTRL-19, CTRL-22, user-facing-security.md ACCT-40; Practitioner`
- Only the app server creates DM channels. It checks blocks, the recipient's DM setting, and sender rate limits first. A non-connection sends a small fixed number of messages before acceptance. `user-controls.md CTRL-20, CTRL-21; Practitioner`
- Members-only content never reaches logged-out viewers. It carries `noindex` and stays out of sitemaps. `user-controls.md CTRL-24; Practitioner`
- Before likely abusive text posts, the composer offers edit, post anyway, or cancel. The prompt never blocks the post. `user-controls.md CTRL-26; Research`
- One safety check page lists every current safety setting in plain words, with a preview of each effect. `user-controls.md CTRL-30; Research`

## Reporting and enforcement

- A report captures target, reason mapped to a policy rule, location, optional text, and a server snapshot. Name and email are optional for CSAM reports. `user-controls.md CTRL-02, moderation-operations.md RPT-06; EU; all sizes; Standard`
- Anyone can report without an account, including non-users affected by the content. For a private item, such as a post in a members-only group, the form accepts information that identifies it, and the item stays private. `LAW-01 (pending counsel review); EU and UK; all sizes; Standard`
- The reporter gets a receipt and then the decision with the redress options. `LAW-02 (pending counsel review), moderation-operations.md RPT-03; EU; all sizes; Standard`
- Reports on one target join one open case, and report count alone never removes content. Each reason maps to a priority band with a target response time. `moderation-operations.md RPT-01, RPT-02, abuse-patterns.md ENF-12; Industry framework`
- The reported user never sees the reporter's identity. `moderation-operations.md RPT-05, LAW-33 (pending counsel review); EU and UK; all sizes; Standard`
- Every restriction sends a statement of reasons, by the time LAW-03 sets: rule, facts, automation used, action, duration, and appeal route. Terms list prohibited content, tools, sanctions, and appeals. `LAW-03, LAW-04 (pending counsel review), moderation-operations.md ENF-02; EU; all sizes; Standard`
- Config defines the ladder: remove with notice, warn, limit a feature, suspend, ban. Zero-tolerance categories skip to ban. Other strikes expire after a set period. `moderation-operations.md ENF-01, ENF-05; Research`
- Suspension and ban hold on every write route and in RLS. Stream bans the user, and Clerk revokes the active sessions. `moderation-operations.md ENF-06; Practitioner`
- A feature limit, such as no DMs or no group posting, blocks only the affected actions on the server and in RLS. The account keeps its other features and its sessions. `moderation-operations.md ENF-07; Practitioner`
- Users can appeal an action on content or on their account. A human decides, and a successful appeal reverses the action and its strike. `LAW-18 (pending counsel review), moderation-operations.md ENF-04; UK; all sizes; Standard`
- Appeals stay open for the window LAW-07 sets. A different reviewer decides where staffing allows. `LAW-07 (pending counsel review), abuse-patterns.md ENF-23; EU; size-gated, adopted at all sizes; Standard`
- An automated account termination offers human review and marks the decision as automated. `LAW-34 (pending counsel review); EU and UK; all sizes; Standard`
- Suspend repeat posters of manifestly illegal content and repeat senders of unfounded notices, after a written warning. `LAW-08 (pending counsel review); EU; size-gated; Standard`

## Proactive safety

- Each account has a trust tier on the server that the client never sets. New-tier accounts get lower limits on posts, comments, DMs, links, media, mentions, and follows, per user and per IP. Promotion needs two independent signals. `abuse-patterns.md PRO-09, PRO-10, PRO-11, user-controls.md CTRL-28; Practitioner`
- Production Clerk keeps the suspicious signup challenge, Device Intelligence, and disposable email blocks on. Clerk per-IP signup limits need the Business plan, so the app adds write-side rate limits. `abuse-patterns.md PRO-19, PRO-22, PRO-24; Practitioner`
- A limit breach opens a case and shows a clear, non-revealing message. It is never a silent block. `moderation-operations.md PRO-06, abuse-patterns.md ENF-08; Practitioner`
- New-tier accounts post at most one external link per item, and links pass a URL reputation check. The same text sent to many recipients goes to review. `abuse-patterns.md PRO-13, PRO-14, PRO-15; Practitioner`
- A DM with a phone number, messaging handle, payment link, or crypto address shows the recipient a safety notice. `abuse-patterns.md PRO-17; Practitioner`
- A vetted vendor hash-matches uploads against known CSAM before other users see them. A match blocks the post, suspends the account, and starts the CSAM flow. `moderation-operations.md PRO-01, PRO-02, abuse-patterns.md PRO-39; Practitioner`
- Classifier hits go to review, except zero-tolerance categories. The log keeps model, version, score, and threshold. A person reviews a weekly sample, and the thresholds every six months. `moderation-operations.md PRO-04, PRO-05; Industry framework`
- CSAM detection tests use the vendor's test hashes or its documented test path only, so a disconnected integration fails the test. Other detection tests use benign images and their transformed copies. Do not adopt Perspective API, which shuts down on 2026-12-31. `moderation-operations.md PRO-07, PRO-08; Practitioner`
- Follower and member lists stay hidden from unconnected accounts unless the user opts in. Staff accounts carry a badge nobody else can get, and names close to a staff name fail at write time. `abuse-patterns.md PRO-30, PRO-31, PRO-33; Practitioner`
- The report menu has "private information about me" and "threatening to share my images". The second links to Take It Down and StopNCII. `abuse-patterns.md PRO-28, PRO-34; Practitioner`

## Illegal content duties

Deadlines, hold periods, size thresholds, reassessment triggers, effective dates, and per-market conditions come from the legal reference after counsel review. Each rule below states the engineering requirement and cites the LAW checks for the rest. Get counsel to confirm those checks before launch in a market.

These duties apply from launch, at the size the cited check sets. For a question about jurisdiction, or about one incident across markets, get counsel.

- On knowledge of CSAM, child sex trafficking, or enticement, block access. Report CSEA content through the route each served market requires, by its deadline, with priority for an immediate threat. `LAW-17, LAW-19, LAW-20, LAW-30 (pending counsel review); US, UK, and Canada; all sizes; Standard`
- Preserve each report and its evidence in restricted, access-logged storage for the hold each market sets, then delete or destroy it as that market requires. Where holds from two markets cover the same data, ask counsel before setting a deletion date. Staff never download, forward, or screenshot suspected CSAM. `LAW-17, LAW-19, LAW-30, LAW-32 (pending counsel review), moderation-operations.md OPS-06; US, UK, and Canada; all sizes; Standard`
- Publish an NCII removal request page that works without an account and accepts the fields LAW-21 lists. Remove the image and its known identical copies by the deadline LAW-21 sets. `LAW-21 (pending counsel review), abuse-patterns.md PRO-35; US; all sizes; Standard`
- Log each NCII request time, action time, and outcome. Alert well before the deadline, and hash removed images to block re-upload. `LAW-22 (pending counsel review), abuse-patterns.md ENF-16, ENF-17; US; all sizes; Standard`
- Act on an eSafety removal notice by the deadline LAW-27 sets, through a monitored contact registered with eSafety. `LAW-27 (pending counsel review); Australia; all sizes; Standard`
- Name a contact for EU terrorist content removal orders, and act on one at any hour, within the deadline counsel confirms. The legal reference has no LAW check for the TCO Regulation yet. `abuse-patterns.md PRO-40; EU; all sizes; Standard`
- Keep a runbook with an on-call owner for reporting threats to life or safety to law enforcement. Publish contact points, and appoint an EU legal representative where LAW-06 requires one. `LAW-05, LAW-06 (pending counsel review); EU; all sizes; Standard`
- Register a DMCA agent and run the takedown and counter-notice flow that LAW-25 describes. Every public safety claim maps to a metric that proves it. `LAW-24, LAW-25 (pending counsel review); US; all sizes; Standard`

Size-based duties. Capture the data from launch, and switch each duty on at the threshold its LAW check sets:

- Transparency reports and Transparency Database submissions. `LAW-09, LAW-10 (pending counsel review); EU; size-gated; Standard`
- Trusted flagger priority, and the interface and minors duties of DSA Articles 25 and 28. `LAW-36 (pending counsel review); EU; size-gated; Standard`
- Systemic risk assessment, audit, and crisis response. `LAW-37 (pending counsel review); EU; size-gated; Standard`
- Duties of a categorised service. `LAW-38 (pending counsel review); UK; size-gated; Standard`

## Operations

- Moderator access follows [admin access and lens mode](../security/admin-access-and-lens-mode.md). The server checks the moderator role on each action, and RLS limits moderation tables to moderators. `moderation-operations.md OPS-01, abuse-patterns.md ENF-24; Practitioner`
- An append-only audit log records every moderation action and every moderator view of DM content. No role can update or delete it. `moderation-operations.md OPS-02, abuse-patterns.md ENF-21; Practitioner`
- Moderators reach DM content only through a case linked to a report or a detection hit. `moderation-operations.md OPS-03, user-facing-security.md ACCT-41; Practitioner`
- The review UI blurs media and mutes audio by default, with reveal on click. This is a default, not proof of safety. `moderation-operations.md OPS-04; Research`
- A written escalation path names the on-call owner for CSAM, imminent harm, and NCII. `moderation-operations.md OPS-05; Practitioner`
- Each action records the policy version in force. The logs give counts of actions by rule and detection method, appeals, and reversals. `moderation-operations.md OPS-08, OPS-09; Industry framework`
- Log each law enforcement request: requester, legal basis, data produced, and dates. Preservation freezes data and discloses nothing. `moderation-operations.md OPS-07; US; all sizes; Standard`
- A retention schedule covers reports, evidence, statements of reasons, appeals, and legal holds. Record a legitimate interests assessment for proactive moderation before launch. `LAW-32, LAW-35 (pending counsel review); EU and UK; all sizes; Standard`

## User-facing security

- Production Clerk keeps breached-password rejection, user lockout, Device Trust, and enumeration protection on. Passwords have no composition rules or forced rotation. `user-facing-security.md ACCT-01, ACCT-02, ACCT-03, ACCT-04, ACCT-05; Standard`
- SMS is never the only second factor, and never the only recovery path for an account with MFA. `user-facing-security.md ACCT-06, ACCT-07; Standard`
- Staff, moderator, and admin accounts use a passkey or security key. The server checks it before admin routes render. `user-facing-security.md ACCT-10, ACCT-13; Standard`
- Prompt passkey or MFA enrolment at moments of high value. Do not force MFA on every consumer account. `user-facing-security.md ACCT-09, ACCT-12; Practitioner`
- Support never changes email, phone, or MFA on request alone. The recovery runbook needs a proof an attacker would not hold. `user-facing-security.md ACCT-15, ACCT-18; Standard`
- After a recovery or a change of email, phone, password, or MFA, notify every previous contact method with a "this was not me" lock. `user-facing-security.md ACCT-16, ACCT-25; Standard`
- Users see active sessions and can revoke them. A password change ends other sessions, and sensitive actions need reverification on client and server. `user-facing-security.md ACCT-20, ACCT-21, ACCT-23; Practitioner`
- Profile fields beyond name and avatar default to private or connections only. RLS enforces each privacy setting on every read path. `user-facing-security.md ACCT-26, ACCT-27; EU and UK; all sizes; Standard`
- Email and phone lookup is opt-in, and contact upload is opt-in with hashed identifiers only. `user-facing-security.md ACCT-29, ACCT-37; Research`
- Image metadata stripping, data export, and account deletion follow the [Personal data section of the security baseline](../security/security-baseline.md#personal-data).
- Location is off by default, and presence stays hidden from non-connections. `user-facing-security.md ACCT-36, ACCT-38, abuse-patterns.md PRO-29; Practitioner`
- Export and deletion meet the data request response time LAW-33 cites. Account deletion keeps data under an active preservation hold, and the deletion policy states what the product keeps for moderation and legal holds, and why. `user-facing-security.md ACCT-33, LAW-33 (pending counsel review); EU and UK; all sizes; Standard`

## Minors

Every product is adults only by default. The rules below the teen line apply only when the product admits minors.

- The neutral age screen asks for a full birth date with no hint or adult default. It refuses signups below the minimum age LAW-23 sets, or the product's own if higher, and blocks an immediate retry. `minors.md MINOR-05, MINOR-26, LAW-23 (pending counsel review); US; all sizes; Standard`
- The report menu has "this user may be under the minimum age", using the product's minimum age for the user's market. A credible signal of an age below it restricts the account until a stronger age check. `minors.md MINOR-07, MINOR-08; Practitioner`
- An account confirmed below the product's minimum age closes. Where LAW-23 requires deletion, delete its personal data on discovery, except what law requires the product to keep, such as data under an active preservation hold, and log the event without the child's data. `minors.md MINOR-09, MINOR-28, LAW-23 (pending counsel review); US; all sizes; Standard`
- A sexual context involving a minor always goes to the CSAM flow. `minors.md MINOR-11, abuse-patterns.md ENF-15; Standard`
- Record the minimum age and the age assurance method in a written decision. When an adults-only minimum rests on law or risk, use a method Ofcom lists as capable of being highly effective, not self-declaration. `minors.md MINOR-01, MINOR-02; UK and Australia; all sizes; Standard`
- A provider returns the age result only. The app never stores ID images or selfies. `minors.md MINOR-04; Practitioner`
- On any product, adults-only too: where the LAW-28 self-assessment finds it is an age-restricted social media platform, take reasonable steps to prevent users under the minimum age LAW-28 sets from creating or keeping accounts, including existing accounts. `LAW-28 (pending counsel review); Australia; all sizes; Standard`

Teen rules, only for a product that admits minors:

- Teen accounts are private by default. Adults cannot DM or request them unless the teen follows them first, enforced in RLS. `minors.md MINOR-12, MINOR-13; UK; all sizes; Standard`
- Teen accounts stay out of search and suggestions shown to unconnected adults. Location, contact upload, and live features are off. `minors.md MINOR-14, MINOR-15; UK; all sizes; Standard`
- Quiet hours are on, and autoplay and infinite feeds are off, by default. `minors.md MINOR-17; Practitioner`
- No targeted ads or behavioural profiling of teen data by default. `minors.md MINOR-18; EU and UK; all sizes; Standard`
- Parental tools never show message content and never replace safe defaults. The teen sees when supervision is on. `minors.md MINOR-19, MINOR-21; UK; all sizes; Standard`
- Record a GDPR DPIA covering age assurance, defaults, and data flows. `minors.md MINOR-24; EU and UK; all sizes; Standard`
- Keep a jurisdiction register of the minors' laws that apply, reviewed by counsel at the interval LAW-26 sets. `minors.md MINOR-29, LAW-26 (pending counsel review); US; per each law's coverage test; Standard`
- No users below the age COPPA protects without separate legal review and a full COPPA program. `minors.md MINOR-27; US; all sizes; Standard`

## Deviations

- Record each deviation in the `DESIGN.md` Safety section with a reason and a review date. `LAW-13 (pending counsel review); UK; all sizes; Standard`

No deviation waives a legal duty, a rule that cites a LAW check, or any rule in Illegal content duties. An audit skips a recorded deviation only when it waives none of these.
