# Theme System Standard

Status: canonical. Synced to product repos via `/arkira-sync`.

## Switch

`design_token_discipline` in `ai-engineering/bootstrap/switches.json`. Default on.

## Three-Layer Model

1. Tokens (source of truth): W3C Design Tokens Format JSON. One base set plus a
   per-brand override set. Tokens reference each other (`{color.brand.500}`) and
   carry `$type` and `$value`. Color scales use OKLCH for perceptually even steps.
2. Pipeline: Style Dictionary compiles the JSON into CSS variables, wrapped into a
   Tailwind v4 `@theme` block.
3. Runtime and components: Tailwind v4 `@theme` exposes the tokens as utilities and
   runtime CSS variables; shadcn/ui semantic tokens (`background`, `foreground`,
   `primary`, `--radius`, ...) map onto them under `:root` and `.dark`. Dark mode
   and brand switching are selector-level token overrides, no rebuild.

## Component Stack

The default web stack has three parts:

1. Tailwind CSS v4 for styling and the `@theme` tokens.
2. Base UI (`@base-ui/react`) for accessible component behaviour.
3. shadcn/ui, Base UI variant, to generate the component source into the repo.

New apps start from shadcn with Base UI. Existing apps keep their components,
adopt the token names, and add shadcn components only when they build new ones.
The shadcn token names apply whether or not a repo uses the shadcn CLI.

## Token Taxonomy

- Primitive scales: color (OKLCH), spacing, radius, typography, shadow, and
  motion. Motion primitives are `duration.fast` (`150ms`), `duration.base`
  (`250ms`), and `duration.slow` (`400ms`) with `$type: "duration"`; and
  `easing.standard` (`[0.4, 0, 0.2, 1]`), `easing.enter`
  (`[0, 0, 0.2, 1]`), and `easing.exit` (`[0.4, 0, 1, 1]`) with
  `$type: "cubicBezier"`.
- Semantic tokens: `background`, `foreground`, `primary`, `secondary`, `muted`,
  `accent`, `destructive`, `border`, `input`, `ring`, `--radius`, and the
  semantic motion pairs `--motion-page` (`duration.slow` + `easing.standard`),
  `--motion-shared` (`duration.base` + `easing.standard`), and
  `--motion-reveal` (`duration.fast` + `easing.enter`).
- System tokens: `--breakpoint-*`, `--target-min`.
- Semantic tokens reference primitives; components consume semantic tokens only.

## Brands and Dark Mode

- One base token set; each entity ships a brand override set that changes primitive
  values only.
- Dark mode overrides semantic tokens under `.dark`.
- Brand switching overrides primitives under a `[data-brand="..."]` selector.
- Components never branch on brand or mode; they read semantic tokens.

## Colour Roles

### Two Layers, shadcn First

Primitive OKLCH scales come first, then semantic roles. Components read roles
only. The roles are the shadcn/ui tokens. A product adds its own token only for
a role that shadcn does not have, and names it with the shadcn pattern (`x` and
`x-foreground`).

Aim for at most about 15 added tokens on top of the shadcn set. Stock shadcn
tokens do not count, used or not, including the `chart-*` and `sidebar-*` sets. Record each added token in the product
`DESIGN.md` with a reason.

### Minimum Role Set

Use the shadcn token in the second column. Add the token in the third column
only when the product needs that role.

| Role | shadcn token | Added token when needed |
| --- | --- | --- |
| Page background and text | `background`, `foreground` | |
| Panels and overlays | `card`, `popover` (with `-foreground`) | |
| Brand colour and its label | `primary`, `primary-foreground` | `primary-tint` for the tint rule |
| Secondary actions | `secondary`, `secondary-foreground` | |
| Hover and subtle highlight | `accent`, `accent-foreground` | `selected` for pressed or selected |
| Muted text and surfaces | `muted`, `muted-foreground` | `disabled-foreground` |
| Borders | `border`, `input` (field border) | `border-strong` for interactive borders |
| Focus ring | `ring` | |
| Danger | `destructive` (solid), `destructive-foreground` | `destructive-text` |
| Other status | | `success`, `info`, `warning`, each with `-foreground` and `-text` |
| Modal backdrop | | `scrim` |

Naming trap: in shadcn, `accent` is the subtle hover surface, not the brand
colour. The brand colour is `primary`. Never put the brand colour on `accent`.

Each status colour has a solid step (the fill, with `-foreground` as its label)
and a separate text step (`-text`, for status text on normal surfaces).

### State Values

Use the Material 3 overlays:

- hover 8%
- pressed and focus 12%
- disabled content 38%
- disabled container 12%

### Tint Rule

Brand (`primary`) and status tints follow one rule, applied with opacity
modifiers, not per-use shades. The default is a 10% fill and a 40% border. A
product may set other values in `DESIGN.md`, as long as it uses one rule
everywhere.

### Contrast Floors

| Role | Floor |
| --- | --- |
| Text and status text, on every surface they appear on | 4.5:1 |
| On-colour labels, on their fill | 4.5:1 |
| Placeholder text that is the only visible label | 4.5:1 |
| Field borders and the focus ring | 3:1 |
| Disabled content | Exempt (WCAG 1.4.3) |

Check the floors with a unit test over the token values, not by eye. The test
resolves CSS variables before it measures, and it checks every role in light
mode and in dark mode. A pair often passes in one mode and fails in the other.

### Defect Rules

- Status hues are conventional and saturated. For example, use Tailwind
  `red-600` for a danger fill and `red-400` for danger text on dark. Avoid dark,
  low-chroma shades that read as a different colour.
- Filled buttons keep their on-colour label on hover and active. Generic hover
  rules never set text colour.
- JS colour and contrast helpers accept CSS variables and resolve them, or they
  receive resolved values. A helper that cannot parse a value throws an error.
  It never falls back silently.
- A guard test rejects raw colours in component class strings. It catches hex
  and named colours, Tailwind arbitrary values (including ones followed by `_`),
  and `var()` fallbacks such as `bg-(--x,#hex)`. Artwork, print output, and
  colours that carry data meaning go on an allowlist with a reason.

### Verification

- Token refactor: take a computed-style baseline of every screen at rest, and
  of each interactive element in its hover, focus, and active states, with
  Playwright. Then compare after the refactor. Zero differences proves the
  refactor changed nothing visible.
- Consolidation: review rendered before and after mockups before merging any
  colour that changes.

Existing repos pick this section up through the advisory review pass and their
next design audit. Nothing forces a retrofit, and no fleet-wide task follows.

## Responsive and Mobile Token Layer

- Breakpoints are tokens (`--breakpoint-*`), rem-based, mobile-first. Unprefixed
  utilities are mobile; `md:` and `lg:` enhance upward.
- Use container queries for component-level responsiveness; reserve viewport
  breakpoints for page layout.
- Touch targets: `--target-min: 44px` is the floor for primary interactive targets
  (Apple HIG, WCAG 2.5.5 enhanced). 24px is the absolute minimum for dense inline
  controls (WCAG 2.5.8 AA). Use the `.target-min` utility.
- Safe areas: the app shell sets `viewport-fit=cover` and uses `env(safe-area-inset-*)`
  via the `.pad-safe` utility so content clears notches and home indicators.
- Tablet is a first-class layout, not a stretched phone.

## Typography Floor

Floors apply to shared web. Design-standard rule 2 picks the larger value: Windows
sets the regular-weight floor at 12, and Material and Fluent set body at 14.

- Body text defaults to 14px (`0.875rem`) on desktop web, and 16px is fine.
- The smallest text is 12px at regular weight. 11px is allowed only for short
  semibold or uppercase labels, such as a badge or a column header. Nothing goes
  below 11px.
- No Ultralight, Thin, or Light weight below 14px.
- Text inputs on mobile web are at least 16px, so iOS Safari does not zoom on focus.
- Sizes are set in `rem`, so browser text zoom and WCAG 1.4.4 resize work. Never
  disable zoom.
- Native apps follow their platform's text styles (design-standard rule 1). Apple
  minimums are 11 on iOS and 10 on macOS.
- The product renders at most 8 distinct font sizes, and adjacent sizes on the
  scale are at least 2px apart. Count rendered sizes, not declared tokens.

## Motion Token Layer

- Components and view-transition CSS consume the semantic `--motion-*` pairs.
  Raw millisecond values and cubic-bezier curves do not belong in component or
  transition styles.
- Under `@media (prefers-reduced-motion: reduce)`, override the semantic motion
  durations to `0ms`. Keep this selector-level override in the token pipeline,
  matching the dark-mode override pattern.
- This is the token home for the reduced-motion requirement already governed by
  `skills/a11y-audit-aa/SKILL.md` and
  `static-web/static-web-standard.md`; it does not duplicate that requirement.

## Token-Only Styling

Do:

- consume semantic tokens for all themed values
- change a brand or mode by changing tokens, not components
- keep OKLCH color scales

Do not:

- use raw hex or named colors for themed values
- hardcode Tailwind literals for themed values
- branch component logic on brand or mode
- duplicate token files per mode or brand when an override selector will do

## Pre-Ship Checklist

- tokens compile cleanly to CSS
- light and dark both render from the same semantic tokens
- at least one brand override verified by selector switch, no component change
- primary interactive targets meet `--target-min`
- no text below 12px, except 11px for short semibold or uppercase labels; body text 14px or larger
- mobile text inputs at 16px or larger
- at most 8 distinct rendered font sizes, adjacent sizes at least 2px apart
- layout reflows at 320px with no horizontal scroll
- safe-area insets respected on a notched device
- motion values come from semantic motion tokens
- reduced-motion override verified
- no raw hex or hardcoded themed literals in components
- colour roles meet their contrast floors, checked by a unit test
- no raw colours in component class strings, with a guard test and an allowlist
- filled-button hover and active keep the on-colour label
