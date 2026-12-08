# Trust and safety research: user controls

Evidence for the User controls rules in [trust-safety-standard.md](../trust-safety-standard.md). This file is reference only. Audits never load it.

The CTRL check IDs below are drafts. A check becomes a rule only when the standard cites it. A claim marked [unverified] never becomes a rule. Rejected claims sit only in the "Do not use as a rule" list.

Research date: 2026-12-07. Scope: members-only community app (feed posts, comments, DMs, groups) on Next.js, Clerk, Supabase Postgres with RLS, and Stream Chat; adults-only by default; public social apps to follow.

## Summary

1. Block, mute, report, and DM-request controls are table stakes. Every major platform ships them, and the UK Ofcom illegal content code names blocking, muting, and disabling comments as recommended measures (ICU J1, J2).
2. Block semantics vary by platform and are a policy choice. X let blocked users view public posts from November 2024. Bluesky makes blocks public. A members-only product can and should make blocks hide content both ways.
3. The server and the data layer must enforce blocks. Stream Chat's default block covers 1:1 channels only and leaves group channels untouched. The app must enforce blocks in Postgres RLS, server actions, notifications, search, and Stream channel creation.
4. The strongest evidence for a user-facing nudge is the Twitter "reconsider" prompt RCT: 6% fewer offensive tweets, with 9% cancelled and 22% revised after the prompt (Katsaros et al., ICWSM 2022).
5. Personal moderation tools (word filters, mutes, blocklists) are what users want, but users find them hard to configure. Research is mostly qualitative; there is little causal data on whether blocking reduces harm.
6. Defaults carry the protection. Instagram, Discord, and Ofcom all place strangers' DMs behind a request or filter by default. They apply the strictest settings to minors and other at-risk groups.
7. Gaps: no rigorous study measures block or mute effectiveness at small scale. Ofcom measure text is only partly verified here because ofcom.org.uk refused automated fetches.

## Source grades

- **Standard**: law or regulator code.
- **Research**: peer-reviewed or rigorous study.
- **Industry framework**: TSPA, DTSP, Santa Clara, Tech Coalition, Ofcom code measures used as a benchmark.
- **Practitioner**: platform docs, vendor docs, blogs, press reports.
- [unverified]: claim not confirmed against a primary source during this research.

## 1. Regulatory and framework baseline

### Ofcom Illegal Content Codes of Practice for user-to-user services
- URL: <https://www.ofcom.org.uk/online-safety/illegal-and-harmful-content/codes-of-practice> ; draft amendments No. 3: <https://www.gov.uk/government/publications/updates-to-the-illegal-content-and-protection-of-children-codes-of-practice/draft-amendments-no-3-to-the-illegal-content-codes-of-practice-for-user-to-user-services>
- Date: issued 24 Feb 2025, in force 17 Mar 2025; consolidated amendments in force 2 Nov 2026; draft amendments No. 3 submitted 16 Nov 2026, page updated 24 Nov 2026.
- Grade: Standard (UK), Industry framework when used as a benchmark outside the UK.
- Findings:
  - ICU J1 (blocking and muting) applies to services with user profiles and specified functionality that are large and at medium or high risk of listed harms. The listed harms for J1 are grooming, suicide and serious self-harm, hate, harassment, stalking, threats and abuse, controlling or coercive behaviour, and cyberflashing.
  - ICU J2 (disabling comments) uses the same tiers and applies to services with commenting.
  - Draft amendments No. 3 extend J1 and J2 to services that are not large but that children are likely to access and are high risk, or medium risk with more than 700,000 monthly UK users. These smaller-service duties apply only to child-accessible parts; adults verified by highly effective age assurance fall outside them.
  - Reporting measures (ICU D1, D2: enabling complaints through an easy-to-find, easy-to-use system) apply to all services. Source: Ofcom summary of decisions, as quoted in search results [unverified against the PDF, which refused fetch].
  - The code also has default-setting measures for child users (for example, not suggesting child accounts to strangers and restricting DMs from non-connections) [unverified measure numbers].
- Relevance: an adults-only product with highly effective age assurance avoids most child-specific duties but should still meet J1 and J2 as good practice. Ofcom lets providers adopt alternative measures if they keep a written record.

### EU Digital Services Act (Regulation (EU) 2022/2065)
- URL: <https://eur-lex.europa.eu/eli/reg/2022/2065/oj>
- Date: 19 Oct 2022; applies to all providers from 17 Feb 2024.
- Grade: Standard.
- Findings: Art. 16 requires hosting providers, including small ones, to run an easy-to-access electronic notice mechanism. Art. 28 (minors' privacy, safety, and security) sits in Section 3, which Art. 19 disapplies for micro and small platforms. Art. 25 (no dark patterns) is also Section 3.
- Relevance: user reporting is mandatory at any size if the product serves EU users; the design duties are not, but they set the benchmark.

### DTSP Safe Framework, now ISO/IEC 25389:2025
- URL: <https://www.iso.org/standard/90106.html> ; <https://dtspartnership.org/>
- Date: published June 2025.
- Grade: Industry framework.
- Findings: commitments grouped as product development, product governance, product enforcement, product improvement, and product transparency. Includes a tailoring method so obligations scale with size and risk. Commitment text not verified here.
- Relevance: supports "safety by design" review of each new surface (groups, DMs, search) before launch.

### Santa Clara Principles 2.0
- URL: <https://santaclaraprinciples.org/>
- Date: Dec 2021.
- Grade: Industry framework.
- Findings: foundational principles include human rights, understandable rules, cultural competence, state involvement disclosure, and integrity and explainability. Operational principles (numbers, notice, appeal) target large companies; smaller ones may use them as guidance.
- Relevance: user controls are a complement to, not a substitute for, platform enforcement with notice and appeal.

### TSPA Trust & Safety Curriculum
- URL: <https://www.tspa.org/curriculum/ts-fundamentals/>
- Date: 2021 onward, updated periodically.
- Grade: Industry framework.
- Relevance: chapters on policy, content moderation and operations, and safety by design give shared vocabulary. No specific user-control rules verified.

## 2. Reporting entry points (user side)

- Instagram, Discord, Bluesky, Mastodon, Reddit, and X each expose report on every post, comment, message, profile, and group (Practitioner; platform help centres).
- Ofcom ICU D1 and D2 and DSA Art. 16 require reporting to be easy to find and use (Standard).
- TAKE IT DOWN Act (US, signed 19 May 2025; Pub. L. number [unverified]): covered platforms must publish a clear process for removal requests for non-consensual intimate images, act within 48 hours of a valid request, and make reasonable efforts to remove known identical copies. FTC enforcement began 19 May 2026; civil penalties of $53,088 per violation. URL: <https://www.ftc.gov/business-guidance/resources/complying-take-it-down-act> (Standard). This flow must be reachable by non-members too.
- Report from inside a DM must carry message context. Stream Chat supports flagging messages and users through its moderation API (Practitioner; <https://getstream.io/chat/docs/moderation/>).

## 3. Block

### Platform semantics
- **X (Practitioner, TechCrunch, 3 Nov 2024)**: <https://techcrunch.com/2024/11/03/x-updates-block-feature-letting-blocked-users-see-your-public-posts> . Blocked accounts can now view public posts but cannot like, reply, repost, follow, DM, tag, or list the blocker. X argued blocks were already bypassable via logged-out or alternate accounts. Widely criticised as weakening protection.
- **Bluesky (Practitioner, Bluesky dev blog)**: <https://docs.bsky.app/blog/block-implementation> . Blocks are public records on the AT Protocol because the network is open; a block prevents interaction in both directions and hides the content of each from the other in the app. Moderation lists, hidden replies, and quote-post detachment are also public data (Bluesky blog, 28 Aug 2024: <https://bsky.social/about/blog/08-28-2024-anti-toxicity-features>).
- **Reddit (Practitioner)**: since a 2022 change, a blocked user cannot see or reply to the blocker's posts and comments in most surfaces [unverified current wording].
- **Mastodon (Practitioner)**: <https://docs.joinmastodon.org/user/moderating/> . Block hides the account, removes follows, and stops interaction; domain block hides a whole server [unverified exact current wording].
- **Stream Chat (Practitioner, vendor docs)**: <https://getstream.io/chat/docs/javascript/block_user/> . Default block hides 1:1 channels, events, and push from the blocked user for the blocker. The block does not touch group channels, and both users still receive each other's messages there. An app-wide `two_way_block_effect_enabled` setting extends effects to the blocked user, still excluding group channels and webhooks. The blocked user can still send messages without an error.

### Implications for this stack
- Stream's block is a 1:1 chat convenience, not an access-control system. Group DMs and community groups need app-level enforcement.
- Blocks stored client-side or only in Stream will leak through feed queries, comments, mentions, search, notifications, profile views, and invitations.
- In Postgres, a `blocks(blocker_id, blocked_id, created_at)` table with RLS predicates on every content-reading policy enforces blocks at the data layer. Any `security definer` function, service-role query, or edge function bypasses RLS and must apply the same predicate explicitly.
- Silent versus disclosed blocking: X, Instagram, and Bluesky do not notify the blocked person, but the blocked person can often infer it. Notification creates retaliation risk.

### Research
- **Jhaver, Ghoshal, Bruckman, Gilbert, "Online Harassment and Content Moderation: The Case of Blocklists", ACM TOCHI 25(2), 2018** (Research): <https://dl.acm.org/doi/10.1145/3185593> . Interviews with users of Twitter blocklists and blocked users. Users felt native tools were inadequate against pile-ons; shared blocklists helped against many-account harassment but produced unfair blocks with no appeal. Qualitative, no effectiveness metric.

## 4. Mute, restrict, hide

- **Mute** (Bluesky, X, Mastodon, Instagram): hides the muted account's posts and notifications from the muter only; the muted party is not told. Bluesky shows muted replies collapsed in threads (Practitioner; <https://blueskyweb.zendesk.com/hc/en-us/articles/19002427251981-Moderation-and-Custom-Feeds>). Mastodon mutes can expire after a set duration [unverified].
- **Restrict** (Instagram, launched Oct 2019): a restricted person's new comments are visible only to them unless approved; their DMs go to requests; they do not see read receipts or online status (Practitioner; Meta timeline: <https://www.meta.com/help/policies/809291991003600/>) [unverified exact current behaviour]. Design purpose: avoid retaliation that a visible block can provoke.
- **Hide reply** (Bluesky, X): post author hides a reply behind a click-through; on Bluesky the hide is public data.
- **Quote-post detach** (Bluesky app 1.90, Aug 2024): author removes their post from another user's quote. Relevant only once public quoting exists.

## 5. Interaction limits, keyword filters, quiet modes

- **Instagram Limits (Aug 2021)**: temporarily hides comments and DM requests from accounts that do not follow the user or followed recently; designed for sudden pile-ons (Practitioner; Meta timeline URL above).
- **Instagram Hidden Words (Apr 2021)**: filters comments and DM requests containing offensive words, phrases, and emojis, plus custom lists. Teen Accounts (17 Sep 2024) turn on the strictest version by default (Practitioner; <https://about.instagram.com/blog/announcements/instagram-teen-accounts>).
- **Bluesky reply and quote controls**: per-post choice of everyone, followers, people you follow, mentioned users, or nobody; the author can turn off quote posting separately (Practitioner; EFF guide 2024: <https://www.eff.org/deeplinks/2024/06/how-clean-your-bluesky-feed>).
- **Bluesky muted words and tags**: with expiry and option to exclude followed accounts (Practitioner).
- **Mastodon filters**: keyword filters per context (home, notifications, public, threads) with hide or warn actions [unverified exact options].
- **Reddit Harassment Filter (Mar 2024)**: optional community setting; LLM-based; low or high sensitivity; filtered items go to the mod queue tagged "potential harassment" (Practitioner; <https://www.theregister.com/2024/03/07/reddit_introduces_aipowered_harassment_filter/>). This is a moderator control, not a user control, and shows the pattern: filter to review, not delete.
- **Stream Chat blocklists**: built-in `profanity_en_2020_v1` plus custom lists, configured per channel type with block or flag behaviour; advanced lists hold up to 10,000 words, regexes, domains, and emails (Practitioner; <https://getstream.io/chat/docs/moderation/> and <https://getstream.io/moderation/pricing/>).
- **Quiet modes**: Instagram "Quiet mode" mutes notifications and auto-replies to DMs on a schedule [unverified launch date, reported 2023]. Evidence base is product rationale, not outcome data.

### Research
- **Jhaver, Zhang, Chen, et al., "Personalizing Content Moderation on Social Media: User Perspectives on Moderation Choices, Interface Design, and Labor", CSCW 2023** (Research): <https://arxiv.org/abs/2305.10374> . Interviews with 24 users. Users value word filters, toggles, and sliders but find them hard to configure; they want clearer definitions, previews, and context-aware filters.
- **Jhaver and Zhang, "Do Users Want Platform Moderation or Individual Control?"** (Research, survey): <https://arxiv.org/abs/2301.02208> . Users do not see personal tools as limiting others' speech and want them as added control, not as a replacement for platform moderation.
- **Facebook personal tool adoption study, 1,061 users** (Research, arXiv 2401.05603, 2024): <https://arxiv.org/abs/2401.05603> . Fear of missing out and problematic use reduce use of personal hiding tools; norms and trust in platform moderation increase it. Implication: tools that depend on user effort under-serve the people who most need them, so defaults matter.

## 6. DMs: requests, filters, who can contact whom

- **Instagram Teen Accounts (17 Sep 2024)**: only people a teen follows or connects with can message the teen; under-16s need a parent to loosen settings (Practitioner; URL above). Meta also placed adult-run accounts that mainly feature children into the strictest message settings with Hidden Words on [unverified date].
- **Discord adult defaults**: sensitive media blocked in DMs from non-friends, shown from friends and in servers; DM spam filter defaults to filtering non-friends; adults can set show, blur, or block for sexual and graphic media (Practitioner; <https://support.discord.com/hc/en-us/articles/18210995019671>).
- **Instagram nudity protection in DMs**: blurs images detected as nudity in DMs, on by default for teens, with a warning before viewing [unverified exact date, announced 2024].
- **Message requests pattern**: first message from a non-connection lands in a separate requests inbox; no read receipts until accepted; sender cannot send unlimited follow-ups; media blocked or blurred until accepted. Used by Instagram, X, Facebook Messenger, and Bluesky chat [unverified Bluesky specifics].
- **Stream Chat**: channel membership and creation permissions are configurable per channel type; the app's server should create DM channels so it can check blocks, membership, and DM settings first (Practitioner; <https://getstream.io/chat/docs/moderation/>).

## 7. Tagging, mentions, discoverability, search

- X block prevents blocked users from tagging the blocker in photos or adding them to lists (TechCrunch 2024, above).
- Bluesky lets users opt out of logged-out visibility, which hides their profile and posts from logged-out viewers of the Bluesky app [unverified current UI].
- Ofcom child-default measures include not recommending child accounts to strangers through network expansion features [unverified measure number].
- Search exposure of members-only content: for a members-only product, profiles and posts should not be indexable by search engines or visible to logged-out viewers. Public social apps need per-user discoverability controls (findable by email or phone, shown in suggestions, indexable).
- Mentions are a harassment vector because they push a notification. Controls seen in practice: limit who can mention you (everyone, people you follow, nobody), and drop mention notifications from muted or blocked accounts (Practitioner; X and Instagram settings) [unverified exact option names].

## 8. Nudges, friction, and "are you sure" prompts

- **Katsaros, Yang, Fratamico, "Reconsidering Tweets: Intervening during Tweet Creation Decreases Offensive Content", ICWSM 2022, vol. 16, pp. 477 to 487** (Research): <https://ojs.aaai.org/index.php/ICWSM/article/view/19308> . RCT on Twitter. Prompted users posted 6% fewer offensive tweets than controls. 9% cancelled and 22% revised after a prompt. Effect persisted in later behaviour, with fewer offensive replies. Limits: classifier-triggered, English, one platform.
- **Yildirim, Nagler, Bonneau, Tucker, "Short of Suspension: How Suspension Warnings Can Reduce Hate Speech on Twitter", Perspectives on Politics, 2023** (Research): <https://doi.org/10.1017/S1537592721002589> . Pre-registered field experiment. Warning messages reduced the share of hateful tweets by up to 10% a week later; effect short-lived; legitimacy-framed messages did somewhat better.
- **Nextdoor and Yale Law School, platform architecture and civility, 2022** (Practitioner reporting on research): <https://blog.nextdoor.com/2022/10/14/nextdoor-vitality-efforts-published-in-new-study-in-partnership-with-yale-law-school> . Reports that design friction improves civility; effect sizes not verified here [unverified].
- **Twitter "read before retweet" prompt (2020)**: widely cited as raising article opens by 40% [unverified; company tweet, no published study found].
- Overall: well-designed pre-posting prompts give small, real reductions. They complement enforcement and do not replace it.

## 9. Safety for new and vulnerable users

- Instagram, Discord, and Ofcom concentrate the strictest defaults on minors. The same logic applies to other at-risk adults: new members, people in a pile-on, people who have recently reported harassment, and public-facing members.
- Instagram Limits is the pile-on pattern: one switch that narrows inbound contact to established connections for a period.
- New-account risk runs both ways. New accounts are the most common vehicle for ban evasion and spam, so limits on new senders (DMs to non-connections, mentions, links, media) protect everyone else.
- Research on personal tools (Section 5) shows the most affected users are least likely to configure tools. Protective defaults and one-tap safety actions beat deep settings pages.

## Candidate checks

Reporting
- **CTRL-01**: Every post, comment, DM message, profile, and group exposes a report action that is easy to access and use, including from inside a Stream chat view (UK OSA s20, DSA Art 16: Standard). Product benchmark: the action is reachable in two taps or fewer. No regulator or formal standard sets a tap count; the figure reflects platform practice (Practitioner).
- **CTRL-02**: A report captures target type, target ID, reason mapped to a policy category, optional free text, and a server-side snapshot of the content at report time.
- **CTRL-03**: The reporter can block or mute the target from the report confirmation screen without navigating away.
- **CTRL-04**: A public non-consensual intimate image removal request form is reachable without an account, and requests have a 48-hour removal clock (TAKE IT DOWN Act).

Block
- **CTRL-05**: Block is two-way by default: neither party sees the other's posts, comments, profile, group membership lists, or reactions, and neither can DM, mention, tag, invite, or follow the other.
- **CTRL-06**: Postgres RLS enforces the block on every table that returns user-generated content or profiles. A test asserts that a blocked user's session returns zero rows of the blocker's content for each such table.
- **CTRL-07**: Every `security definer` function, service-role query, edge function, and API route that reads user content applies the same block predicate. A lint or review check flags new service-role reads of content tables.
- **CTRL-08**: Notifications, search results, mention autocomplete, suggested members, and email digests exclude blocked pairs.
- **CTRL-09**: Blocks sync to Stream Chat on the server (server-side `blockUser`), and the app server refuses to create or add members to any Stream channel that would contain a blocked pair. A test covers group channel behaviour because Stream's block does not cover group channels.
- **CTRL-10**: The blocked user is not notified of the block. Blocking does not delete prior history; the blocker can still report prior content.
- **CTRL-11**: Block lists are private to the blocker unless the product deliberately adopts a public-record model.

Mute, restrict, hide
- **CTRL-12**: Mute hides an account's posts, comments, and notifications from the muter only, with optional expiry, and is never disclosed to the muted account. The server applies it on every read path that serves the muter, not only in the UI.
- **CTRL-13**: Restrict (soft block) makes the restricted account's new comments on the user's content visible only to the restricted account until approved, and routes their DMs to requests. [unverified: modelled on Instagram Restrict, whose current behaviour was not checked (Section 4, Gaps). The standard does not cite this check until a primary source confirms it.]
- **CTRL-14**: Authors can hide replies or comments on their own posts and can turn off comments per post (Ofcom ICU J2 pattern).

Interaction limits and filters
- **CTRL-15**: Users can set who can reply or comment per post and as a default: everyone, members they follow, nobody.
- **CTRL-16**: A one-switch "limit interactions" mode hides comments, mentions, and DM requests from accounts that are not mutual connections or joined recently, for a chosen duration.
- **CTRL-17**: Users can define muted words and phrases with expiry, applied to feed, comments, notifications, and DM requests. A default offensive-terms filter for DM requests is on by default, and the user can turn it off.
- **CTRL-18**: Filters hide or collapse, never silently delete, so the user can review what the filter caught.

DMs and contact
- **CTRL-19**: First DMs from non-connections go to a requests inbox with no read receipt, no typing indicator, and media blurred or blocked until accepted.
- **CTRL-20**: A non-connection can send at most one message (or a small fixed count) before the recipient accepts.
- **CTRL-21**: DM channel creation happens only through the app server, which checks blocks, the recipient's DM setting, and sender rate limits before calling Stream.
- **CTRL-22**: Default DM setting for new accounts is "members I follow plus requests from others"; "everyone directly" is opt-in.

Mentions, discoverability, search
- **CTRL-23**: Users choose who can mention or tag them: everyone, people they follow, nobody.
- **CTRL-24**: Members-only content and profiles are never served to logged-out viewers and carry `noindex`. Sitemaps leave out profile and post pages.
- **CTRL-25**: Users control whether they appear in member search, suggestions, and lookup by email or phone. For public apps, lookup by email or phone defaults off.

Nudges
- **CTRL-26**: Before posting text that a classifier scores as likely abusive, the composer shows a reconsider prompt with edit, post anyway, and cancel. The prompt never blocks posting on its own.
- **CTRL-27**: Prompt impressions and outcomes (cancel, edit, post) go to a log that does not store the abandoned draft beyond the session.

New and vulnerable users
- **CTRL-28**: Accounts younger than a set age (for example 7 days) have lower limits on DMs to non-connections, mentions, links, and media.
- **CTRL-29**: A user who files a harassment report gets an offer of the limit-interactions mode in the same flow.
- **CTRL-30**: Safety settings use plain labels with a preview of the effect, and one "safety check" page lists all current settings.
- **CTRL-31**: If the product ever admits minors, the strictest DM, discoverability, and filter defaults apply to them and nobody can loosen them without age-appropriate controls (Ofcom and Instagram Teen Accounts pattern).

## Do not use as a rule

- "Blocking stops harassment." No causal study supports this at platform scale. Blocking limits exposure; determined harassers use alternate accounts. Pair blocks with ban-evasion signals.
- "Public posts must stay visible to blocked users because blocks are bypassable anyway" (X 2024 rationale). For a members-only product, bypass requires a second approved account, so the rationale does not transfer.
- "Make blocks public for transparency" (Bluesky). This is a consequence of an open protocol, not a safety practice.
- "Twitter's read-before-retweet prompt raised article opens by 40%." Single company claim, no published study.
- "Keyword filters solve harassment." Users find them hard to configure, and they miss coded or image-based abuse.
- "Prompts and nudges can replace enforcement." Measured effects are 6% to 10% and short-lived.
- "Blur and grayscale protect users who opt in to see sensitive media." Evidence comes from moderator studies and gives mixed results (see moderation-operations.md).
- "Ofcom J1 and J2 apply to every UK-facing service." They apply to large services and, if draft amendments take effect, to some smaller child-accessible services. Treat them as a benchmark.
- "Stream Chat's block feature enforces blocking." It covers 1:1 channels only and leaves group channels and webhooks untouched.

## Gaps

- Ofcom code PDFs and summary tables refused automated fetches; measure applicability beyond J1, J2, and D comes from search excerpts.
- Current Instagram Restrict and Quiet mode behaviour, Reddit block semantics, and Mastodon filter options were not checked against live help pages.
- No controlled study found on mute, restrict, or limit-interactions effectiveness.
