# Navigation checks

Run in step 3. Paths are relative to the harness root (see `../SKILL.md`). Each
line is one check: ID, what to check, and the `governance/ux-standard.md`
section that holds the rule and its values. Skip a check whose rule does not
name the product's profile, and say so in the conformance section.

A line that names a `ui-audit` check shares its root cause with that check.
When a `ui-audit` report exists, cite its finding ID instead of filing again.

## Structure

- NAV-01: an object and task inventory exists before navigation is judged (Context first).
- NAV-02: every primary item maps to a domain object or a top task, never to a team, technology, or format (Information architecture; `ui-audit` PURPOSE-UNCLEAR for a screen under the wrong section).
- NAV-03: labels are nouns in the users' words, key word first, with no catch-all category names (Information architecture; `ui-audit` JARGON-LEAK).
- NAV-04: categories do not overlap, and each item has one obvious home (Information architecture).
- NAV-05: primary group size is within the review trigger, or uses labelled groups (Information architecture).
- NAV-06: sidebar depth is within the limit; deeper content uses tabs or list-detail views (Information architecture).
- NAV-07: the shape is broad at the top, narrow in the middle, broad at the leaves (Information architecture).

## Order and placement

- NAV-08: each group follows workflow sequence, then frequency; A to Z only for long known-name lists (Information architecture).
- NAV-09: in a group with no natural workflow sequence, the most frequent item comes first (NAV-08 wins otherwise), and no critical item sits in the sidebar footer (Information architecture).
- NAV-10: positions stay fixed; only the user personalises (Information architecture).
- NAV-11: search, create, and the workspace switcher sit at the top; account items sit in the footer or account menu (Information architecture).
- NAV-12: settings split into personal, workspace, and per-feature, with workflow controls kept out (Information architecture).
- NAV-13: each settings screen stays within its item limit and shows current values (Information architecture).
- NAV-14: the account menu puts primary links first, profile at the top (Information architecture).
- NAV-23: pinned and recent items have their own labelled section (Information architecture).
- NAV-24: the workspace switcher has one fixed place and shows the current workspace (Information architecture).

## Wayfinding

- NAV-15: the current location is marked, on the parent when its group collapses (Information architecture).
- NAV-16: breadcrumbs appear past the depth limit, follow the hierarchy, and leave the current page unlinked (Information architecture).
- NAV-17: local tabs show siblings, sit below global navigation in weight, never wrap, and never mix URL tabs with panel tabs in one set (Information architecture).
- NAV-18: every nav item, and every tab that goes to a destination, changes the URL; a panel-only tab set may keep it (Information architecture).
- NAV-19: collapsible group headers are not links; submenus show a chevron and open on click (Information architecture).
- NAV-20: desktop navigation stays visible, with no hamburger at desktop widths (Information architecture).
- NAV-21: icons carry text labels; only daily-use apps collapse to icons, expanded by default (Information architecture).

## Accelerators and mobile

- NAV-22: a command palette covers destinations and actions and is never the only path (Information architecture).
- NAV-25: the mobile tab bar has a few single-word tabs, for navigation only (Information architecture).
- NAV-26: no mobile tab hides or disables, and each keeps its own stack (Information architecture).
- NAV-27: large screens use a sidebar or rail, not a stretched tab bar (Information architecture).
- NAV-29: a brochure site's logo links home, navigation stays visible, and calls to action have specific labels (Information architecture).

## Expert tree walk

- NAV-28: for each top task, record the first click, directness, and success through labels alone. An ambiguous first click is a finding (Information architecture).

Record the walk in the report as one row per top task: task, first click,
direct or not, success, and the finding ID for any failure.
