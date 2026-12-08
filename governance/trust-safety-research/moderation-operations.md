# Trust and safety research: moderation operations

Evidence for the Reporting and enforcement, Proactive safety, and Operations rules in [trust-safety-standard.md](../trust-safety-standard.md). This file is reference only. Audits never load it.

The RPT, ENF, PRO, and OPS check IDs below are drafts. A check becomes a rule only when the standard cites it. A claim marked [unverified] never becomes a rule. Rejected claims sit only in the "Do not use as a rule" list. ENF and PRO numbers form one sequence with [abuse-patterns.md](./abuse-patterns.md): this file holds ENF-01 to ENF-07 and PRO-01 to PRO-08.

Research date: 2026-12-07. Scope: members-only community app (feed posts, comments, DMs, groups) on Next.js, Clerk, Supabase Postgres with RLS, and Stream Chat; adults-only by default; public social apps to follow. Assumes a team of one to three people doing moderation part-time.

## Summary

1. A few duties apply at any size. US providers must report apparent CSAM to NCMEC and preserve it for 1 year (18 U.S.C. 2258A, as amended by the REPORT Act 2024). The TAKE IT DOWN Act requires removal of non-consensual intimate images within 48 hours of a valid request; FTC enforcement began 19 May 2026. EU hosting providers owe notice-and-action and statements of reasons (DSA Arts. 16 and 17) regardless of size.
2. Micro and small EU platforms are exempt from DSA internal complaint handling, transparency reports, and most Section 3 duties (Arts. 15 and 19). UK Ofcom codes require a content moderation function, swift takedown, and an accessible complaints process from all services. Heavier measures scale with size and risk.
3. Hash matching for known CSAM is free or low-cost for vetted small platforms (Microsoft PhotoDNA Cloud Service, Meta PDQ plus Hasher-Matcher-Actioner). Thorn Safer pricing is custom and unpublished.
4. Classifier options with published pricing: OpenAI omni-moderation is free; Hive lists $3.00 per 1,000 images and $0.50 per 1,000 text requests; Stream moderation lists $2 per 1,000 messages and $4 per 1,000 images at entry tier. Google's Perspective API stops on 31 Dec 2026 and no product may adopt it.
5. Enforcement evidence: warnings cut hateful posting by up to 10% for about a week; community bans cut hate speech by remaining users by at least 80% on Reddit; removal explanations go with fewer future removals. The evidence supports graduated ladders with notice; zero-tolerance categories skip the ladder.
6. Moderator wellbeing evidence gives mixed results. Grayscale helped in one live study; blur hindered work there; a 2026 simulation found neither reduced immediate harm. Opt-in reveal and exposure limits are practice, not proven rules.
7. Main gaps: Ofcom PDFs refused automated fetches; NCMEC hash list eligibility for small ESPs is not published; no small-team staffing benchmark exists.

## Source grades

- **Standard**: law or regulator code.
- **Research**: peer-reviewed or rigorous study.
- **Industry framework**: TSPA, DTSP, Santa Clara, Tech Coalition, Ofcom code measures used as a benchmark.
- **Practitioner**: platform docs, vendor docs, blogs, press reports.
- [unverified]: not confirmed against a primary source during this research.

## 1. Legal baseline for a small team

### 18 U.S.C. 2258A and the REPORT Act
- URL: <https://www.law.cornell.edu/uscode/text/18/2258A> ; REPORT Act, Pub. L. 118-59: <https://www.congress.gov/118/plaws/publ59/PLAW-118publ59.htm>
- Date: REPORT Act signed 7 May 2024.
- Grade: Standard (US).
- Findings: a provider with actual knowledge of apparent CSAM must report to the NCMEC CyberTipline as soon as reasonably possible. The REPORT Act extended the preservation period in 2258A(h) from 90 days to 1 year, allowed voluntary longer preservation, and added a method-of-preservation requirement tied to NIST cybersecurity guidance (within 1 year of enactment). It also widened reportable conduct to include child sex trafficking and enticement [unverified exact scope]. Section 2258A(f) states no duty to monitor or search.
- Relevance: a report, preservation, and restricted-storage path is mandatory even with zero proactive detection.

### TAKE IT DOWN Act
- URL: <https://www.ftc.gov/business-guidance/resources/complying-take-it-down-act> ; <https://www.ftc.gov/news-events/news/press-releases/2026/05/ftc-begins-enforcing-take-it-down-act>
- Date: signed 19 May 2025; compliance and enforcement from 19 May 2026.
- Grade: Standard (US).
- Findings: covered platforms (social, messaging, image or video sharing) must publish a removal request process, remove reported non-consensual intimate images within 48 hours of a valid request, and make reasonable efforts to remove known identical copies. Civil penalty $53,088 per violation. FTC runs a public complaint site.
- Relevance: needs its own intake form, clock, and copy-matching step (hash the reported file, match uploads against it).

### 18 U.S.C. 2703(f) and 2702
- URL: <https://www.law.cornell.edu/uscode/text/18/2703> ; <https://www.law.cornell.edu/uscode/text/18/2702>
- Grade: Standard (US).
- Findings: on a government request, a provider must preserve records for 90 days, renewable for another 90. Section 2702 limits voluntary disclosure of contents and allows emergency disclosure where the provider believes in good faith that danger of death or serious physical injury requires it.
- Relevance: preservation must freeze data in place without disclosing it; disclosure needs legal process except in emergencies.

### EU Digital Services Act
- URL: <https://eur-lex.europa.eu/eli/reg/2022/2065/oj> ; Commission Q&A: <https://digital-strategy.ec.europa.eu/en/faqs/digital-services-act-questions-and-answers>
- Date: applies to all providers from 17 Feb 2024.
- Grade: Standard (EU).
- Findings:
  - Arts. 11 and 12: points of contact for authorities and users. All sizes.
  - Art. 14: terms must describe moderation policies, procedures, and tools, including algorithmic decision-making and human review. All sizes.
  - Art. 15: annual transparency report. Micro and small enterprises exempt.
  - Art. 16: notice-and-action mechanism; confirm receipt and notify the notifier of the decision. All hosting providers.
  - Art. 17: statement of reasons to the affected user for removals, demotions, suspensions, and monetisation limits. Must state the facts, whether automation was used, the legal or contractual ground, and redress options. All hosting providers.
  - Art. 18: notify law enforcement of suspected criminal offences involving a threat to life or safety. All hosting providers.
  - Section 3 (Arts. 20 to 28: internal complaints, out-of-court settlement, trusted flaggers, misuse suspensions, transparency database, dark patterns, minors) does not apply to micro or small platforms (Art. 19), except Art. 24(3). Micro: under 10 staff and under EUR 2m turnover or balance sheet; small: under 50 staff and under EUR 10m.
- Relevance: build Art. 16 and 17 flows from day one; internal appeals are good practice even where exempt.

### UK Online Safety Act: Ofcom Illegal Content Codes (user-to-user)
- URL: <https://www.ofcom.org.uk/online-safety/illegal-and-harmful-content/codes-of-practice> ; draft amendments No. 3: <https://www.gov.uk/government/publications/updates-to-the-illegal-content-and-protection-of-children-codes-of-practice/draft-amendments-no-3-to-the-illegal-content-codes-of-practice-for-user-to-user-services>
- Date: in force 17 Mar 2025; consolidated amendments in force 2 Nov 2026; draft amendments No. 3 submitted 16 Nov 2026.
- Grade: Standard (UK); Industry framework as a benchmark.
- Findings:
  - All services: a content moderation function that reviews suspected illegal content and takes it down swiftly (ICU C1, C2) [unverified numbering]; enabling complaints with an easy-to-use system (ICU D1, D2); a written record of measures adopted.
  - Large or multi-risk services: internal content policies, performance targets, prioritisation, resourcing, and moderator training [unverified numbering C3 to C8]; content appeal targets (D8).
  - CSAM hash matching (C9) applies to services at high risk of image-based CSAM with more than 700,000 monthly UK users, file-storage and sharing services, and (per draft No. 3) services mainly hosting regulated pornography. Draft new C13 adds terrorism hash matching for visual-content services at high risk with over 700,000 monthly UK users or large services at medium or high risk. C13 requires review of precision and recall at least every six months with written records, human review of a proportionate sample, and quality and security standards for hash sets.
  - Draft new C4A (all services): when a provider reverses an illegal-content decision outside an appeal, it must restore and correct as for a successful appeal.
- Relevance: a small UK-facing service is likely below the C9 threshold, but the C13 precision-recall review and sampling rules are a sound benchmark for any automated action.

## 2. Content policy writing

- **TSPA Curriculum, "Creating and Enforcing Policy" and "Content Moderation and Operations"** (Industry framework): <https://www.tspa.org/curriculum/ts-fundamentals/> . Covers separating public community guidelines from internal enforcement guidelines, setting up teams, quality assurance, appeals, metrics, and transparency reports.
- **Santa Clara Principles 2.0, foundational principle on understandable rules** (Industry framework): <https://santaclaraprinciples.org/> (Dec 2021). Rules must be clear and precise, with detail on what the rules prohibit and the enforcement consequences, and disclosure of automated tools.
- **DSA Art. 14** (Standard): terms must explain moderation in clear, plain language.
- Practice across platforms (Practitioner): platforms organise policies by harm category, each with a definition, examples of violating and non-violating content, severity tier, and default action. Internal guidelines carry edge cases and a version number. Each decision then traces to the policy version in force.

## 3. Enforcement ladders

### Platform practice
- **Mastodon** (Practitioner): <https://docs.joinmastodon.org/admin/moderation/> . Per-account actions: warn, mark sensitive, freeze, limit (silence), suspend; domain-level limit and reject media. Appeals for mastodon.social accepted within 30 days, target 5 business days, one further email appeal: <https://help.joinmastodon.org/article/20-moderation-decisions-and-appeals> .
- Hachyderm (Practitioner): warn, freeze, and suspend are most common; limit and delete posts less so: <https://community.hachyderm.io/docs/moderation/actions-and-appeals/> .
- Larger platforms use strike systems with strikes expiring over time [unverified specifics per platform].

### Research
- **Yildirim, Nagler, Bonneau, Tucker, "Short of Suspension", Perspectives on Politics, 2023** (Research): <https://doi.org/10.1017/S1537592721002589> . Warnings cut the ratio of hateful tweets by up to 10% after a week; effect fades; legitimate framing helped somewhat.
- **Chandrasekharan et al., "You Can't Stay Here: The Efficacy of Reddit's 2015 Ban Examined Through Hate Speech", CSCW 2017** (Research): <https://experts.illinois.edu/en/publications/you-cant-stay-here-the-efficacy-of-reddits-2015-ban-examined-thro/> . Remaining users from banned communities cut hate speech by at least 80%; many accounts left; receiving communities did not see more hate speech.
- **Jhaver, Bruckman, Gilbert, "Does Transparency in Moderation Really Matter?", CSCW 2019** (Research): <https://dl.acm.org/doi/10.1145/3359252> . Removal explanations on Reddit were associated with lower odds of future removals [unverified effect size; finding as summarised by authors].
- **Jhaver et al., "Evaluating the Effectiveness of Deplatforming as a Moderation Strategy on Twitter", CSCW 2021** (Research): <https://dl.acm.org/doi/10.1145/3479525> . Deplatforming three influencers reduced conversation about them and the toxicity of their supporters [unverified exact magnitudes].

### Implications
- Graduated ladder for most categories: content removal with notice, then warning, then feature limit (no DMs, no posting in groups, read-only), then temporary suspension, then permanent ban.
- Severity overrides the ladder: CSAM, credible threats of violence, non-consensual intimate images, sextortion, and doxxing go straight to removal and suspension or ban, with reporting where the law requires.
- Every action carries a reason that names the rule, because explanations correlate with better later behaviour and DSA Art. 17 requires it.

## 4. Report intake, queue design, prioritisation

- **DSA Art. 16** (Standard): notices must allow a sufficiently precise, substantiated explanation, the exact location (URL), the notifier's name and email (except for CSAM notices), and a good-faith statement. Provider must confirm receipt and inform the notifier of the decision.
- **Ofcom ICU D** (Standard): complaints systems for all services; large or multi-risk services set targets and prioritise [unverified detail].
- **TSPA curriculum** (Industry framework): teams organise queues by harm type and severity with SLAs, and quality assurance samples decisions.
- **Stream moderation dashboard** (Practitioner): <https://getstream.io/chat/docs/moderation/> . Provides a review queue for flagged chat messages, users, and AI-flagged content, with actions such as delete, ban, and mark reviewed.
- **Reddit Harassment Filter** (Practitioner, 2024): <https://www.theregister.com/2024/03/07/reddit_introduces_aipowered_harassment_filter/> . Model flags go to the mod queue with a reason tag; human makes the call.
- Practice pattern for a small team (Practitioner, synthesis):
  - One queue with priority bands, not many queues. P0: child safety, imminent harm, NCII (minutes to hours). P1: threats, doxxing, hate, targeted harassment (same day). P2: spam, nudity outside allowed spaces, civility (within days).
  - Deduplicate by target: many reports on one item become one case with a report count.
  - Route by reason the reporter chose and by classifier labels; raise priority on report velocity or reporter trust.
  - Show the moderator the reported item, surrounding context, the author's prior actions, and related reports on one screen.

## 5. Proactive detection

### Hash matching (known content)
- **Microsoft PhotoDNA Cloud Service** (Practitioner): <https://www.microsoft.com/en-us/photodna/cloudservice> ; terms: <https://www.microsoft.com/en-us/photodna/termsofuse> . Free to qualified organisations after third-party vetting; REST API; internal use only; Microsoft decides eligibility; may report to NCMEC through the API.
- **Meta PDQ, TMK+PDQF, and Hasher-Matcher-Actioner (HMA)** (Practitioner): <https://github.com/facebook/ThreatExchange> . Open-source (BSD) photo and video perceptual hashes (released Aug 2019) and a deployable matching service that connects to hash sources such as ThreatExchange. A cloud-agnostic successor, Open Media Match, is in progress [unverified status].
- **Thorn Safer** (Practitioner): <https://www.thorn.org/solutions/for-platforms/> . Safer Essential (Nov 2023, API with cryptographic and perceptual hashing and access to known-CSAM hash lists), Safer Match, and Safer Predict (classifiers for new CSAM and text-based exploitation). Pricing custom by contract; not published (AWS Marketplace listing: <https://aws.amazon.com/marketplace/pp/prodview-dfwekn4bx4ake>).
- **NCMEC hash sharing** (Practitioner): API docs <https://hashsharing.ncmec.org/npo> . Separate industry and NGO hash lists; NGO list exceeds 5 million triple-vetted hashes per Google. Eligibility and cost for small ESPs not published [unverified].
- **Tech Coalition Lantern** (Industry framework): <https://technologycoalition.org/> . Cross-platform signal sharing on child-safety violations since Nov 2023, built on ThreatExchange. Associate membership targets small and new companies; fees not published.
- **OpenAI CSAM image classifier** (Practitioner): <https://developers.openai.com/api/docs/guides/csam-classifier> . Available to approved organisations only. OpenAI says never to send suspected CSAM to the general moderation model.

### Classifiers (new content)
- **OpenAI omni-moderation-latest** (Practitioner): <https://developers.openai.com/api/docs/guides/moderation> . Free. Text and images, up to 20 MB per image. Image input covers violence, self-harm, and sexual categories but not sexual/minors, which is text only.
- **Hive** (Practitioner): <https://thehive.ai/pricing> . Published: visual moderation $3.00 per 1,000 requests, text $0.50 per 1,000. Video and enterprise priced on request.
- **Stream moderation** (Practitioner): <https://getstream.io/moderation/pricing/> . Entry tier $2 per 1,000 messages and $4 per 1,000 images, falling with volume (page also lists $0.75 and $2.50 per 1,000 at a discounted tier, and $0.40 per video minute). Includes blocklists of up to 10,000 entries. Integrates with Stream Chat directly; can moderate non-chat content through its API [unverified scope for feed posts].
- **Perspective API** (Practitioner): <https://perspectiveapi.com/> . Jigsaw stopped new usage in Feb 2026 and shuts the service on 31 Dec 2026. Do not adopt.

### Rate and behaviour signals
- Ofcom code and DTSP both describe behavioural signals alongside content signals [unverified specific measure].
- Practice (Practitioner, synthesis): account age, DM fan-out to non-connections per hour, link and media rate from new accounts, repeated identical messages, many reports from distinct reporters, block rate received, and signals of ban evasion (same device, payment, or email pattern). Clerk exposes sign-up and session metadata that can feed these [unverified field list].

### Test methods (no illegal content)
- Never use real CSAM or NCII to test. Vendors handle known-content testing under their own legal arrangements.
- Test the CSAM integration only with the vendor's test hashes or its documented test path. A private test list proves only the app's own matcher and still passes when the vendor integration is disconnected.
- Test the app's own hash pipelines (for example NCII re-upload blocking) with benign images: compute PDQ hashes of benign images, seed a private test list, upload the same images resized, cropped, and recompressed, and assert matches above threshold and non-matches for unrelated images.
- Test classifier wiring with vendor-documented sample inputs and benign borderline content; assert the routing (block, queue, allow) rather than the model's accuracy.
- Measure precision on a weekly human-reviewed sample of automated actions; review thresholds at least every six months (Ofcom draft C13 benchmark).

## 6. Human review and escalation

- **Ofcom ICU C1 and C2** (Standard): a function to review and swiftly take down illegal content once aware.
- **DSA Art. 18** (Standard): notify authorities of suspected offences threatening life or safety.
- **18 U.S.C. 2702(b)(8) and (c)(4)** (Standard): emergency disclosure in good faith.
- Practice (Practitioner, synthesis):
  - Escalation path in writing: moderator, then lead, then legal counsel; named on-call for P0.
  - Suspected CSAM: do not download, forward, or screenshot; restrict access to the item; report to NCMEC; preserve under restricted access for 1 year; ban the account.
  - Imminent harm (threat of violence, self-harm risk): act within the hour; use emergency disclosure only on good-faith belief.
  - Decisions record policy version, rule, action, and rationale.

## 7. Moderator tooling and access control

- **DSA Art. 14 and 17** (Standard): decisions must be explainable and traceable to grounds and automation used.
- **Santa Clara integrity and explainability principle** (Industry framework): systems should be reliable and auditable.
- Practice for this stack (Practitioner, synthesis):
  - Moderator role and permissions defined in the app's own database, assigned through Clerk roles or organisation membership, checked server-side on every moderation action.
  - Moderation tables (reports, cases, actions, audit log) are readable only by moderator roles under RLS; reported users never see reporter identity.
  - Supabase service-role key used only in server code; never in the browser.
  - Audit log is append-only: who, what action, target, reason, policy version, timestamp, and before/after state. No update or delete grant for any role.
  - Least privilege: viewing DMs requires a case linked to a report; the log records each access to DM content.
  - Two-person check for permanent bans of long-standing members and for any data disclosure to third parties [practice; no standard requires it].
  - No impersonation or "log in as user" without an audited reason and time limit.

## 8. Moderator wellbeing

- **Karunakaran and Ramakrishnan, "Testing Stylistic Interventions to Reduce Emotional Impact of Content Moderation Workers", HCOMP 2019** (Research): <https://ojs.aaai.org/index.php/HCOMP/article/view/5270> . Live Google queues. Grayscale reduced emotional impact; blur hurt task performance and raised irritability.
- **Das, Dang, Lease, "Fast, Accurate, and Healthier: Interactive Blurring Helps Moderators Reduce Exposure to Harmful Content", HCOMP 2020** (Research): <https://ischool.utexas.edu/ml/papers/das_hcomp20.pdf> . Mechanical Turk. Interactive blur (reveal on demand) lowered emotional impact without loss of accuracy or speed.
- **Lewitzka, Takarangi, et al., Psychological Research, 2026** (Research): <https://link.springer.com/article/10.1007/s00426-026-02241-5> . Simulated moderation, two experiments. Fixed blur and grayscale did not reduce immediate adverse effects and may sometimes increase vividness.
- **Steiger et al., "The Psychological Well-Being of Content Moderators", CHI 2021** (Research): <https://dl.acm.org/doi/10.1145/3411764.3445092> . Literature review; documents harms and calls for interventions with evidence [unverified details].
- Practice (Practitioner, synthesis): media blurred by default with click to reveal, audio muted by default, video thumbnails before playback, daily caps on high-severity review time, rotation between severe and routine queues, and access to counselling. Thresholds are practice, not evidence-based.

## 9. Appeals and statements of reasons

- **Santa Clara Principles 2.0, notice and appeal** (Industry framework): notify users of actions with the specific rule, how the platform detected the content, and how to appeal; appeals reviewed by a person not involved in the original decision, in a timely manner.
- **DSA Art. 17** (Standard, all hosting providers): statement of reasons with facts, automation used, ground, and redress. Art. 20 internal complaint system is exempt for micro and small platforms.
- **Ofcom ICU D8 to D11** (Standard): content appeals; draft No. 3 adds that a successful appeal reverses the action, and the provider must check that sanctions fit.
- **Mastodon.social** (Practitioner): 30-day window, 5 business day target, one second-level appeal.

## 10. Transparency reporting

- **Santa Clara "Numbers"** (Industry framework): counts of items removed and accounts suspended, by rule and detection method, plus appeal outcomes.
- **DSA Art. 15** (Standard): annual report; micro and small enterprises exempt.
- **TSPA curriculum "Transparency Reporting"** (Industry framework): <https://www.tspa.org/curriculum/ts-fundamentals/> .
- Relevance: logging the fields needed for counts from day one costs little and makes a later report cheap.

## 11. Law enforcement requests and preservation

- Preservation on request: 90 days, renewable 90 (18 U.S.C. 2703(f)).
- CSAM report contents and evidence: 1 year preservation from the CyberTipline report (2258A(h) as amended).
- Disclosure of contents generally needs a warrant (2703(a)/(b)); subscriber records need subpoena or court order (2703(c)) [summary; confirm with counsel].
- Emergency disclosure: 2702(b)(8).
- Practice: publish law enforcement guidelines and a single intake address; verify requester identity; record each request, legal basis, data produced, and user notice decision.

## 12. What is realistic for a very small team

- Do in-house: policy, queue, decisions, appeals, audit log, NCMEC reporting, TAKE IT DOWN intake.
- Buy or borrow detection: hash matching (PhotoDNA free if vetted, or PDQ with HMA self-hosted), classifier screening (OpenAI omni-moderation free; Stream or Hive if volume or category coverage demands).
- Illustrative cost at 200,000 text items and 20,000 images per month, using published list prices: Stream about $400 text plus $80 images; Hive about $100 text plus $60 images; OpenAI $0. Prices change; check before budgeting.
- Staffing: no published benchmark for small community apps [gap]. Members-only access and invitation gates reduce volume and are the cheapest control.
- Volunteer or community moderators in groups need limited roles, training material, and the same audit log.

## Candidate checks

Reporting (RPT)
- **RPT-01**: Reports create a case record with target, reason category, reporter, snapshot, and timestamp; multiple reports on one target attach to one open case.
- **RPT-02**: Each reason category maps to a policy rule and a priority band (P0, P1, P2) with a target response time.
- **RPT-03**: Reporter receives an acknowledgement on submission and a decision notice when closed (DSA Art. 16).
- **RPT-04**: The NCII removal request form accepts requests from non-members, starts a 48-hour clock on receipt of a valid request (LAW-21 in the legal reference, pending counsel review), and alerts the on-call moderator.
- **RPT-05**: Reporter identity is never exposed to the reported user or to non-moderator roles.
- **RPT-06**: The intake captures the notifier fields that DSA Art. 16 requires, with name and email optional for CSAM reports.

Enforcement and appeals (ENF)
- **ENF-01**: Config defines the enforcement ladder: remove with notice, warn, feature limit, temporary suspension, permanent ban, with zero-tolerance categories that skip to ban.
- **ENF-02**: Every action sends the affected user a statement of reasons naming the rule, the content, whether automation was involved, the action, its duration, and how to appeal.
- **ENF-03**: Users can appeal any action within 30 days; a different moderator reviews when available; the user gets the outcome with reasons.
- **ENF-04**: A successful appeal reverses the action, restores content, and clears the strike.
- **ENF-05**: Strikes expire after a configured period except zero-tolerance strikes.
- **ENF-06**: The server enforces suspension and ban on every write route, in RLS, and in Stream (ban or deactivate user), and revoke active Clerk sessions.
- **ENF-07**: The server enforces feature limits (no DMs, no group posting) on the affected actions only. The account keeps its other features and its sessions; a feature limit is never a Stream ban or a session revoke. Hidden buttons do not count.

Proactive detection (PRO)
- **PRO-01**: Every uploaded image and video frame sample is hash-matched against a known-CSAM source (PhotoDNA, Safer, or PDQ via HMA with a vetted list) before it becomes visible to other users.
- **PRO-02**: A hash match blocks publication, restricts access to the file, suspends the account, opens a P0 case, and starts the NCMEC report and 1-year preservation flow.
- **PRO-03**: The system hashes files removed under an NCII request and matches later uploads against those hashes.
- **PRO-04**: A classifier screens text and images. High-confidence results in configured categories go to review, not auto-deleted, unless the category is zero-tolerance.
- **PRO-05**: Automated actions log model, version, score, and threshold; a weekly sample is human-reviewed; a person reviews thresholds at least every six months.
- **PRO-06**: Rate and behaviour limits apply to new accounts (DMs to non-connections, links, media, mentions), with breaches raising a case rather than a silent block.
- **PRO-07**: CSAM detection tests use the vendor's test hashes or its documented test path only. Other detection tests use benign images and transformed copies. No test fixture contains illegal or intimate content.
- **PRO-08**: No dependency on Perspective API.

Operations (OPS)
- **OPS-01**: The server checks moderator permissions on each action; moderation tables are moderator-only under RLS.
- **OPS-02**: An append-only audit log records every moderation action and every moderator view of DM content, with no update or delete grant.
- **OPS-03**: DM content is viewable by moderators only through a case linked to a report or detection hit.
- **OPS-04**: Review UI blurs media by default with click to reveal, mutes audio by default, and shows thumbnails before video playback.
- **OPS-05**: A written escalation path names on-call owners for P0 and covers CSAM, imminent harm, and NCII.
- **OPS-06**: Suspected CSAM is never downloaded, forwarded, or screenshotted by staff; preserved copies live in restricted storage with access logging and a 1-year minimum retention.
- **OPS-07**: The log records each law enforcement request with requester, legal basis, data produced, and dates; preservation freezes data without disclosing it.
- **OPS-08**: Moderation counts (actions by rule, detection method, appeals, reversals) are derivable from logs for a transparency report.
- **OPS-09**: Policy documents carry a version, and each action records the policy version in force.
- **OPS-10**: A record of which Ofcom and DSA measures the service adopts, or its alternatives, exists, and the team reviews it yearly.

## Do not use as a rule

- "Blur and grayscale protect moderators." The evidence gives mixed results; one live study supports grayscale, one simulation finds no effect. Use as a default, not as a sufficient safeguard.
- "Small platforms are exempt from moderation law." DSA Arts. 16, 17, 18, US 2258A, and TAKE IT DOWN apply at any size.
- "Auto-delete everything a classifier flags." Classifiers have false positives; DSA Art. 17 and Ofcom C13 expect human review and error monitoring.
- "Perspective API is the free toxicity standard." It shuts down 31 Dec 2026.
- "Send suspicious images to a general moderation API to check for CSAM." OpenAI says not to; use hash matching and approved classifiers only.
- "Permanent bans for first offences reduce abuse more than warnings." No study found compares ladders head to head at small scale.
- "Bans just move the problem elsewhere." Reddit evidence shows large reductions on the banning platform; displacement effects elsewhere are a separate question.
- "Fixed moderator SLAs from large platforms apply." Published SLAs belong to large services; small teams set their own and record them.
- "NCMEC hash lists are freely downloadable by any startup." Eligibility terms are not published; access is through vetted programmes.

## Gaps

- Ofcom code PDFs refused automated fetches; measure numbers beyond J, D8 to D17, C4A, C9, and C13 are [unverified].
- NCMEC hash sharing eligibility, Thorn Safer pricing, and Tech Coalition fees are not published.
- The research found no staffing or cost benchmark for small community apps.
- Jhaver 2019 and 2021 effect sizes were not checked against full text.
