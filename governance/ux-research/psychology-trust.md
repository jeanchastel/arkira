# UX research: psychology, trust, and deceptive patterns

Evidence for the Psychology and feedback, Trust, and Deceptive patterns rules in
[ux-standard.md](../ux-standard.md). This file is reference only. It carries no rules of its own,
and audits never load it.

Grades use one four-level scale. Standard means a formal standard, law, or platform guidance.
Research means a meta-analysis, replicated research, or a controlled study. Design-system rule
comes next. Practitioner covers design guidance, frameworks, and catalogues. Folklore and rejected
claims sit only in the "Do not use as a rule" list near the end.

The research graded 30 Laws of UX entries plus the Norman, trust, motivation, deceptive-pattern
and delight sources. The rule-grade evidence is thinner than the popular lists suggest. Only
Fitts, serial position, von Restorff, peak-end and goal-gradient hold up as replicated research or
better. The laws that fail appear only in the "Do not use as a rule" list.

Tags: **[F]** means the research fetched and read the page. **[S]** means it saw only
search-result snippets, which are less reliable. Treat [S] items as unverified.

## Laws of UX

Source: <https://lawsofux.com/> [F], 30 entries. The rejected entries moved to "Do not use as a
rule".

| Law | Grade | Notes |
|---|---|---|
| **Fitts** | Research (replicated) | One of the strongest results in HCI. Use it for target size and distance to target. |
| **Response-time limits** | Practitioner, on perception research | NN/g 0.1 s / 1 s / 10 s limits [F] <https://www.nngroup.com/articles/response-times-3-important-limits/> (Miller 1968, Card 1991). Prefer these to the Doherty figure. |
| **Jakob's Law** | Practitioner | A sound heuristic: users spend most of their time on other sites. It has no experimental basis as a "law". |
| **Peak-end** | Research (meta-analysis) | Alaybek et al. 2022, OBHDP 170 [S]: 174 effect sizes, r=0.581. Stronger than duration, beginning or trough effects. Comparable to the simple average, so it does not replace overall quality. NN/g [F] <https://www.nngroup.com/articles/peak-end-rule/> gives no replication detail. |
| **Goal-gradient** | Research (replicated field plus lab) | Kivetz, Urminsky and Zheng 2006, JMR 43 [S]. Purchase intervals shortened about 20% as the coffee card filled. Two free starter stamps on a 12-stamp card sped completion. |
| **Von Restorff, serial position** | Research (replicated) | Classic memory findings, not fetched this pass. They apply to lists and recall, not directly to clicks. |
| **Aesthetic-usability** | Research (mixed) | Kurosu and Kashimura 1995 found r≈0.59 between aesthetics and apparent usability. Tractinsky 1997 replicated it in Israel, and Tractinsky et al. 2000 extended it [S]. Tuch et al. 2012 found the reverse: usability raised post-use aesthetics [S]. Thielsch et al. 2019 meta-analysis [S]: 25 studies, 3,025 participants, a *small* effect of aesthetics on objective performance. Beauty shifts first impressions and perceived usability, not task success. |
| **Cognitive load (Sweller)** | Research (instructional design; weak transfer to UI) | de Jong 2010, Instr Sci 38 [S] questions the definitions and measurement of the load types. It also asks whether short lab lessons generalise. Use the plain idea (cut extraneous load), not the three-part taxonomy. |
| **Gestalt laws** (proximity, similarity, common region, uniform connectedness, Prägnanz) | Research (replicated perception research) | Fine for layout checks. |
| **Paradox of the active user** | Practitioner | An observation by Carroll and Rosson. Not fetched. |
| **Flow, selective attention, working memory** | Research (replicated constructs) | Too vague to audit as rules. |

## Norman

- **Signifiers vs affordances.** Norman, "Signifiers, not affordances", Interactions 2008 [S]
  <https://interactions.acm.org/archive/view/november-december-2008/the-way-i-see-itsignifiers-not-affordances1>.
  The jnd.org URL returned 404. Norman meant *perceivable* affordances; design must provide
  signifiers. Grade: Practitioner. Check: every interactive element has a visible signifier, and
  nothing static looks clickable.
- **Gulfs.** NN/g [F] <https://www.nngroup.com/articles/two-ux-gulfs-evaluation-execution/>. Grade:
  Practitioner. Visible status alone is not enough; the user must also interpret it correctly.
  Status labels describe the current state, not the action. Avoid double negatives. Fix evaluation
  first. The page does not cover the seven stages. That model lives in DOET 2013, which this pass
  did not fetch.
- **Emotional design** (visceral, behavioural, reflective; Norman 2004): not fetched. It is a
  framework, not evidence.

## Trust and credibility

- **Stanford Web Credibility Guidelines** [F] <https://credibility.stanford.edu/guidelines/index.html>.
  2002, based on about 4,500 participants over 3 years. Grade: Research (replicated in its era, now
  dated). It has 10 rules. Make information easy to verify. Show a real organisation, expertise,
  and honest people. Make contact easy. Look professional. Be easy to use and useful. Update often.
  Restrain promotional content. Avoid all errors.
- **NN/g trustworthiness** [F] <https://www.nngroup.com/articles/trustworthy-design/> (2016; four
  factors, held across cultures). Grade: Research. Design quality. Upfront disclosure: prices,
  fees, shipping before billing, returns, contact in the utility navigation, no login wall before
  users see value. Content that is complete, correct and current. Connection to the wider web,
  because visitors discount on-site testimonials.
- **Baymard** [S] <https://baymard.com/blog/perceived-security-of-payment-form>. Grade: Research
  (self-reported survey). 19% abandoned a checkout because they "didn't trust the site with their
  credit card information" (2025 survey, n=1,026). Security worry peaks at the card fields. Layout
  bugs made some users think someone had hacked the site. The choice of seal matters little beyond
  brand recognition.
- **Error and outage messages.** NN/g 2023 [F]
  <https://www.nngroup.com/articles/error-message-guidelines/>. Grade: Practitioner. Show the error
  near its cause. Don't rely on colour alone. Match severity. Use plain language and name the
  specific problem. Give a remedy. Neutral tone, no humour. Keep what the user typed. Don't show
  errors before the user has had a chance to act.
- **Permissions.** Grade: Standard (platform guidance).
  - Android [F] <https://developer.android.com/training/permissions/requesting>: ask in context.
    Any rationale screen is cancellable. Degrade gracefully when the user says no. Be specific
    about what the user loses. Don't block the UI. Don't nag, and don't link to Settings to change
    a user's mind. A second denial is permanent.
  - Apple HIG [F] <https://developer.apple.com/tutorials/data/design/human-interface-guidelines/privacy.json>:
    don't ask at launch unless the app cannot work without it. Purpose strings are specific and
    active voice. A pre-alert screen has one button ("Continue"), no "Allow" wording, no copied
    system alert, no cue pointing at Allow, and no incentives.

## Motivation and habit

- **Self-determination theory and METUX.** Peters, Calvo and Ryan 2018 [F]
  <https://www.frontiersin.org/articles/10.3389/fpsyg.2018.00797/full>. Grade: Research. SDT rests
  on meta-analyses (Ng 2012, k=184; Deci 1999, k=128 on rewards). The METUX measures themselves are
  early and need validation. Usable rules:
  - Autonomy: real choices, no actions demanded without consent.
  - Competence: clear feedback and optimal challenge.
  - Relatedness: no social features by default, since comparison can harm.
  - A design can satisfy needs in the interface while hurting them in the user's wider life.
- **Fogg B=MAP** [F] <https://behaviormodel.org/>. Grade: Practitioner. Its author published it
  with no data. Direct tests are rare; designers use it as a framework [S]. Audit use only: for
  each desired user action, name the prompt, and raise ability (fewer steps) before trying to raise
  motivation.
- **Gamification.** Sailer and Homner 2020, Ed Psych Rev 32 [S]
  <https://link.springer.com/article/10.1007/s10648-019-09498-w>. Grade: Research (meta-analysis,
  mixed). Cognitive g=.49, motivational g=.36. Behavioural and motivational effects proved unstable
  in subsplit analyses. This is a learning context; transfer to work SaaS is unproven.
- **Notifications.** Pielot et al. 2014 [S]: 63.5 notifications per day (n=15). People without
  notifications focused better yet all turned them back on [S]. No meta-analysis found. Grade:
  Research (single studies).

## Deceptive patterns

- **Mathur et al. 2019** [F] <https://webtransparency.cs.princeton.edu/dark-patterns>. Grade:
  Research. 1,818 instances on 1,254 of about 11K sites; 234 deceptive instances on 183 sites.
  Seven categories, 15 types:
  - Sneaking: sneak into basket, hidden costs, hidden subscription.
  - Urgency: countdown timer, limited-time message.
  - Misdirection: confirmshaming, visual interference, trick questions, pressured selling.
  - Social proof: activity messages, testimonials of uncertain origin.
  - Scarcity: low-stock and high-demand messages.
  - Obstruction: hard to cancel.
  - Forced action: forced enrollment.
- **Gray et al. CHI 2018** [F, secondary]
  <https://deceptive.design/articles/the-dark-patterns-side-of-ux-design>. Grade: Research. Five
  strategies: nagging, obstruction, sneaking, interface interference, forced action. The primary
  PDF would not parse, so the subtypes remain unverified.
- **EU DSA Article 25** [F] <https://eur-lex.europa.eu/legal-content/EN/TXT/?uri=CELEX:32022R2065>.
  Grade: Standard (law; applies to online *platforms* only). Online platforms must not design
  interfaces that "deceive or manipulate" users or "materially distort or impair" free and informed
  decisions. The article excludes practices the UCPD or GDPR already cover. The Commission may
  issue guidelines on three practices. They are giving one choice more prominence, asking again
  after the user chooses (pop-ups), and making cancellation harder than signing up.
- **FTC 2022 staff report** (Sept 2022) [F, via press release]
  <https://www.ftc.gov/news-events/news/press-releases/2022/09/ftc-report-shows-rise-sophisticated-dark-patterns-designed-trick-trap-consumers>.
  Grade: Standard (regulator report). Four tactic groups: disguised ads and fake countdowns; hard
  cancellation; buried terms and junk fees; tricking users into sharing data.
- **FTC click-to-cancel.** The Eighth Circuit **vacated** the rule on 8 July 2025 (Custom
  Communications v. FTC, No. 24-3137) [S]
  <https://www.gtlaw.com/en/insights/2025/7/eighth-circuit-vacates-ftcs-click-to-cancel-rule>. The
  ground was procedural: the FTC skipped a preliminary regulatory analysis. ROSCA, the 1973 Negative
  Option Rule and more than half of state auto-renewal laws still apply.
- **UK CMA OCA** (April 2022) [F]
  <https://gov.uk/government/publications/online-choice-architecture-how-digital-design-can-harm-competition-and-consumers/evidence-review-of-online-choice-architecture-and-consumer-and-competition-harm>.
  Grade: Research (regulator evidence review). 21 practices in three groups:
  - Choice structure: defaults, ranking, partitioned pricing, bundling, choice overload and decoys,
    sensory manipulation, sludge, dark nudges, virtual currency, forced outcomes.
  - Choice information: drip pricing, reference pricing, framing, complex language, information
    overload.
  - Choice pressure: scarcity and popularity claims, prompts and reminders, messengers, commitment,
    feedback, personalisation.
- **EU Digital Fairness Act.** Proposed 11 Nov 2026 [F]
  <https://commission.europa.eu/law/law-topic/consumer-protection-law/review-eu-consumer-law_en>.
  Proposal only, not law. It targets dark patterns, addictive design, auto-renewals and
  trial-to-paid traps.
- **UK DMCC.** Drip-pricing ban in force since 6 April 2025 [S]. Sources expect the subscription
  regime in 2027 [S, conflicting dates].

## From the first survey

These come from the earlier survey pass and add sources the checks above lean on.

- **Deceptive patterns catalogue (Brignull).** <https://www.deceptive.design/types>. Grade:
  Practitioner (catalogue). Each is a hard fail: sneaking, forced action, hard to cancel,
  preselection, obstruction, hidden subscription, hidden costs, trick wording, visual
  interference, fake social proof, fake urgency, nagging, fake scarcity, disguised ads,
  confirmshaming, comparison prevention, addictive design, currency confusion.
- **FTC staff report "Bringing Dark Patterns to Light" (2022).**
  <https://www.ftc.gov/system/files/ftc_gov/pdf/P214800%20Dark%20Patterns%20Report%209.14.2022%20-%20FINAL.pdf>.
  Grade: Standard (regulator report). 70% of subscription providers gave no cancellation
  information. Amazon Prime settlement of $2.5B (Sept 2025) [secondary]. Rule for a solo
  developer's fleet: cancellation is at least as easy as signup, regardless of jurisdiction.
- **Defaults and social proof.** Not fetched; the default-effect meta-analysis remains unverified.
  Defaults are the option best for the user, otherwise they become "Preselection". Social proof is
  real, otherwise it is "Fake social proof".
- **Peak-end in practice.** <https://www.nngroup.com/articles/peak-end-rule/> (Kahneman 1993).
  Grade: Research. Remove negative peaks first. Completion screens celebrate; they do not upsell.
  No "please don't go" exit modals.

## Draft checks

| ID | Check | Grade |
|---|---|---|
| PSY-01 | Primary and frequent targets are large and near the user's point of focus (Fitts). | Research |
| PSY-02 | Interface feedback within about 100 ms. Operations longer than 1 s show a busy state. Longer than 10 s shows percent done plus cancel. | Practitioner, on perception research |
| PSY-03 | No flow asks users to hold more than about 4 new items in memory across steps. Show the items instead. | Research (Cowan) |
| PSY-04 | Every interactive element has a visible signifier. Nothing static looks clickable. | Practitioner |
| PSY-05 | System status is visible and unambiguous. Labels state the current state. No double negatives. | Practitioner |
| PSY-06 | Conventions follow the platform and the category (Jakob). Each deviation records a reason. | Practitioner |
| PSY-07 | The end of each key flow (submit, payment, cancel) confirms success clearly. No upsell or guilt modal at the end. | Research (peak-end meta-analysis) |
| PSY-08 | Worst-moment audit: list the top three friction points in each core flow, and fix them before any delight work. | Research plus NN/g |
| PSY-09 | Multi-step tasks show real progress. Any head-start progress is honest. | Research (goal-gradient) |
| PSY-10 | Interrupted work persists and offers to resume (Ovsiankina). Don't rely on memory of unfinished tasks. | Research |
| TRUST-01 | Real organisation, contact route and policies reachable from every page (static sites included). | Research (Stanford, NN/g) |
| TRUST-02 | Full price, fees and renewal terms appear before the form asks for payment details. | Standard (DMCC, FTC) plus NN/g |
| TRUST-03 | Zero typos, broken links or layout bugs on payment, auth and landing pages. | Research plus Baymard |
| TRUST-04 | Errors appear inline at the cause. They name the problem and give a remedy. Neutral tone, no humour. The form keeps user input. | Practitioner |
| TRUST-05 | Outage or incident state says what is broken, what still works, and the next update time. | Practitioner |
| TRUST-06 | The app asks for permissions in context, never at first launch unless it cannot work without them. | Standard (platform) |
| TRUST-07 | Pre-permission screen has one "Continue" button, no "Allow" wording, no incentives, and no fake system dialog. | Standard (Apple HIG) |
| TRUST-08 | Denial degrades gracefully with a specific message. No repeated prompts, no pushing to Settings. | Standard (Android) |
| TRUST-09 | Testimonials are attributable, or replaced with links to external reviews. | Practitioner |
| MOT-01 | No feature acts without consent. Notifications are opt-in, can be set per category, and are off by default for marketing. | Research (SDT) |
| MOT-02 | Gamification (streaks, badges) stays out of work tools unless it tracks real task competence. Users can always turn it off. | Research (meta-analysis, mixed) |
| DECEPT-01 | Cancelling takes no more steps than signing up, and works through the same channel. | Standard (DSA 25(3)(c), FTC/ROSCA, DMCC) |
| DECEPT-02 | No false urgency or scarcity: every timer and stock claim rests on real data. | Standard (UCPD Annex I, FTC) |
| DECEPT-03 | Decline options have equal visual weight and neutral wording. No confirmshaming. | Standard (DSA 25(3)(a)) |
| DECEPT-04 | Once a user declines, the prompt does not reappear in the same context. | Standard (DSA 25(3)(b)) |
| DECEPT-05 | No pre-ticked consent or add-ons. Nothing goes into the basket automatically. | Standard (CJEU Planet49, Mathur) |
| DECEPT-06 | No hidden subscription: signup discloses free-trial conversion terms and reminders. | Standard (FTC, DFA proposed) |
| DECEPT-07 | Privacy settings don't make the most-sharing option the easiest path. | Standard (FTC Vizio, GDPR) |
| DECEPT-08 | Ads and sponsored items carry a label. No fake activity messages. | Standard (FTC) |
| DECEPT-09 | No trick wording: no double negatives or confusing questions that cause an unintended choice. | Research (Mathur trick questions) plus Brignull |
| DECEPT-10 | No forced action: getting what the user came for never requires an unrelated condition, such as forced enrollment or sharing data. | Research (Mathur forced enrollment, Gray) plus FTC |
| DECEPT-11 | No comparison prevention or currency confusion: prices are comparable, and real money is never hidden behind a virtual currency. | Practitioner (Brignull) plus CMA evidence review |

DECEPT-09 to DECEPT-11 extend the draft list from the Brignull catalogue and Mathur categories
above.

## Do not use as a rule

- **Hick-Hyman: "Hick's law means fewer menu items."** A single paradigm; folklore when applied
  to menus. Liu et al., CHI 2020 [F]
  <https://researchportal.ip-paris.fr/en/publications/how-relevant-is-hicks-law-for-hci/> argue four
  points. The law argues *against* "less is better". A log-shaped timing curve does not prove Hick.
  Stimulus-response tasks rarely match HCI work. Visual search and decision-making are what
  matter. Scanning a menu with no known order takes linear time, so Hick does not apply [S].
- **Miller: "7±2 items per menu."** Superseded. Miller's number was about recall span. Cowan 2001,
  BBS 24(1) [S] <https://pubmed.ncbi.nlm.nih.gov/11515286/> puts the limit at about 4 chunks (3 to
  5). Neither figure is a menu-length rule. Menus are recognition tasks, not recall. PSY-03 rests
  on Cowan's figure for memory across steps.
- **Doherty: "400 ms threshold makes apps addictive."** It comes from one industry report:
  Doherty and Thadani, IBM 1982. lawsofux [F] cites only that report. The IBM page would not load
  (TLS error), so the primary remains unverified. Barber and Lucas found a smaller, linear effect
  [S, via a blog]. Use the NN/g response-time limits instead.
- **Zeigarnik: "people remember unfinished tasks better, so show incomplete states to drive
  engagement."** The 2025 meta-analysis did not support it: Ghibellini and Meier 2025, HSSC 12,
  doi 10.1057/s41599-025-05000-w [S; Nature paywall redirect]. "The Zeigarnik effect lacks
  universal validity". The Ovsiankina effect (people tend to *resume* interrupted tasks) is
  general, and PSY-10 rests on it. A blog reports a recall ratio of about 0.99 and about 67%
  resumption; those numbers remain unverified.
- **"Beautiful means usable."** The effect is on perception, and small on performance (Thielsch
  2019). It can reverse (Tuch 2012).
- **Fogg B=MAP as a predictive law.** No independent validation.
- **Gamification raises engagement in SaaS.** The evidence comes from learning contexts, and the
  behavioural effect is unstable.
- **Tesler, Postel, Occam, Pareto, Parkinson.** Engineering maxims and aphorisms, not UX
  evidence.
- **Choice overload.** Scheibehenne et al. 2010 meta-analysis
  <https://abcwest.cogs.indiana.edu/pmwiki/pdf/scheibehenne.options.2010.pdf> found a mean effect
  of about zero, with high variance. Chernev 2015 names four moderators: set complexity, task
  difficulty, preference uncertainty, decision goal. Grade: Research, showing no general effect.
  Reduce options only when choices are complex and preferences uncertain. Never cite it as a law.
- **Loss aversion.** Contested. Gal and Rucker 2018 argue that people overgeneralize it
  <https://www.gsb.stanford.edu/faculty-research/publications/bringing-contingent-loss-aversion-down-earth-comment-gal-ruckers>.
  One meta-analysis found significant effects in only 6 of 19 studies. Loss framing also drifts
  into confirmshaming. Never build loss framing as a lever.
- **Colour psychology.** Weak and context-dependent; see [look-type-colour.md](./look-type-colour.md).
- **Generic trust seals as a fix.** Seals signal business verification, not security. Removing
  layout bugs matters more.

## Unverified

- Primary text not read for: Gray 2018 subtypes, the FTC 2022 report body, the CMA discussion paper
  PDF, and the IBM Doherty paper. The IBM page failed on TLS.
- The figures from Alaybek, Kivetz, Sailer and Homner, Thielsch and Ghibellini came from snippets
  or abstracts only.
- The EU UCPD 2021 guidance would not render, so this pass did not fetch it. The DECEPT checks
  cite it only through Annex I by name.
- The DMCC subscription start date conflicts across sources: spring 2027 or January 2027. One
  source's claim that a change of UK prime minister moved the date is suspect.
- The DSA Article 25 scope and the click-to-cancel status need checking before any legal claim
  rests on them. The standard uses them as design rules, not legal advice.
- Not fetched: the Saffer microinteractions book, NN/g on mental models, the DOET 2013 seven
  stages, Norman's emotional design, and the serial-position and von Restorff literature. The
  grades for those rest on general knowledge.
- No B2B-specific trust research found beyond NN/g and Baymard.
