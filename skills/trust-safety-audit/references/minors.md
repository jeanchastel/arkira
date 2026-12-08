# Minors checks

Run in step 8. Paths are relative to the harness root (see `../SKILL.md`). Each line is one check: ID, what to check, and the `governance/trust-safety-standard.md` section that holds the rule and its values. Every product is adults only by default. Run the first part on every product, adults only included. Run the teen part only when the confirmed ages admitted include users under 18; otherwise mark each teen line `not run: adults only`. Minimum ages and legal ages come from the LAW checks, pending counsel review; a finding names the check, not the age.

## Every product (MINOR)
- MINOR-01: a written decision records the minimum age and the age assurance method at each tier (Minors).
- MINOR-02: an adults-only minimum that rests on law or risk uses a method the section accepts, not self-declaration (Minors).
- MINOR-04: the age provider returns the result only, and the app stores no ID images or selfies (Minors).
- MINOR-05: the neutral age screen asks for a full birth date with no hint or adult default, and blocks an immediate retry (Minors).
- MINOR-07: the report menu has "this user may be under the minimum age" (Minors).
- MINOR-08: a credible under-age signal restricts the account until a stronger age check (Minors).
- MINOR-09: an account confirmed under the minimum age closes (Minors).
- MINOR-11: a sexual context involving a minor always goes to the CSAM flow (Minors).
- MINOR-22: a children's access assessment exists, and a children's risk assessment where children are likely to access a part (Risk assessment).
- MINOR-23: the harms register covers grooming, CSAM, and sextortion, with the controls chosen (Risk assessment).
- MINOR-26: the product is not directed to young children, the terms say so, and the age screen refuses those signups (Minors).
- MINOR-28: once MINOR-09 closes an account, its personal data is deleted on discovery only where LAW-23 requires deletion. Data the law requires keeping, such as data under an active preservation hold, is kept, and the log keeps none of the child's data (Minors).

## Teen rules, only when minors are admitted (MINOR)
- MINOR-12: teen accounts are private by default (Minors).
- MINOR-13: adults cannot DM or request a teen unless the teen follows them first, enforced in RLS and on the server (Minors).
- MINOR-14: teen accounts stay out of search and suggestions shown to unconnected adults (Minors).
- MINOR-15: location, contact upload, and live features are off for teens (Minors).
- MINOR-17: quiet hours are on, and autoplay and infinite feeds are off, by default (Minors).
- MINOR-18: no targeted ads or behavioural profiling of teen data by default (Minors).
- MINOR-19: parental tools never show message content, and the teen sees when supervision is on (Minors).
- MINOR-21: safe defaults apply whether or not a parent links (Minors).
- MINOR-24: a GDPR DPIA covers age assurance, defaults, and data flows (Minors).
- MINOR-27: no users below the COPPA age without separate legal review and a full COPPA program; confirm with counsel (Minors).
- MINOR-29: a jurisdiction register lists the minors' laws that apply and their controls; confirm with counsel (Minors).
