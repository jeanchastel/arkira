# UX research: standards, methods, voice, and brochure sites

Evidence for the Context first, Principles, and Voice rules in [ux-standard.md](../ux-standard.md),
and for the brochure profile. This file is reference only. It carries no rules of its own and is
never loaded during an audit.

Grades use one four-level scale: Standard (formal standard), Research (research-backed),
Design-system rule, and Practitioner (practitioner opinion). Claims that rest on search snippets or
secondary sources are marked **[secondary]**; treat them as unverified.

This file comes from sections 1, 2, 5, and 6 of the first survey pass. Its psychology and look
sections live in [psychology-trust.md](./psychology-trust.md) and
[look-type-colour.md](./look-type-colour.md).

## Standards

**ISO 9241-110:2020, interaction principles.** Seen via <https://en.wikipedia.org/wiki/ISO_9241> and
<https://standards.iteh.ai/catalog/standards/iso/88ea5894-05f7-42cd-8f74-cd817ad8c0e5/iso-9241-110-2020>.
Grade: Standard. Reconfirmed in 2025. One check per principle:

- **Suitability for the user's tasks:** every step serves the user's goal, with no system-driven
  detours.
- **Self-descriptiveness:** information is visible and obvious, and processing status is shown
  clearly.
- **Conformity with user expectations:** the product follows platform and domain conventions.
- **Learnability:** a first-time user can find and remember how to do things.
- **Controllability:** the user sets pace and order, and can pause, undo or cancel.
- **Use error robustness:** errors are prevented, or easy to recover from.
- **User engagement:** the product invites continued use and builds trust. (This principle was new
  in 2020.)

**ISO 9241-11:2018, usability definition** **[secondary]**. <https://www.iso.org/standard/63500.html>
(blocked the fetch; confirmed by search). Grade: Standard.

- Usability is the extent to which specified users reach specified goals with effectiveness,
  efficiency and satisfaction, in a specified context of use.
- Every audit states the user, goal and context first. The standard does not prescribe metrics.

**ISO 9241-210:2019, human-centred design** **[secondary]**. <https://www.iso.org/standard/77520.html>.
Grade: Standard. Section 7 activities:

1. Understand and specify the context of use.
2. Specify user requirements.
3. Produce design solutions.
4. Evaluate against the requirements.
5. Iterate.

It does not cover methods.

**GOV.UK Service Standard.** <https://www.gov.uk/service-manual/service-standard>. Grade: Standard
for UK government; Practitioner elsewhere. Points that apply to a product:

- 1 Understand users and their needs.
- 2 Solve a whole problem: map the task end to end, including the steps outside the app.
- 3 Join up the experience across channels: email, app and support.
- 4 Make it simple to use.
- 5 Make sure everyone can use it.
- 8 Iterate frequently.
- 9 Be secure and protect privacy.
- 10 Define what success looks like.
- 14 Operate reliably.
- Skipped: 6, 7, 11, 12 and 13 (team, tooling and open-source points).

## Methods

**Cognitive walkthrough.** <https://www.nngroup.com/articles/cognitive-walkthroughs/>. Grade:
Research and Practitioner. At each step of a defined task, ask:

1. Will users try to achieve the right result?
2. Will users notice that the correct action is available?
3. Will users associate the correct action with the result they want?
4. After the action, will users see progress toward the goal?

- Any "no" marks that step as a failure.
- It tests learnability on specific tasks, from a new user's point of view. Heuristic evaluation
  covers the whole product from an analyst's point of view.
- It extends ui-audit's first-time-user walk and can run without users. The streamlined
  two-question form is in [workflow-complexity.md](./workflow-complexity.md).

**Task analysis.** <https://www.nngroup.com/articles/task-analysis/>. Grade: Research and Practitioner.

- Build a hierarchy: goal, then tasks, then subtasks, then "plans" (order and conditions).
- Score each task for count, frequency, cognitive complexity and time.
- Flag task counts that can be cut, and high-complexity steps (likely error points).

**Journey mapping.** <https://www.nngroup.com/articles/journey-mapping-101/>. Grade: Practitioner.

- Use one actor per map.
- Components: scenario and expectations, phases, actions/mindsets/emotions, opportunities with an
  owner and a metric.
- Plot emotion as a single line across phases.
- Label assumptions separately from research.

**Heuristic evaluation vs expert review.** Unverified: the NN/g comparison page returned 404. The
usual distinction: heuristic evaluation scores against a fixed list; an expert review is freeform
judgement. ui-audit already does the former.

**Kano model** **[secondary]**. <https://baymard.com/blog/kano-model> and
<https://en.wikipedia.com/wiki/Kano_model>. Grade: Research and Practitioner.

- Classify features as basic expectations (missing means anger), performance (more is better), or
  delighters.
- Delighters decay into basics over time.
- A proper Kano analysis needs user surveys. Without users, use it only as a sorting lens: never
  ship a delighter while a basic expectation is missing.

**HEART** (Rodden, Hutchinson and Fu, CHI 2010). <https://research.google.com/pubs/archive/36299.pdf>. Grade: Research.

- Categories: Happiness, Engagement, Adoption, Retention, Task success.
- For each, define Goals, then Signals, then Metrics.
- Pick a subset only. Engagement is often meaningless for mandatory work tools; prefer Task success
  and Happiness.
- Useful as a "define success" step for new work.

**SUS / UMUX-Lite.** <https://measuringu.com/?p=13630> and <https://measuringu.com/?p=28615>. Grade: Research.

- UMUX-Lite is two 7-point items, ease and capabilities. It correlates r≈.81 to .87 with SUS.
- Avoid the 3-point variant.
- Both need real respondents. Not usable in an audit with no users; can only be recommended as an
  in-app survey.

## Content and voice

**NN/g tone of voice.** <https://www.nngroup.com/articles/tone-of-voice-dimensions/>. Grade:
Research (small: n=50).

- Four dimensions: formal to casual, serious to funny, respectful to irreverent, matter-of-fact to
  enthusiastic.
- Pick a position on each dimension, plus a few tone words and some anti-tone words.
- Avoid the extremes.
- Keep the voice constant but adjust tone to the user's emotional state: errors are serious,
  success can be warmer.
- Effects are measurable but small, about 0.5 to 1 point on a 5-point scale.

Microcopy mechanics stay with the writing system. The UX checks to add: labels name the action;
error messages say what happened and what to do next; no confirmshaming in decline options.

## Brochure and marketing sites

**NN/g homepage guidelines.** <https://www.nngroup.com/articles/homepage-design-principles/>. Grade:
Research and Practitioner.

- Logo top-left, linked to home.
- A tagline stating what you do, with no "Welcome to…".
- Unique value stated in plain language.
- Relevant images, not decorative stock.
- Key content above the fold, with no false floors.
- Show specific examples rather than only category links.
- Specific call-to-action labels, never "Learn more".
- Visible primary navigation.
- Conventional layout.
- No autoplay without a pause control; respect reduced motion.
- No animation delay on the logo, headline or hero.
- No popups or splash screens unless legally required.

**Trust.** <https://www.nngroup.com/articles/trustworthy-design/>. Grade: Research and Practitioner.

- Polished design: no typos, no broken links.
- Prominent contact information.
- Prices, fees and policies disclosed up front, with no gated basics.
- Content that is complete and current.
- Real photos of the people behind the business.
- Testimonials from a range of customer types.
- Links to third-party reviews and press.

**Scan patterns.** <https://www.nngroup.com/articles/f-shaped-pattern-reading-web-content/>. Grade:
Research (eyetracking).

- The F-pattern is a failure mode of walls of text. Other patterns: layer-cake, spotted, marking,
  bypassing, commitment.
- Put key points in the first two paragraphs.
- Front-load headings with the most informative words.
- Bold sparingly; use descriptive links, bullets, and cut words.
- Design for layer-cake scanning, where headings carry the story.

**Baymard homepage and category usability.** <https://baymard.com/research/homepage-and-category-usability>.
Grade: Research (paywalled). E-commerce only, with 40+ guidelines. Low relevance for brochure
sites.

**Conversion vs trust.** Trust signals and disclosure up front can feel like they add friction.
NN/g's position is that disclosure up front is what earns conversion. Urgency and scarcity tactics
are deceptive-pattern fails.

## Draft checks

These extend the families in the other research files.

| ID | Check | Sources |
|---|---|---|
| FLOW-17 | The task is mapped end to end, including steps outside the app, and the experience joins up across email, app and support. | GOV.UK Service Standard points 2 and 3 |
| NAV-29 | Brochure site: logo top-left links home, primary navigation is visible, and calls to action carry specific labels, never "Learn more". | NN/g homepage guidelines |
| LOOK-09 | Voice: the product records a position on each of the four tone dimensions, plus tone and anti-tone words. Tone shifts with the user's state: errors serious, success warmer. | NN/g tone of voice |
| LOOK-10 | Brochure site: a tagline says what the business does, the unique value reads in plain language, key content sits above the fold with no false floor, images are relevant, and headings front-load the informative words. | NN/g homepage guidelines, NN/g scan patterns |
| LOOK-11 | Brochure site: no autoplay without a pause control, reduced motion respected, no animation delay on logo, headline or hero, and no popup or splash screen unless legally required. | NN/g homepage guidelines |

## Conflicts and resolutions

1. **System fonts:** Butterick says avoid them; Apple HIG and common Refactoring UI summaries say
   use them. Split: the system font for native apps and dense tools; a chosen typeface for brands
   and brochure sites. See [look-type-colour.md](./look-type-colour.md).
2. **Peak-end vs commercial goals:** a celebratory ending is fine; upsells at completion and
   exit-intent popups are banned.
3. **Aesthetic-usability:** polish raises perceived usability and also hides problems, so audits
   judge task success, not visual appeal.

## Unverified

- No body text came back from the NN/g expert-review and Kano pages. Claims tied to those are
  second-hand.
- ISO 9241-11 and 9241-210 were confirmed by search only; the ISO pages blocked the fetch.

## Do not use as a rule

- **Z-pattern reading.** No fetched source; treat as folklore.
- **SUS or UMUX-Lite scores in an audit.** They need real respondents; an expert audit has none.
- **Engagement as the success metric for a mandatory work tool.** HEART advises Task success and
  Happiness instead.
