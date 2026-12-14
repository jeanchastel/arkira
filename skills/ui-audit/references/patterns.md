# Pattern categories

For each category: list what to compare across screens, then pick the exemplar. A row in the matrix marks each screen `=` (matches the pattern), `~` (minor drift), `✗` (departs), or `n/a`.

| ID prefix | Category | Compare across screens |
|---|---|---|
| HEAD | Page headers and toolbars | Title style and position, subtitle or count, where view controls sit (group, filter, range, nav arrows), primary action placement, "today" or reset control |
| SECT | Section and card headers | Type role, count badges, collapse affordance, trailing actions, divider vs. card vs. none |
| ROW | List and row anatomy | Leading control (checkbox, drag handle), title weight, metadata columns and their order, pills vs. plain text, row height, row actions (hover, overflow, always visible), click target (row opens detail?) |
| STATE | Empty, loading, error | See states.md. Same message structure, same visual treatment, day-one empty vs. filter-empty |
| BTN | Buttons and labels | One primary per view, destructive styling, label verb and casing, icon-only buttons have names, same action has the same label everywhere |
| PICK | Pickers and chips | Same picker for the same field everywhere (date, priority, project, assignee), chip anatomy, clear and unset behavior |
| SPACE | Spacing and density | Page padding, gap scale, row height, density on phone vs. desktop, off-scale values |
| TYPE | Typography roles and scale | Which role (display, serif, sans, mono) is used for titles, metadata, numbers, labels; same role for the same content type on every screen. Count the distinct font sizes, weights, and letter-spacing values. Flag sizes off the type scale. Flag two sizes less than 2px apart as near-duplicates (theme-standard, Typography Floor) |
| COLOR | Color meaning | Status tones, priority, project or category colors, destructive red, "selected" vs. "today" vs. "overdue"; one meaning per hue, legend where needed |
| INT | Hover, selection, focus | Hover feedback, selected state, multi-select, visible focus ring, focus restored after closing overlays |
| KEY | Keyboard and context menu | Shortcuts work the same on every list-like view, arrow navigation, Enter opens, Escape closes, right-click menu offers the same actions everywhere |
| ACT | The same action on every surface | For each core action (create, plan or schedule, assign, complete, delete, start timer): which surfaces offer it, how it is triggered, whether it confirms or offers undo, what feedback follows |
| NAV | Navigation and orientation | Active view shown, where you are in time or hierarchy, back paths, deep links |
| PHONE | Phone layout | Navigation pattern, touch targets per theme-standard, Responsive and Mobile Token Layer, drawers vs. pages, horizontal overflow, hover-only affordances that vanish on touch |

## Action hierarchy (BTN)

Hierarchy levers in order of strength: position → size → weight → color. If importance disappears when the screen is viewed in greyscale, it was carried by color alone. One primary per view. Destructive actions get their own treatment and are never the pre-focused default. Interactive elements must look interactive at rest, not only on hover; on touch there is no hover.

## Component drift (all categories)

For each conceptual component (button, card shell, row, empty state, modal, picker): list every implementation and where it lives. Mark which differences are legitimate variants to fold into the shared primitive and which are accidental copies to delete. Name the canonical one.

## Proposed unified pattern

Each category in the report ends with a short spec: anatomy (parts in order), tokens and primitives used, states, keyboard behavior, and the exemplar screen it is drawn from.
