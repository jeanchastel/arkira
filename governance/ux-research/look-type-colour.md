# UX research: look and feel, type, and colour

Evidence for the Look and feel rules in [ux-standard.md](../ux-standard.md), and for choosing a
new product's look. This file is reference only. It carries no rules of its own, and audits never
load it.

Grades use one four-level scale: Standard (formal standard or platform guideline), Research
(research-backed), Design-system rule, and Practitioner (practitioner opinion). Folklore and
rejected claims sit only in the "Do not use as a rule" list at the end.

The research fetched primary sources for most of the brief. Three gaps remain. Google Fonts
Knowledge and m3.material.io load their content with JavaScript, so the fetcher got only page
titles (web.archive.org failed too). Apple's HIG did render through its JSON endpoint. For
Material 3, the GitHub material-components repos stood in for the docs site.

## Sources and usable rules

### Typography

**Apple HIG Typography.** <https://developer.apple.com/tutorials/data/design/human-interface-guidelines/typography.json>
(the JSON behind the page; about the first third read). Grade: Standard.

- Default and minimum text sizes: iOS 17/11pt, macOS 13/10pt, visionOS 17/12pt, watchOS 16/12pt.
- Prefer Regular, Medium, Semibold or Bold. Avoid Ultralight, Thin and Light at small sizes. A thin
  custom font goes above the recommended sizes.
- "Minimize the number of typefaces you use, even in a highly customized interface."
- Custom fonts support Dynamic Type and Bold Text the way system fonts do.
- Layout adapts to every text size: keep truncation to a minimum, cut columns as text grows, and
  keep the hierarchy stable.
- Three or more lines of text: no tight leading.
- System fonts are SF Pro (sans) and New York (serif). Never embed system fonts in the app.

**Apple HIG Color.** <https://developer.apple.com/tutorials/data/design/human-interface-guidelines/color.json>. Grade: Standard.

- A custom colour needs light, dark and increased-contrast variants.
- Never use one colour to mean two things. Brand-coloured text on a non-interactive element reads
  as a link.
- Never rely on colour alone. Add a label or glyph shape.
- An app with mostly monochrome content can use its brand colour as the accent.
- Use colour sparingly.
- Consider cultural meaning: red is danger in some cultures and positive in others.

**Material 3 type scale.** <https://github.com/material-components/material-web/blob/main/tokens/versions/v0_192/_md-sys-typescale.scss>
and <https://github.com/material-components/material-web/blob/main/docs/theming/typography.md>. Grade: Design-system rule.

- 5 roles (Display, Headline, Title, Body, Label) × 3 sizes. Body is 16/14/12px. Label is Medium
  weight. Display tops out at 57px.
- Only two typeface tokens: `brand` and `plain`. Brand covers display and headline; plain covers
  body and labels.
- At most one expressive face, kept to large sizes. Body and labels use a plain face.

**Linear UI redesign.** <https://linear.app/now/how-we-redesigned-the-linear-ui>. Grade: Practitioner.

- Inter Display for headings, regular Inter for everything else. This shows expressive and plain
  cuts from one family.

**NN/g, "Serif vs. Sans-Serif Fonts for HD Screens"** (Nielsen 2012).
<https://www.nngroup.com/articles/serif-vs-sans-serif-fonts-hd-screens/>. Grade: Practitioner,
summarising research.

- "Legibility research is inconclusive." Choose serif or sans for brand or mood.
- More than one or two families produces a "ransom-note effect." Avoid "overly fancy typefaces."

**Wallace et al. 2022, ACM TOCHI 29(4).** <https://jeffhuang.com/papers/Readability_TOCHI22.pdf>
(found by search; PDF not fetched). Grade: Research.

- 352 participants, 16 fonts. A person's fastest font was 35% faster than their slowest, with no
  loss of comprehension. The best font varies by person, and preference did not predict speed.
- No typeface is "most readable" for everyone. Judge legibility by its features (x-height,
  apertures, distinct glyphs), not by taste. Honour user text-size settings.

**Bernard et al. 2001, Usability News.** Grade: Research (unverified: found by search only).

- Secondary summaries report no serif/sans difference in legibility.

**Butterick, Practical Typography.** <https://practicaltypography.com/system-fonts.html>,
<https://practicaltypography.com/summary-of-key-rules.html> and
<https://practicaltypography.com/mixing-fonts.html>. Grade: Practitioner (expert).

- Avoid overused system fonts for professional writing. On screen the cost of a professional font
  is engineering effort. This conflicts with Apple and web.dev advice; see the conflicts below.
- Body text 15 to 25px on the web, line height 120 to 145%, line length 45 to 90 characters.
- One font is enough. A second is optional, a third is rare, four or more almost never.
- Give each font a fixed role. The safest pairing is two fonts from the same designer or
  superfamily.

**OFL FAQ.** <https://openfontlicense.org/ofl-faq/>. Grade: Standard.

- The OFL allows its fonts in webfonts, apps and commercial products.
- An app ships the copyright notice and licence text, for example in an About screen.
- You may not sell the font on its own.
- Subsetting counts as modification. Under a Reserved Font Name the subset normally needs a new
  name.

**web.dev, "Best practices for fonts".** <https://web.dev/articles/font-best-practices>. Grade: Design-system rule.

- WOFF2 only. Subset and use `unicode-range`. Use `system-ui` for body text where acceptable.
- A variable font pays off only when you use many weights.
- `font-display: optional` for body text, `swap` for brand text. Use `size-adjust` on the fallback.
- Preload sparingly. Use SVG, not icon fonts.

### Colour

**Material colour (M3).** <https://github.com/material-components/material-components-android/blob/master/docs/theming/Color.md>
and <https://github.com/material-foundation/material-color-utilities>. Grade: Design-system rule.

- One seed colour produces five key tonal palettes (primary, secondary, tertiary, neutral,
  neutral-variant) plus error, each with tones 0 to 100 in HCT.
- Role mapping, light/dark: primary 40/80, on-primary white/20, container 90/30, on-container
  10/90, surface neutral 98/6, outline neutral-variant 50/60.
- Harmonise brand colours by shifting hue toward primary.
- Derive dark mode by moving to mirrored tones. Do not invert colours.
- Unverified: people often quote the "tone gap of 50 guarantees 4.5:1" rule. The research could
  not check it.

**Radix Colors.** <https://www.radix-ui.com/colors/docs/palette-composition/understanding-the-scale>. Grade: Design-system rule.

- 12 steps: 1 to 2 backgrounds, 3 to 5 component background/hover/active, 6 to 8 borders and
  focus, 9 to 10 solid fill and its hover, 11 to 12 text.
- Step 11 guarantees APCA Lc 60 and step 12 Lc 90, both on step 2.

**Geist.** <https://vercel.com/geist/colors.md> and <https://vercel.com/geist/introduction>. Grade: Design-system rule.

- Steps 100 to 1000 have fixed uses, same pattern as Radix.
- Gray by default for text, icons, fills and borders.
- Only one level of colour on most surfaces.
- Logos and marketing material sit outside the product system.

**Stripe, "Accessible color systems".** <https://stripe.com/blog/accessible-color-systems>. Grade: Design-system rule.

- Every hue follows one perceptual lightness curve.
- Any two colours five levels apart meet 4.5:1. Four levels apart meet 3:1.
- Validate in real components, not swatches.

**Evil Martians, OKLCH articles.** <https://evilmartians.com/chronicles/oklch-in-css-why-quit-rgb-hsl>
and <https://evilmartians.com/chronicles/better-dynamic-themes-in-tailwind-with-oklch-color-magic>. Grade: Practitioner.

- Fix lightness per step and vary only hue. Use either fixed per-step chroma (consistent) or
  maximum chroma (vivid, landing pages).
- Their own correction: "OKLCH alone is not enough." Check contrast with APCA or WCAG.
- Practical chroma tops out below 0.37. Wrap P3 colours in `@media (color-gamut: p3)`.
- Unverified: Harmonizer and the `@evilmartians/harmony` package give equal contrast per level
  across hues (found by search; not fetched).

**Linear.** Same fetch as the Linear redesign above. Grade: Practitioner.

- Linear generates themes in LCH from three inputs (base, accent, contrast), down from 98
  variables.
- Limiting how much accent feeds the neutrals made the palette calmer.

**Refactoring UI, "Building your color palette".** <https://www.refactoringui.com/previews/building-your-color-palette>. Grade: Practitioner.

- 8 to 10 greys, 1 to 2 primaries, accents for semantic states. 9 shades each.
- Pick the base first (it works as a button background), then the edges (text and tinted
  background), then fill the gaps.
- Define shades up front. No on-the-fly `lighten()`/`darken()`.

**Tailwind v4 colours.** <https://tailwindcss.com/docs/colors>. Grade: Design-system rule.

- 26 families × 11 steps in OKLCH. Tinted neutrals: slate, gray, zinc, stone, taupe, mauve, mist,
  olive.

**shadcn theming.** <https://ui.shadcn.com/docs/theming>. Grade: Design-system rule.

- Base colours: Neutral, Stone, Zinc, Mauve, Olive, Mist, Taupe.
- `--radius` defaults to 0.625rem and scales sm 0.6×, md 0.8×, xl 1.4×.
- Custom colours: define in `:root`/`.dark`, then expose in `@theme inline`.

**Chrome DevTools, Rendering tab.** <https://developer.chrome.com/docs/devtools/rendering/apply-effects>. Grade: Design-system rule (tool).

- Emulates protanopia, deuteranopia, tritanopia, achromatopsia, blurred vision and reduced
  contrast.
- Check status colours under every simulation, not only contrast ratios.

**Colour psychology evidence.** Grade: Research, showing weak evidence.

- Elliot and Maier 2014 (abstract via <https://pubmed.ncbi.nlm.nih.gov/23808916/>) and Elliot 2015
  (fetched <https://www.frontiersin.org/articles/10.3389/fpsyg.2015.00368/full>, also at
  <https://pmc.ncbi.nlm.nih.gov/articles/PMC4383146/>): the field is "nascent." Studies have low
  power and depend on context. The authors warn against practical application. Only red
  effects replicated across five or more labs, and even those have contrary results.
- Unverified: Labrecque and Milne 2012 (JAMS 40(5)) links hue, saturation and value to brand
  personality. The abstract was behind a login.
- Never justify a hue with "blue means trust." Justify it by distinctiveness against competitors,
  category convention, contrast and CVD safety.

### Personality, judging fit, and calm defaults

**Refactoring UI personality levers.** Grade: Practitioner (secondary notes only, book text not
fetched; also <https://rfui-docs.onrender.com/choose-a-personality>, secondary).

- Font: serif reads elegant or classic, rounded sans reads playful.
- Radius: about 2 to 4px reads formal, 12px or more reads casual. Keep one radius across the app.
- Colour and language are levers too. Apply one personality to every lever.

**Calm Technology** (Amber Case). <https://calmtech.com/>. Grade: Practitioner.

- "Smallest possible amount of attention." "Make use of the periphery." "Minimum needed to solve
  the problem."
- Status lives in the periphery; colour marks state only.

**Primer.** <https://primer.style/>. Grade: Design-system rule.

- GitHub keeps Product UI and Brand UI (marketing) as separate systems.
- The "expressive vs functional" framing is the researcher's inference, not Primer's wording.

**Lindgaard et al. 2006, Behaviour and IT 25(2).** Grade: Research (unverified: search only).

- Visual appeal ratings after 50ms correlated highly with ratings after 500ms.

**Tuch et al. 2012, IJHCS 70(11).** <https://research.google/pubs/pub38315/> (search only). Grade: Research.

- Complexity affects appeal at 17ms. Prototypicality catches up with complexity by 50 to 1000ms.
- Participants judged sites low in complexity and high in prototypicality most appealing. They
  rated unfamiliar designs uglier even when simple.

**Reinecke and Gajos 2014, CHI.** <https://eecs.harvard.edu/~kgajos/papers/2014/reinecke14visual.shtml> (search only). Grade: Research.

- About 2.4M ratings from about 40k people.
- Appeal peaks at a moderate level of colourfulness and complexity, and the peak shifts with
  demographics.
- Education correlated negatively with a preference for colourful, complex sites.
- In their 2013 paper, complexity mattered far more than colourfulness.

**NN/g, aesthetic-usability effect.** <https://www.nngroup.com/articles/aesthetic-usability-effect/>. Grade: Research.

- Kurosu and Kashimura 1995: 252 participants. Rated aesthetics tracked perceived ease of use more
  than actual ease.
- Attractiveness forgives minor problems, not major ones, and it hides problems in testing.
- Never accept "users like the look" as usability evidence.

## How to choose a look for a new product (research draft)

This draft feeds the design-system choosing method. **Inputs:** purpose, audience, three brand
adjectives, and 3 to 5 competitors.

1. **Classify the surface.** Workflow app means calm and prototypical. Brochure site means
   expressive. Expo app means platform-native.
2. **Map each adjective to levers**, writing a reason for each.
   - Precise or technical: neo-grotesque sans, radius 4 to 6px, compact, low chroma.
   - Warm or friendly: humanist or rounded sans, radius 10 to 12px, comfortable spacing, warmer
     neutral.
   - Premium or editorial: serif for display only, small radius, generous whitespace,
     near-monochrome.
   - Playful: rounded sans, radius 12px or more, higher chroma, livelier motion within the motion
     tokens.
   - If two adjectives conflict, the purpose decides.
3. **Choose type.** App body text: system UI (`system-ui`, or SF on iOS) or one OFL sans that
   passes TYPE-02. At most one display face, from the same family or superfamily, used only at
   heading and display sizes. Apps get two families at most. Native: `useFonts`/expo-font is the
   usual route (unverified). Custom faces scale with Dynamic Type.
4. **Choose the seed colour.** Gather competitor hues. Pick a hue at least 30° away from the
   category leader, unless convention demands that hue, as with finance or health. The 30° figure
   is the researcher's heuristic, not from a source. Set the seed's lightness so it works as `--primary` with
   `--primary-foreground` at 4.5:1 or better.
5. **Build the palette in OKLCH.** Use a fixed lightness ladder (Tailwind-like 50 to 950, or Radix
   1 to 12) and fixed chroma per step. Neutral: the shadcn base colour closest to the seed hue.
   Neutrals take little or no accent chroma. Harmonise semantic colours toward the seed hue but
   keep them recognisable. Dark mode mirrors lightness steps; re-check contrast.
6. **Set radius.** One `--radius` value from step 2.
7. **Set density.** Workflow and data apps get compact rows with comfortable form controls.
   Brochure sites get generous spacing. Respect the theme standard's touch targets.
8. **Set tone.** Interface copy register matches the adjectives, via the writing system.
9. **Validate.** Build a screen of real components in light, dark and every CVD simulation. Then
   run a 5-second (or 50ms) first-impression test and a prototypicality check against category
   leaders.

**Outputs:** typeface(s) with licence, seed colour and OKLCH ramp, neutral base, `--radius`,
density mode, tone note, and a decision record mapping adjectives to levers.

## Draft checks

| ID | Check |
|---|---|
| LOOK-01 | A written record maps each of the 3 adjectives to type, colour, radius, density and tone. |
| LOOK-02 | All levers point to the same personality (no playful radius with austere type). |
| LOOK-03 | The workflow app layout is prototypical for its category: nav, header and content where users expect them. |
| LOOK-04 | Visual complexity is moderate. A blurred screenshot shows one clear focal point per screen. |
| LOOK-05 | Hierarchy uses size, weight and contrast before colour. Gestalt grouping comes from spacing, not boxes. |
| LOOK-06 | Density matches the task: compact for data, comfortable for forms and onboarding. |
| LOOK-07 | Brochure site and app share seed colour and type family. The site uses the same system stack, or the app records the brand face as a deviation. Only the brochure site uses expressive scale or motion. |
| LOOK-08 | Usability evidence is task-based, not "looks good" feedback. |
| TYPE-01 | The app uses the system sans stack, with the system mono stack for code or data. No font is downloaded unless `DESIGN.md` records it as a deviation. Two families at most; the mono face does not count. The display face appears only at heading sizes or larger. |
| TYPE-02 | UI face has tabular figures, distinct Il1 and O0, a generous x-height, open apertures, and Regular through Bold. |
| TYPE-03 | No weights below 400 at body or label sizes. |
| TYPE-04 | Covers every language and script the product ships. |
| TYPE-05 | Only for a downloaded font recorded as a deviation: licence recorded. OFL notice in the native app. No Reserved Font Name breach from subsetting. |
| TYPE-06 | Only for a downloaded font recorded as a deviation: WOFF2, subset, `optional` for body and `swap` for display, `size-adjust` fallback, one or two preloads at most. |
| TYPE-07 | Native text scales with Dynamic Type or OS font scale without truncating key content. |
| COLOR-01 | Palette defined in OKLCH from a fixed lightness ladder. No runtime `lighten()`/`darken()`. |
| COLOR-02 | Each step has one documented use, following the Radix or Geist pattern. |
| COLOR-03 | Neutrals carry little or no accent chroma. Brand colour appears only on primary actions and focus. |
| COLOR-04 | No colour means two things. Brand hue is not used on non-interactive text. |
| COLOR-05 | Status is readable under protanopia, deuteranopia, tritanopia and achromatopsia because it has an icon or label too. |
| COLOR-06 | Dark mode comes from mirrored steps, then a contrast re-check. Not inverted. |
| COLOR-07 | Seed hue is distinct from the top competitors, or the record states that category convention requires it. |
| COLOR-08 | No colour choice rests only on colour-psychology claims. |
| COLOR-09 | P3 colours have sRGB fallbacks. |

LOOK-09 (voice), LOOK-10 and LOOK-11 (brochure sites) live in
[standards-and-methods.md](./standards-and-methods.md).

## Conflicts and resolutions

- **Butterick (professional fonts) vs Apple and web.dev (system fonts):** apps use system or one
  plain OFL face. Brochure sites may license or choose distinctive faces.
- **Distinctiveness vs prototypicality (Tuch):** be distinctive in brand levers (seed hue, display
  face, illustration) and prototypical in layout and interaction.
- **Refactoring UI "trust your eyes" vs algorithmic OKLCH:** generate algorithmically, hand-tune
  within ±0.02 lightness (the researcher's tolerance, not sourced), then re-check contrast.
- **Radix APCA vs WCAG 2 ratios:** the theme standard's WCAG floors stay binding. APCA is advisory.
- **M3 three accent palettes vs the theme standard's token budget:** use primary plus semantic
  colours only. Secondary and tertiary map onto shadcn `secondary`/`accent` as neutrals.
- **Reinecke's demographic peaks vs one global look:** audience data, where you have it, shifts how
  colourful and complex the look is. Otherwise default to moderate.

## Unverified

- **Not readable:** Google Fonts Knowledge (JavaScript pages and web.archive.org both failed),
  m3.material.io, the Labrecque and Milne abstract (paywall), and the full PDFs of Lindgaard,
  Bernard, Tuch and Reinecke (abstracts and summaries only). Treat their numbers as approximate.
- **Not checked:** the M3 "tone delta gives contrast" rule, Apple's "deference/clarity/depth" (not
  in the current HIG text read), the Refactoring UI personality chapter (secondary notes only), and
  Bringhurst.
- **Not researched:** moodboard methods, Expo font APIs, and Stripe brand choices beyond its colour
  post.
- **Researcher heuristics, not sourced:** the 30° hue distance and the ±0.02 tuning tolerance.

## Do not use as a rule

- **Colour psychology** ("blue means trust", colour-to-mood mappings). The field is nascent and
  underpowered (Elliot and Maier 2014, Elliot 2015).
- **Colour-to-mood examples** (pink is playful, gold is elegant). Refactoring UI offers them as
  opinion. They inherit the weak colour-psychology evidence above.
- **"Beautiful means usable."** Aesthetics shift perceived usability, not task success; see
  [psychology-trust.md](./psychology-trust.md).
- **"One most readable typeface."** Wallace 2022 found the best font varies by person.
- **The 30° hue distance and ±0.02 lightness tolerance as rules.** Unsourced heuristics; use them
  only as starting points.
