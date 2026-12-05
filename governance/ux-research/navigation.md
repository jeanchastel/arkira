# UX research: information architecture and navigation

Evidence for the Information architecture rules in [ux-standard.md](../ux-standard.md).
This file is reference only. It carries no rules of its own, and audits never load it.

Grades use one four-level scale. Standard means a formal or platform standard. Research means a
peer-reviewed or controlled study, or research-backed guidance. Design-system rule comes next.
Practitioner covers practitioner opinion, observed patterns, and methods. Folklore and rejected
claims sit only in the "Do not use as a rule" list at the end.

The research read about 40 primary pages. It read three groups of sources only second-hand,
through literature reviews or search summaries. They are the classic menu-depth papers, the
Material 3 site, and the Rosenfeld, Morville and Arango book. This file marks them "secondary".

## Sources and usable rules

### IA foundations

**NN/g, IA vs Navigation.** <https://www.nngroup.com/articles/ia-vs-navigation/>. Grade: Research.

- Define the IA (content inventory, grouping, labels) before choosing navigation components.
  Choosing components "on looks alone can force you to change an ideal IA".
- An inverted-L layout (top bar plus left sidebar) supports at most 4 tiers.

**NN/g, Navigation and IA tests.** <https://www.nngroup.com/articles/navigation-ia-tests/>. Grade: Research.

- Findability means locating something the user knows exists. Discoverability means noticing
  features the user did not know about.
- Before redesigning, find where the failure lies. It is either in the IA (labels and structure)
  or in the UI (visibility and placement).

**NN/g, Information scent.** <https://www.nngroup.com/articles/information-scent/>. Grade: Research.

- Labels are specific and self-explanatory. Avoid "More" and "Learn more".
- Avoid jargon and branded names. A label promises only what the destination delivers.

**Rosenfeld, Morville and Arango, *Information Architecture*, 4th edition.** Unverified. The
research confirmed the O'Reilly table of contents. The chapter returned HTTP 403. This file
attributes no rules to the book.

### Menu design, ordering and labels

**NN/g, Menu design checklist.** <https://www.nngroup.com/articles/menu-design/>. Grade: Research (17 rules).

- Keep navigation visible on large screens. Show the current location.
- Provide local navigation for sibling pages.
- Use clear, familiar labels with the key word first, left-aligned.
- Mark items that open submenus with a caret. Open submenus on click, not hover.
- Use no more than 2 tiers of dropdown. Put the most-used items nearest the trigger.
- Avoid novel navigation patterns.

**NN/g, Vertical navigation.** <https://www.nngroup.com/articles/vertical-nav/>. Grade: Research.

- A left sidebar suits a broad or growing IA. More than 7 to 9 items is acceptable "if you plan
  for it".
- Put less important items at the bottom. Use text labels, not icons alone.
- Do not hide desktop navigation behind a hamburger.
- Collapsing the sidebar to icons is acceptable in daily-use apps and discouraged for occasional
  use.

**NN/g, IA questions: navigation menus.** <https://www.nngroup.com/articles/ia-questions-navigation-menus/>. Grade: Research.

- The number of categories follows the scope of the content, not a fixed target.
- Do not order alphabetically by default. Put the most-used items first and keep related items
  adjacent.
- Alphabetize only standard labels, in lists of roughly 20 or more equal-weight items.
  Alphabetizing fewer than 10 items rarely helps.
- For a long list, show the popular items first, then link to the full A to Z list.

**NN/g, Alphabetical sorting must (mostly) die.** <https://www.nngroup.com/articles/alphabetical-sorting-must-mostly-die/>. Grade: Research.

- Use A to Z only for known-item lists where users know the exact name.
- Ordinal data follows its natural order. Otherwise order by domain logic, time or frequency.

**NN/g, Flat vs deep hierarchies.** <https://www.nngroup.com/articles/flat-vs-deep-hierarchy/>. Grade: Research.

- Prefer flat structures with specific, non-overlapping categories. Both extremes backfire.
- Deep structures need shortcuts and breadcrumbs.

**Breadth vs depth literature.** Secondary: TU Graz survey PDF
<https://courses.isds.tugraz.at/iaweb/surveys/ws2011/g4-survey-breadth-depth.pdf>, the Miller 1981
slide at <https://rauterberg.employee.id.tue.nl/lecturenotes/ID%20lecture-3/tsld030.htm>, and the
Larson and Czerwinski abstract at
<https://www.microsoft.com/en-us/research/publication/web-page-design-implications-memory-structure-scent-information-retrieval/>.
Grade: Research, read second-hand.

- Miller 1981 compared four ways to arrange 64 items, from 2 per level over 6 levels to all 64 on
  one level. Response time rose with depth.
- Snowberry et al. 1983 found visual scanning predicted performance better than memory span.
  Grouping similar items performed significantly better.
- Kiger 1984: broader structures had fewer errors and faster times. Search slowed above about 8
  items per menu, and users preferred 8 items per level over 2 levels.
- Larson and Czerwinski 1998: depth harmed performance, but a medium mix of breadth and depth beat
  the broadest structure.
- Norman and Chin 1988 and Bernard 2002 favour a "concave" shape: broad at the top, narrow in the
  middle levels, broad at the bottom.
- McDonald et al. 1982: layouts ordered by frequency and by similarity performed about the same.
  Layouts users arranged themselves performed worst.
- The "seven plus or minus two" rule does not apply to menus. It describes recall, and people
  scan menus.

**Shopify, App navigation guidelines.** <https://shopify.dev/docs/apps/design/navigation.md>. Grade: Design-system rule.

- At most 7 nav items. Item 7 and beyond collapse into "View more".
- Labels are nouns, not verbs: avoid "Manage" and "View".
- No separate Home item, because the app name links home.
- Keep main navigation out of the page header.
- Use tabs sparingly, never wrapping and never shifting position.
- Each page has one purpose and one primary action. Use the fewest categories possible.

**Carbon, UI shell header** (<https://carbondesignsystem.com/components/UI-shell-header/usage/>)
**and left panel** (<https://carbondesignsystem.com/components/UI-shell-left-panel/usage/>). Grade: Design-system rule.

- Use a left panel when there are more than 5 secondary items. It supports 2 tiers at most. Use
  in-page tabs below that.
- Header links are unique and contain no verbs.
- Header utilities run left to right: search, help, notifications, account, then the product
  switcher at the far right.

**Fluent 2, Nav.** <https://fluent2.microsoft.design/components/web/react/core/nav/usage>. Grade: Design-system rule.

- At most 2 levels, most important categories first, order kept consistent.
- Category headers expand and collapse but are not links. Icon-only nav is not supported.
- One secondary action per item, with more in an overflow menu.
- Do not put critical navigation in the footer.

**Primer, Navigation.** <https://primer.style/product/ui-patterns/navigation/>. Grade: Design-system rule.

- Sidebar items change the URL.
- Tabs that change the URL and tabs that only switch panels are never mixed in one set.
- Use breadcrumbs when a flow is deeper than 1 level. Use a back link when it is exactly 1 level
  deep.
- Filter menus hold about 15 items at most.
- Tab order follows visual order. Provide skip links.

**Atlassian, new navigation.** Blog: <https://www.atlassian.com/blog/design/designing-atlassians-new-navigation>.
Layout docs: <https://cdn.jsdelivr.net/npm/@atlaskit/navigation-system@9.2.1/constellation/layout/usage.mdx>.
Grade: Design-system rule, with research on 16 and 160 users.

- Product navigation moved to the sidebar. The top bar holds only universal actions: search
  and create.
- Item actions (star, delete) appear in the same place on every item.
- Users want to hide and customize items. Disclose progressively.
- Settings were hard to find at first in testing, so onboarding pointed users to them.
- Slot order (banner, top nav, side nav, main, panel) sets the tab order.

### SaaS reference apps

**Linear.** <https://linear.app/enablement/guide/navigating-linear> and
<https://linear.app/changelog/2024-12-18-personalized-sidebar>. Grade: Practitioner (observed pattern).

- Sidebar order: personal (Inbox, My Issues), then Workspace, then Teams, then Favorites.
- Cmd-K runs commands, `/` searches, and G-then-key jumps between areas.
- Users can hide items, reorder them, or move them under a "More" menu.

**Stripe.** <https://docs.stripe.com/dashboard/basics>. Grade: Practitioner (observed pattern).

- Core objects come first: Home, Balances, Transactions, Customers, Product catalog.
- A Shortcuts section holds pinned and recent pages.
- Products appear next, with less common ones under "More".
- Settings split into Personal, Account and Product. `?` lists keyboard shortcuts.

**shadcn/ui Sidebar.** <https://ui.shadcn.com/docs/components/sidebar>. Grade: Design-system rule (component convention).

- The workspace switcher goes in the sidebar header. The user menu and settings go in the footer.
- Sections form labelled groups that can collapse.
- Collapse modes are offcanvas, icon or none. Cmd-B toggles the sidebar.
- On mobile the sidebar opens as a sheet.

### Utility navigation, accounts and settings

**NN/g, Utility navigation.** <https://nngroup.com/articles/utility-navigation/>. Grade: Research.

- Sitewide utilities go top-right or next to the content they affect.
- Pair icons with text. Hiding utilities behind a gear icon or drawer can backfire.

**Baymard, Account drop-down structure.** <https://baymard.com/blog/account-drop-down-structure>. Grade: Research.

- Visually separate primary account paths from secondary ones. 71% of e-commerce sites do not.
- Ordering alone works only for about 5 links or fewer. Separation matters most above 10.
- Put the account or profile link first.

**Android, Settings guidelines.** <https://source.android.com/docs/core/settings/settings-guidelines>. Grade: Design-system rule.

- About 10 to 15 items per screen. Put frequently used settings first.
- Use an "Advanced" section only when it hides at least 3 items.
- Avoid labels like "General settings" and generic verbs (set, change, manage). Show each
  setting's current value as subtext.
- Settings search shows a breadcrumb for each result.

### Accelerators and command palettes

**NN/g, UI accelerators.** <https://www.nngroup.com/articles/ui-accelerators/>. Grade: Research.

- Accelerators are never the only way to do something.
- Reveal them gradually and show shortcuts inline in menus.

**Superhuman, command palette.** <https://blog.superhuman.com/how-to-build-a-remarkable-command-palette/>. Grade: Practitioner.

- One shortcut that works everywhere.
- Every action registered as a command.
- Fuzzy matching with synonyms, and each command shows its shortcut.
- Context changes the ranking, not visibility.

### Methods usable without recruiting users

**NN/g, Card sorting.** <https://www.nngroup.com/articles/card-sorting-definition/>. Grade: Research.

- 30 to 50 cards. At least 15 participants for qualitative work, 30 to 50 for quantitative.
- Closed sorts are weaker than tree tests for validation. Card sorts show only one level.

**NN/g, Tree testing.** <https://www.nngroup.com/articles/tree-testing/>. Grade: Research.

- Metrics: success, directness, time and first click.
- No numeric thresholds. Benchmark against the current tree.

**Bailey and Wolfson 2009, first click.** Secondary: <https://greatquestion.co/blog/first-click-testing-guide>,
<https://lyssna.com/guides/first-click-testing>; MeasuringU returned 403. Grade: Research, read second-hand.

- A correct first click led to about 87% task success, against about 46% after a wrong one.

**Object-oriented UX (OOUX).** Prater, A List Apart: <https://alistapart.com/article/object-oriented-ux/>. Grade: Practitioner (method).

- Highlight the recurring nouns in the domain to find the objects.
- Exclude collections, views and abstract nouns.
- Nest objects to define relationships. Derive actions after defining objects.
- "The content is the navigation". Persistent navigation is the "fire escape".
- ORCA stands for Objects, Relationships, Calls to action, Attributes. Its details come from
  secondary search results only.

**McGovern, Top tasks.** <https://alistapart.com/article/what-really-matters-focusing-on-top-tasks/>. Grade: Practitioner (survey-based).

- Top tasks number "usually less than 10, often less than five".
- Label in plain task nouns, not product, department or format names.
- Demote "tiny tasks".

### Mobile navigation

**NN/g, Hamburger menus.** <https://www.nngroup.com/articles/hamburger-menus/>. Grade: Research (179 participants, 6 sites).

- Desktop navigation use: hidden menu 27%, visible 48%, combined 50%. Hidden navigation made tasks
  at least 39% slower.
- Hidden navigation cut discoverability by more than 20%.
- On mobile, if there are 4 or fewer top-level items, show them all.

**NN/g, Mobile navigation patterns.** <https://www.nngroup.com/articles/mobile-navigation-patterns/>. Grade: Research.

- A tab bar fits about 4 to 5 items. Beyond 5, touch targets suffer.
- A hamburger is the least discoverable pattern. A hub screen suits apps where users stay in one
  area per session.

**Apple HIG, Tab bars.** <https://developer.apple.com/tutorials/data/design/human-interface-guidelines/tab-bars.json>. Grade: Standard (platform).

- Tabs are for navigation, never actions. Keep the tab bar visible, except under modals.
- Five or fewer tabs by default. Avoid the More tab.
- Never disable or hide a tab. If its content is empty, explain why.
- Use single-word labels with filled icons. Reserve badges for critical information.
- Each tab keeps its own navigation state.

**Apple HIG, Sidebars.** <https://developer.apple.com/tutorials/data/design/human-interface-guidelines/sidebars.json>. Grade: Standard (platform).

- At most 2 levels. Deeper data goes in a split view.
- Groups get short labels. Let users customize contents and order.
- Do not hide the sidebar by default.

**Android, Layout and navigation patterns.** <https://developer.android.com/design/ui/mobile/guides/layout-and-content/layout-and-nav-patterns>. Grade: Standard (platform).

- The bottom navigation bar holds 3 to 5 destinations at one level. It becomes a rail on large
  screens.
- Never use a bottom bar on large screens.
- A drawer holds more than 5 destinations but is less ideal.
- One floating action button (FAB) per screen.

**Material 3 site.** Unverified: m3.material.io renders with JavaScript and returned no content.
Three claims come from SAP and Microsoft mirrors seen only as search snippets. They are the rail
limit of 3 to 7 destinations, the drawer deprecation in Material 3 Expressive, and the bar minimum
of 2 versus 3.

## Draft checks

| ID | Check | Sources |
|---|---|---|
| NAV-01 | An object and task inventory exists before navigation. It lists domain nouns (excluding views and collections), their relationships, and the top 5 to 10 tasks. | OOUX, McGovern, NN/g IA vs Nav |
| NAV-02 | Every primary nav item maps to a core object or a top task. None maps to an internal team, technology or format. | McGovern, OOUX, Shopify |
| NAV-03 | Labels are nouns in the user's words, key word first, 1 to 2 words. No "Manage", "View", "Tools", "Resources", "General", "Misc" or "More" as a category. | Shopify, Carbon, Android settings, NN/g scent, NN/g menu |
| NAV-04 | Categories do not overlap. For each item, an expert can name one obvious home (an expert closed sort). Items with two plausible homes get flagged. | NN/g flat/deep, NN/g IA tests, card sort |
| NAV-05 | Primary sidebar has 7 or fewer items before a labelled group or "More". Above 5 items, use labelled groups. | Shopify, Carbon, Kiger, NN/g vertical |
| NAV-06 | Sidebar depth is 2 levels or fewer. Deeper content uses in-page tabs or list-detail views plus breadcrumbs. | Apple, Fluent, Carbon, NN/g local |
| NAV-07 | Overall shape: broad top level, narrow middle, broad leaf lists. | Norman and Chin, Bernard, Larson and Czerwinski |
| NAV-08 | Order within a group: the natural workflow sequence if one exists, otherwise frequency. Alphabetical only for known-name lists of about 20 or more. Never A to Z by default. | NN/g (two articles), McDonald |
| NAV-09 | The most frequent item is first. Low-priority items sit at the bottom of the sidebar. Critical items are never in the sidebar footer. | NN/g vertical, Fluent, Apple |
| NAV-10 | Items keep fixed positions. No reordering based on usage. Any personalization is user-initiated: pin, hide, reorder. | Sears (secondary), Linear, Apple |
| NAV-11 | Sidebar holds object and task areas. The top bar or sidebar header holds search, create and the workspace switcher. The footer or account menu holds user profile, personal settings and sign-out. | Atlassian, Carbon, shadcn, NN/g utility |
| NAV-12 | Settings split into Personal, Workspace (org) and per-feature. Workflow controls stay out of settings. | Stripe, Android, Microsoft (snippet) |
| NAV-13 | Settings screens hold about 15 items or fewer, frequent ones first, current value shown as subtext. "Advanced" only hides 3 or more items. | Android settings |
| NAV-14 | The account menu separates primary from secondary links visually, with the profile link first. | Baymard |
| NAV-15 | The sidebar marks the current location. If its parent group collapses, the sidebar marks the parent. | NN/g menu, Fluent |
| NAV-16 | Breadcrumbs appear at depth 2 or more. They reflect the hierarchy, not history. The current page is last and unlinked. | NN/g breadcrumbs, Primer |
| NAV-17 | Local navigation (tabs) shows siblings, looks less prominent than global nav, never wraps, and never mixes URL tabs with panel tabs. | NN/g local, Primer, Shopify |
| NAV-18 | Every nav item, and every tab that goes to a destination, changes the URL, so it can be deep-linked and the back button works. A tab set that only switches panels in place may keep the URL. One set never mixes both (NAV-17). | Primer |
| NAV-19 | Group headers that collapse are not links. Submenus show a chevron and open on click. | Fluent, NN/g menu |
| NAV-20 | Navigation is visible on desktop. No hamburger at widths of 768px or more. | NN/g hamburger, NN/g vertical, Apple |
| NAV-21 | Icons always have text labels. Only daily-use apps may collapse to icons, with tooltips, and expanded is the default. | NN/g vertical, Fluent, NN/g utility |
| NAV-22 | Cmd-K palette: one global shortcut, every nav destination and action registered, fuzzy matching with synonyms, shortcut shown. It is never the only path. | Superhuman, NN/g accelerators, Linear |
| NAV-23 | Pinned and Recent appear as their own labelled section, never mixed into the core nav. | Stripe, Linear, Atlassian |
| NAV-24 | The workspace switcher sits in one fixed place and always shows the current workspace. | Carbon, shadcn |
| NAV-25 | Mobile tab bar: 3 to 5 single-word tabs with icons. Navigation only, no create action as a tab. Always visible except under modals. No More tab. | Apple, Android, NN/g mobile |
| NAV-26 | Mobile tabs are never hidden or disabled. Each keeps its own stack state. An empty section explains why it is empty. | Apple |
| NAV-27 | Large screens use a sidebar or rail, never a stretched bottom bar. | Android, Apple |
| NAV-28 | Expert tree walk: for each top task, record the first click, directness and success through labels only. Any task with an ambiguous first click is a finding. | NN/g tree test, Bailey and Wolfson |

NAV-29 (brochure navigation) lives in [standards-and-methods.md](./standards-and-methods.md).

## Conflicts and resolutions

1. **Breadth vs depth.** Kiger and Bernard favour broad structures. Larson and Czerwinski found a
   medium structure beat the broadest one. Resolution: the concave rule (NAV-07). Keep the top
   level broad but grouped, and limit depth to 2.
2. **Item limits.** Shopify caps at 7. Carbon switches to a left panel above 5. NN/g says more
   than 9 is fine with planning. NN/g IA questions rejects fixed counts. Resolution: 7 is a review
   trigger for grouping, not a hard cap.
3. **Frequency vs sequence vs alphabetical.** McDonald found frequency and similarity layouts
   equal. A commonly cited Sears 1994 summary (unverified) says constant positions win after
   practice. Resolution: workflow order where one exists, frequency otherwise, positions fixed.
4. **Customization vs stability.** Apple, Linear and Atlassian encourage user customization.
   McDonald found layouts users arranged themselves performed worst. Resolution: good defaults
   first. Customization is optional, never required, and never automatic.
5. **Collapsing the sidebar.** shadcn offers offcanvas and icon modes. Apple says do not hide the
   sidebar by default. Fluent forbids icon-only nav. Resolution: expanded by default on
   desktop. Icon mode is user-chosen and only in daily-use apps.
6. **Home item.** Shopify says no separate Home item; Stripe and Linear have one. Resolution:
   include Home or Inbox only if it is a real dashboard or triage view. Never include it as a
   duplicate of the logo link.
7. **OOUX vs persistent nav.** OOUX calls the top nav a "fire escape". It favours navigating
   through content. NN/g and Apple want visible persistent navigation. Resolution: use both.
   Persistent navigation for the core objects, contextual links between related objects.
8. **Create in the tab bar.** Many apps put Create in a centre tab. Apple says tabs never hold
   actions. Resolution: in Expo apps, Create goes in the header or a FAB.

## Unverified

- **Primary papers:** the full texts of Miller 1981, Kiger 1984, Snowberry 1983, Larson and
  Czerwinski 1998, Zaphiris, and Bailey and Wolfson 2009. All findings above are second-hand.
- **Sears 1994 constant-position finding:** comes from a search summary only.
- **Rosenfeld, Morville and Arango chapter content:** blocked by a paywall.
- **Material 3 official rules:** rail and drawer counts, and the drawer deprecation, could not be
  read.
- **Atlassian side-nav details:** the guidance on starred and recent items and on item limits did
  not render.
- **Shopify Polaris component pages:** these now redirect to the newer app-design guidelines,
  and the research used those instead.
- **Stripe and Linear rationale:** neither has published design reasoning. This file records them
  as observed patterns only.
- **No primary source found:** jobs-to-be-done applied to navigation grouping (top tasks stands in
  for it); the serial position effect in menus, beyond secondary articles; any numeric pass mark
  for tree-test success or directness (NN/g gives none).

## Do not use as a rule

- **"Seven plus or minus two items per menu" (Miller).** It describes recall, and people
  scan menus. See [psychology-trust.md](./psychology-trust.md).
- **Hick's law as a menu-length rule.** Visual scanning and grouping predict menu performance, not
  the number of choices (Snowberry). See [psychology-trust.md](./psychology-trust.md).
- **A fixed category count.** NN/g IA questions rejects fixed counts; 7 is a review trigger only.
