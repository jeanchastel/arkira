# Look, type, colour, and voice checks

Run in step 7 against the brand adjectives, voice, and "not" list in the
product `DESIGN.md` section 1. Paths are relative to the harness root (see
`../SKILL.md`). Each line is one check: ID, what to check, and the
`governance/ux-standard.md` section that holds the rule and its values. Skip a
check whose rule does not name the product's profile.

These checks judge fit to purpose. Contrast, the type floor, tokens, and colour
roles belong to `theme/theme-standard.md` and the `ui-audit` standards sweep;
do not check them here. A line that names a `ui-audit` check shares its root
cause with that check; cite its finding ID when that report exists.

## Fit (LOOK)

- LOOK-01: a written record maps each brand adjective to type, colour, radius, density, and tone (Look and feel).
- LOOK-02: every lever points to one personality (Look and feel).
- LOOK-03: the layout is prototypical for the category; brand levers are distinctive, layout and interaction conventional (Look and feel).
- LOOK-04: visual complexity is moderate, with one clear focal point per screen; blur a screenshot to judge it (Look and feel).
- LOOK-05: hierarchy uses size, weight, and contrast before colour, and spacing groups before borders (Look and feel; `ui-audit` HIERARCHY-FLAT).
- LOOK-06: density matches the task and the users (Complexity).
- LOOK-07: a brochure site and its app share seed colour and type family, through the same system stack or a brand face recorded as a deviation; only the brochure site is expressive (Look and feel).
- LOOK-08: any usability claim rests on tasks, not praise for the look (Look and feel).
- LOOK-10: a brochure homepage says what the business does, in plain words, above the fold (Look and feel).
- LOOK-11: a brochure site has no autoplay without pause, no delayed hero, and no popup the law does not require (Look and feel).

## Type (TYPE)

- TYPE-01: the app uses the system sans stack, and no downloaded font ships without a deviation recorded in `DESIGN.md`; the type-family limit holds, the mono face does not count, and the display face appears only at heading sizes (Look and feel).
- TYPE-02: the UI face has legible features for the product's data and labels (Look and feel).
- TYPE-03: body and label text uses no weight below the regular weight (Look and feel).
- TYPE-04: the face covers every script the product ships (Look and feel).
- TYPE-05: a downloaded font recorded as a deviation has its licence recorded (Look and feel).
- TYPE-06: a downloaded font recorded as a deviation ships as subset WOFF2 with a matched fallback (Look and feel).
- TYPE-07: native text scales with the OS setting without truncating key content (Look and feel).

## Colour (COLOR)

- COLOR-01: the palette comes from a fixed OKLCH lightness ladder (Look and feel).
- COLOR-02: each ladder step has one documented use (Look and feel).
- COLOR-03: neutrals carry little accent chroma (Look and feel).
- COLOR-04: scored by `ui-audit` COLOR-OVERLOAD; cite its finding when a report exists (Look and feel).
- COLOR-05: scored by `ui-audit` COLOR-OVERLOAD; cite its finding when a report exists (Look and feel).
- COLOR-06: dark mode mirrors the ladder steps rather than inverting them (Look and feel).
- COLOR-07: the seed hue is distinct from the top competitors, or category convention is recorded as the reason (Look and feel).
- COLOR-08: no colour choice rests on colour psychology alone (Look and feel).
- COLOR-09: P3 colours keep sRGB fallbacks (Look and feel).

## Voice

- LOOK-09: `DESIGN.md` section 1 records a position on each tone scale, and copy in errors and success follows the user's state (Voice).

A failed LOOK-01 or LOOK-02 may propose re-running the `design-system` choosing
method (`skills/design-system/references/choosing.md`) as an Effort L fix
candidate.
