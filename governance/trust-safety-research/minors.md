# Trust and safety research: minors

Evidence for the Minors rules in [trust-safety-standard.md](../trust-safety-standard.md): age assurance, teen safety, and child safety duties. This file is reference only. Audits never load it. The standard uses it only for its Minors section and for the adults-only gate.

The MINOR check IDs below are drafts. A check becomes a rule only when the standard cites it. A claim marked [unverified] never becomes a rule. Rejected claims sit only in the "Do not use as a rule" list.

Researched 2026-12-07. Scope: social products that are adults-only by default, with some products admitting teens aged 13 to 17. Stack: Next.js, Clerk, Supabase Postgres with RLS. Markets: US, EU, UK, Canada, Australia.

## Summary

- Self-declaration (asking for a birth date) is no longer accepted as effective age assurance for higher-risk services by Ofcom (January 2025) or the EU Commission's Article 28 guidelines (July 2025). It remains a lawful first gate and is still what COPPA's "neutral age screen" expects.
- Facial age estimation is fast and accurate away from the threshold but weak close to it. NIST FATE reports mean absolute error improving from 4.3 to 3.1 years on one dataset between 2014 and 2024. The Australian trial (2025) treats buffers above the legal age as necessary.
- Australia bars under-16s from holding accounts on age-restricted social media platforms from 2025-12-10. A new public social app serving Australia must self-assess whether it is in scope.
- In the UK, any user-to-user service children are likely to access must do a children's access assessment and, if in scope, a children's risk assessment and the Protection of Children Codes measures (in force 2025-07-25).
- In the EU, DSA Art 28 is in Section 3, which Art 19 disapplies for micro and small enterprises. Small apps are not bound by Art 28 or its guidelines, but GDPR Art 8 and Art 25 still apply, and the guidelines are the best design reference.
- US: COPPA amendments took effect 2025-06-23 with compliance from 2026-04-22. State law is a moving target of age verification, parental consent, and app-store age signal laws, several under injunction or appeal. California AB 1043 adds an OS-level age signal from 2027-01-01.
- Teen safe defaults are now consistent across regulators and large platforms: private by default, no DMs from unknown adults, no recommendation of teen accounts to adults, location off, and quiet hours.

## Grading key

Standard = law, regulator code, NIST, or formal standard. Research = peer-reviewed or rigorous study, including government-run technology trials. Industry framework = multi-company or professional body framework. Practitioner = vendor or platform docs, blogs. [unverified] = not checked against the primary source in this pass.

## Core sources

| Source | URL | Date | Grade |
|---|---|---|---|
| Ofcom, Guidance on highly effective age assurance (Part 3 and Part 5) | <https://www.ofcom.org.uk/online-safety/protecting-children/age-assurance> | 2025-01-16 | Standard |
| Ofcom, Rapid assessment of highly effective age assurance at 16 | <https://www.ofcom.org.uk/siteassets/resources/documents/online-safety/protecting-children/rapid-assessment-of-highly-effective-age-assurance-at-16.pdf> | 2026 [unverified date] | Standard (regulator assessment) |
| Ofcom, Statement: Protecting children from harms online (Protection of Children Codes, children's risk assessment guidance) | <https://www.ofcom.org.uk/online-safety/illegal-and-harmful-content/statement-protecting-children-from-harms-online> | Issued 2025-07-04, in force 2025-07-25; amendments in force 2026-11-02 [unverified] | Standard |
| Ofcom, Additional Safety Measures statement (safety defaults for child users) | <https://www.ofcom.org.uk/online-safety/illegal-and-harmful-content/online-safety-additional-safety-measures> | 2026 [unverified date] | Standard |
| UK ICO, Age Appropriate Design Code (Children's Code) | <https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/childrens-information/childrens-code-guidance-and-resources/> | In force 2021-09-02 | Standard (statutory code) |
| European Commission, Guidelines on measures to ensure a high level of privacy, safety and security for minors online (Art 28(4) DSA), C/2025/5519 | <https://eur-lex.europa.eu/eli/C/2025/5519/oj> | 2025-07-14 | Standard (regulator guidance) |
| EDPB comments on the draft Art 28 guidelines | <https://www.edpb.europa.eu/system/files/2025-06/edpb_comments_europeancommission_article_28_dsa_en.pdf> | 2025-06 | Standard (regulator opinion) |
| EU DSA Arts 19 and 28; GDPR Arts 8 and 25 | <https://eur-lex.europa.eu/eli/reg/2022/2065/oj> and <https://eur-lex.europa.eu/eli/reg/2016/679/oj> | 2022; 2016 | Standard |
| Australia, Age Assurance Technology Trial final report (Parts A to E) | <https://www.infrastructure.gov.au/department/media/publications/age-assurance-technology-trial-final-report> | 2025-08 to 2025-09 | Research (government-run trial) |
| Australia, Online Safety Amendment (Social Media Minimum Age) Act and eSafety regulatory guidance | <https://www.esafety.gov.au/about-us/industry-regulation/social-media-age-restrictions> | Obligation from 2025-12-10; guidance 2025-09-16 | Standard |
| eSafety, SMMA compliance update | <https://www.esafety.gov.au/sites/default/files/2026-03/SocialMediaMinimumAgeComplianceUpdateMarch2026.pdf> | 2026-03 | Standard (regulator report) |
| FTC, COPPA Rule amendments (Federal Register 2025-05904) | <https://www.federalregister.gov/documents/2025/04/22/2025-05904/childrens-online-privacy-protection-rule> | Published 2025-04-22, effective 2025-06-23, compliance 2026-04-22 | Standard |
| FTC, COPPA FAQ (neutral age screen, actual knowledge) | <https://www.ftc.gov/business-guidance/resources/complying-coppa-frequently-asked-questions> | Living | Standard (regulator guidance) |
| California AB 1043, Digital Age Assurance Act | <https://calmatters.digitaldemocracy.org/bills/ca_202520260ab1043> | Signed 2025-10-13, operative 2027-01-01 | Standard |
| Future of Privacy Forum, Comparing enacted App Store Accountability Acts | <https://fpf.org/blog/comparing-enacted-app-store-accountability-acts/> | 2026 | Practitioner (policy analysis) |
| Texas SB 2420 litigation (CCIA v. Paxton), Fifth Circuit stay | <https://www.ca5.uscourts.gov/opinions/pub/26/26-50001-CV0.pdf> | Injunction 2025-12-23; stay 2026-05-28; SCOTUS order 2026-07 [unverified] | Standard (court rulings) |
| Free Speech Coalition v. Paxton, US Supreme Court | <https://www.supremecourt.gov/opinions/24pdf/23-1122_3e04.pdf> | 2025-06-27 [unverified URL] | Standard |
| NIST IR 8525, Face Analysis Technology Evaluation: Age Estimation and Verification; FATE AEV live results | <https://nvlpubs.nist.gov/nistpubs/ir/2024/NIST.IR.8525.pdf> and <https://pages.nist.gov/frvt/html/frvt_age_estimation.html> | 2024-05, updated 2025-08-28 | Research (NIST evaluation) |
| IEEE 2089.1-2024, Standard for Online Age Verification | <https://standards.ieee.org/ieee/2089.1/11098/> | 2024 [unverified] | Standard |
| ISO/IEC 27566-1, Age assurance systems: Framework | <https://www.iso.org/standard/88143.html> | 2025 [unverified] | Standard |
| Meta, Instagram Teen Accounts | <https://about.instagram.com/blog/announcements/instagram-teen-accounts> | 2024-09-17 | Practitioner |
| Canada OPC, age assurance consultation and guidance | <https://www.priv.gc.ca/en/about-the-opc/what-we-do/consultations/> | 2024 to 2025 [unverified] | Standard (regulator guidance) |

## Age assurance methods

Three families, as both Ofcom and the EU guidelines use them:

| Method | How it works | Accuracy | Privacy | Legal acceptance |
|---|---|---|---|---|
| Self-declaration | User enters birth date or ticks a box | Trivially bypassed | Best | Not highly effective (Ofcom); generally insufficient for medium and high risk (EU guidelines; EDPB "serious doubts"). Accepted as COPPA neutral age screen. |
| Age estimation: facial | Selfie analysed by a model, image deleted | MAE about 3 years in NIST FATE on one dataset; varies by age, sex, and region of birth; weak near threshold | Medium (biometric processing, usually transient) | Capable of highly effective (Ofcom at 18 and at 16), with buffers and liveness |
| Age estimation: email or behavioural | Infers age from email use history or account behaviour | Varies; less public data [unverified] | Medium | Email-based estimation listed by Ofcom as capable [unverified scope] |
| Age verification: photo ID match | ID document plus selfie match | High if document checks and liveness work | Lowest (ID images); mitigated by third-party providers that return only an age result | Capable of highly effective |
| Age verification: credit card, open banking, mobile operator | Checks age via financial or telco record | High for adults; does not prove age for teens | Medium | Capable of highly effective at 18 (Ofcom); not useful for teen bands |
| Digital identity wallets and reusable age tokens | Third party attests "over 18" or age band | High, depends on issuer | Good (selective disclosure) | Capable (Ofcom). EU age verification blueprint and EUDI wallet aim to make this common [unverified rollout status] |
| OS or app store age signal | Device account provides an age band | Self-declared at setup under CA AB 1043; verified under some state app store laws | Good | CA AB 1043 from 2027-01-01; Utah, Texas, Louisiana, Alabama app store acts [status varies] |

Australian trial findings (Research, 2025): the trial found that providers can do age assurance privately and effectively, but no single method fits every case. Estimation tools were mostly fast (typically under 20 seconds) and highly accurate outside a buffer around the threshold. Accuracy dropped in poor conditions. The report treats buffers as necessary and recommends successive validation (a fallback to stronger checks for users near the threshold). Trade press read the report as implying a buffer near 21 to confirm 18+ [unverified interpretation, not in the report text checked].

Ofcom criteria: a method must be technically accurate, resistant to circumvention, reliable, and fair. Ofcom did not set numeric thresholds in 2025.

Candidate checks:
- **MINOR-01** Every product records its minimum age and the age assurance method used at each tier (signup, before restricted features, on signals of under-age use) in a written age assurance decision.
- **MINOR-02** Products that set a minimum age of 18 for legal or risk reasons (UK priority harms, adult content, Australia SMMA in-scope services) do not rely on self-declaration alone. They use a method Ofcom lists as capable of being highly effective.
- **MINOR-03** Age estimation results within a buffer of the threshold route the user to a stronger method (successive validation). The age assurance decision records and justifies the buffer value.
- **MINOR-04** Age assurance uses a third-party provider that returns an age result or band, not the underlying image or document. The app stores only the result, method, provider, and time.
- **MINOR-05** The neutral age screen asks for full birth date without suggesting a qualifying age, does not default to an adult date, and blocks an immediate retry with a different date after a refusal (FTC COPPA FAQ).
- **MINOR-06** From 2027-01-01, apps distributed in California request and honour the OS or app store age signal under AB 1043.

## Under-age users found on an adults-only product

Triggers: a user reports another user as under 18; the user states their age in a post or bio; moderation review; an OS or store age signal below 18; age estimation fails.

Law: COPPA applies once an operator has actual knowledge it collects personal information from a child under 13. It must then delete the data or obtain verifiable parental consent. GDPR Art 8 sets the digital consent age at 13 to 16 per member state. Australia SMMA requires reasonable steps to find and remove under-16 accounts on in-scope platforms. Ofcom expects services that bar children to enforce it with highly effective age assurance where children are at risk.

Candidate checks:
- **MINOR-07** The report menu has "this user may be under the minimum age", using the product's minimum age for the user's market (18 on an adults-only product). Such reports go to a priority queue.
- **MINOR-08** On a credible signal that the user is below that minimum age, the system restricts the account (no posting, no DMs, hidden from search and feeds) pending age assurance. The user can prove age through the stronger method to restore access.
- **MINOR-09** If age assurance confirms the user is under the minimum age, the system closes the account. For under-13 users, the system deletes personal information promptly, except what law requires it to keep, and records the deletion (COPPA).
- **MINOR-10** The system adds a closed under-age account's identifiers to a Clerk blocklist or app-side block for a set period to reduce instant re-signup. The decision records the period.
- **MINOR-11** Content involving a minor in a sexual context is never handled under this flow alone; it goes to the CSAM escalation (abuse-patterns.md ENF-19).

## Teen default settings (products that admit 13 to 17)

Evidence across regulators and platforms is consistent:
- ICO Children's Code: high privacy by default, geolocation off by default, no nudge techniques that weaken privacy, profiling off by default, data minimisation.
- EU Art 28 guidelines: minors' accounts at the highest level of privacy, safety, and security by default; private profiles; only accepted contacts can interact; location, microphone, and camera off; account recommendations off; persuasive features such as infinite scroll and autoplay off by default [details partly from commentary, check C/2025/5519 text].
- Ofcom Illegal Content Codes and 2026 additions: stop strangers contacting children; do not suggest child accounts as connections; hide child accounts' connection lists; safety defaults for child users on high-risk and large services [unverified detail].
- Instagram Teen Accounts (2024): private by default for under 18; messages only from people they follow or connect with; strictest sensitive-content setting; sleep mode 22:00 to 07:00; under-16s need parent permission to loosen settings.

Candidate checks:
- **MINOR-12** Teen accounts are private by default. Only approved followers see posts, profile details beyond display name and avatar, and connection lists.
- **MINOR-13** Adults cannot send DMs, message requests, or friend or follow requests to teen accounts unless the teen already follows them. RLS enforces this on the DM and request tables.
- **MINOR-14** Teen accounts do not appear in search, "people you may know", and recommendation surfaces shown to adults who are not connected.
- **MINOR-15** Location sharing, contact upload, and live features are off for teens by default, and precise location is unavailable to teens.
- **MINOR-16** Under-16 accounts cannot loosen MINOR-12 to MINOR-15 without a parental approval flow where parental tools exist. 16 to 17 year olds can change them after a plain-language warning.
- **MINOR-17** Teen accounts get quiet hours for notifications by default (for example 22:00 to 07:00 local time), and autoplay and infinite feeds are off by default.
- **MINOR-18** Teen data is not used for targeted advertising or behavioural profiling by default (COPPA amendments require separate consent for third-party ad disclosure for under-13s; ICO Code and DSA Art 28(2) bar profiling-based ads to known minors).

## Parental tools

Evidence: ICO Code standard 11 says that if parental monitoring exists, the child must get an age-appropriate explanation and an obvious sign during monitoring. EU guidelines treat parental tools as a complement, not a replacement, for safe defaults [unverified wording]. Platform practice (Instagram supervision) shows parents time spent, accounts followed, and lets them approve setting changes, without reading messages.

Candidate checks:
- **MINOR-19** Parental tools, where built, show oversight data (time, settings, connections) but not message content, and the teen sees a persistent indicator that supervision is on.
- **MINOR-20** Linking a parent account requires consent from both sides and either side can end it, with a notice to the other.
- **MINOR-21** Safe defaults apply whether or not a parent links. Parental tools never become the only protection.

## Child safety risk assessment duties

- UK: every user-to-user service in scope of the OSA must assess whether children are likely to access it (children's access assessment). If yes, it must do and keep up to date a children's risk assessment and apply the Protection of Children Codes. All services must also do an illegal content risk assessment, which includes grooming and CSAM risk.
- EU: Art 28 for platforms that are not micro or small; DSA systemic risk assessment only for VLOPs. GDPR DPIA when processing is likely high risk, which regulators say includes large-scale processing of children's data [unverified scope].
- Australia: BOSE expect reasonable steps to protect children; registered industry codes apply to social media services; SMMA self-assessment.
- US: no general federal child risk assessment duty. California AADC (with DPIA duties) sits largely under injunction [unverified current status]. Some state laws require harm assessments [unverified].

Candidate checks:
- **MINOR-22** Before launch in the UK, each product records a children's access assessment. If children are likely to access it or any part of it, including on an adults-only product, the product records a children's risk assessment for each such part and reviews it at least yearly and before any significant feature change.
- **MINOR-23** Each product records an illegal content risk assessment covering grooming, CSAM, and sextortion, with the controls chosen.
- **MINOR-24** Products that admit teens record a GDPR DPIA covering age assurance, defaults, and data flows.
- **MINOR-25** Products serving Australia record an SMMA self-assessment using eSafety's assessment and the March 2026 feature test (LAW-28 in the legal reference, pending counsel review). Only a product in scope applies a minimum age of 16 for Australian accounts.

## COPPA (under 13)

Facts: COPPA applies to services directed to children under 13, or with actual knowledge of collecting their personal information. The 2025 amendments took effect 2025-06-23, with compliance due 2026-04-22. New duties include separate verifiable parental consent for disclosure to third parties for targeted advertising, a written data retention policy posted publicly, and a written information security program. New consent methods include facial comparison against ID and "text plus".

Candidate checks:
- **MINOR-26** Products are not directed to children under 13, and say so in their terms. A neutral age screen refuses under-13 signups (MINOR-05).
- **MINOR-27** No product admits under-13 users without a separate legal review and a full COPPA program (notice, verifiable parental consent, retention policy, security program).
- **MINOR-28** The system deletes under-13 data collected in error on discovery and logs the event without storing the child's personal information in the log.

## State and national law watch (US and others)

Current as of research date, status changes often:
- Texas SB 2420 App Store Accountability Act: enjoined 2025-12-23; Fifth Circuit stayed the injunction 2026-05-28; a July 2026 Supreme Court order reportedly let Texas enforce it [unverified].
- Utah, Louisiana, Alabama app store acts enacted 2025 to 2026; Utah and Louisiana amended in 2026 [unverified effective dates].
- California AB 1043: OS providers collect age at setup and send a non-identifying bracket (under 13, 13 to 15, 16 to 17, 18+); developers request it at download and launch. Operative 2027-01-01. AB 1856 amends it [unverified status].
- Free Speech Coalition v. Paxton (2025): Supreme Court upheld age verification for sites with substantial sexual content under intermediate scrutiny.
- Mississippi HB 1126 and Florida HB 3 social media age laws are in force or in litigation [unverified current status].
- Canada: no federal online harms law in force (Bill C-63 died 2025-01) [unverified]; PIPEDA and Quebec Law 25 (consent of parent for under 14) apply.

Candidate checks:
- **MINOR-29** Each product keeps a jurisdiction register listing which minors' laws apply, the controls chosen for each, and a review date no more than six months out.

## Do not use as a rule

- Specific age estimation buffers (for example "21 to confirm 18") from trade press. Record the product's own buffer from the provider's certified accuracy data.
- Single MAE numbers from NIST as a vendor acceptance threshold. Results vary by age, sex, and region of birth; use the provider's per-threshold error rates.
- Self-declaration as sufficient for adult-only products in the UK or Australia SMMA scope.
- The EU Art 28 guidelines as binding on micro and small enterprises. They are a design reference for those firms.
- State law status lines above. Re-check before relying on any of them.
- Storing ID images or selfies in the app's own storage.
- Any claim marked [unverified] until checked against the primary source.
