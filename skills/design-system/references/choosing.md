# Choosing a look

The method for a new product's type, palette, and mood, or for a deliberate
rebrand. Generate mode's competitor step runs it. Paths are relative to the
Arkira harness root. Rules and values live in `governance/ux-standard.md` (Look
and feel, Voice) and `theme/theme-standard.md`; this method names their
sections and copies no values.

## Inputs

- Purpose and audience, with the users, top tasks, and context of use from
  `DESIGN.md` section 1.
- Three brand adjectives and the "not" list, also from section 1. If they are
  missing, ask for them before step 1.
- Three to five competitors, or category leaders when the product has none.

## Steps

1. **Classify the surface.** A workflow app is calm and prototypical for its
   category. A brochure site may be expressive. A native app follows the
   platform (`mobile/native-app-standard.md`).
2. **Map each adjective to levers.** For each adjective, choose type, colour,
   radius, density, and tone, and write one reason per lever. Common pairings:
   precise or technical takes a neo-grotesque sans, small radius, compact
   density, and low chroma; warm takes a humanist or rounded sans, larger
   radius, and comfortable spacing; premium or editorial takes a serif for
   display only, small radius, and generous space; playful takes a rounded
   sans, large radius, and higher chroma. When two adjectives pull apart, the
   purpose decides. Check the result against the "not" list (ux-standard, Look
   and feel: one personality).
3. **Choose type.** The default is the system sans stack for the app's text,
   with the system mono stack for code or data. A serif display face is
   opt-in; try the system serif stack first. Any downloaded face is a
   deviation recorded in `DESIGN.md`. Check legibility, script coverage, and
   licence (ux-standard, Look and feel) and the minimum sizes (theme-standard,
   Typography Floor).
4. **Choose a seed colour.** Gather the competitors' hues. Pick a seed that
   stands apart from the category leader unless the category's convention
   requires that hue, and record which. No hue rests on colour psychology.
   Set its lightness so it works as `primary` with readable
   `primary-foreground` (theme-standard, Contrast Floors).
5. **Build the palette.** An OKLCH ramp on a fixed lightness ladder, a neutral
   from the shadcn base colour nearest the seed, and semantic colours nudged
   toward the seed but still recognisable. Map it onto the shadcn roles within
   the token budget (theme-standard, Colour Roles; Two Layers, shadcn First;
   Minimum Role Set). Dark mode mirrors the ladder (theme-standard, Brands and
   Dark Mode).
6. **Set radius, density, and tone.** One radius value from step 2. Density
   from the users and the task (ux-standard, Complexity), keeping touch targets
   (theme-standard, Responsive and Mobile Token Layer). Tone as a position on
   each tone scale (ux-standard, Voice); copy mechanics follow the writing
   system.
7. **Validate.** Build one screen of real components. View it in light, dark,
   and each colour-blindness simulation. Check contrast from the token values.
   Compare its layout with the category leaders for prototypicality.

## Output

Write each decision, with its reason, into the existing `DESIGN.md` sections:
the adjective-to-lever record and tone in 1. Brand & Personality, the seed,
ramp, and neutral in 2. Color System, faces and licence in 3. Typography,
density in 4. Spacing & Layout, and radius in 5. Elevation & Surfaces.
