# UX Standard

The harness-level experience standard. The [design standard](./design-standard.md) and the `ui-audit` skill ask whether a UI works as built. This standard asks whether it is the right experience: structure, flows, trust, and fit. New work follows it, and audits judge against it.

Findings are advisory, as with the design standard. Nothing here fails a gate or blocks a merge. This standard does not restate the [design standard](./design-standard.md), the [theme standard](../theme/theme-standard.md), or the [native app standard](../mobile/native-app-standard.md). It links to them, and they win where they set a value.

## Scope and profiles

- `W` workflow app: a signed-in tool people use to get work done.
- `N` native app: an iOS or Android app, Expo included. The native app standard also applies.
- `B` brochure site: a marketing or information site. Its top tasks are its visitors' goals.

Every rule ends with a tag: the profiles it applies to, research file and check IDs, and evidence grade. The research files are [navigation](./ux-research/navigation.md), [workflow-complexity](./ux-research/workflow-complexity.md), [psychology-trust](./ux-research/psychology-trust.md), [look-type-colour](./ux-research/look-type-colour.md), and [standards-and-methods](./ux-research/standards-and-methods.md). NAV lives in navigation. FLOW and CPLX live in workflow-complexity. PSY, MOT, TRUST, and DECEPT live in psychology-trust. LOOK, TYPE, and COLOR live in look-type-colour. Standards-and-methods adds FLOW-17, NAV-29, and LOOK-09 to LOOK-11.

Evidence bar. A rule may rest on a Standard, Research, a Design-system rule, or Practitioner guidance. Its tag shows which. Audit severity follows the consequence for users, not the grade. Folklore never becomes a rule.

Do not use as a rule. The research rejected each of these, and the named file gives the reason:

- Hick's law as a limit on menu length (`psychology-trust.md`, `navigation.md`).
- Miller's 7±2 as an item count (`psychology-trust.md`, `navigation.md`).
- The Zeigarnik effect (`psychology-trust.md`, `workflow-complexity.md`).
- Choice overload as a general law (`psychology-trust.md`).
- Loss aversion as a design lever (`psychology-trust.md`).
- Colour psychology, such as "blue means trust" (`look-type-colour.md`).
- The three-click rule and the 400 ms Doherty threshold (`workflow-complexity.md`, `psychology-trust.md`).

## Context first

- Name the users, the top tasks, and the context of use first. Judge nothing before that. `W N B; standards-and-methods.md ISO 9241-11, navigation.md NAV-01; Standard`
- Top tasks are few. Usually under 10, often under 5, ranked by frequency. Context of use says who, how often, and where. `W N B; standards-and-methods.md ISO 9241-11, navigation.md NAV-01; Practitioner`
- All three live in the product `DESIGN.md` section 1. Later audits reuse them. They ask again only after the product changes. `W N B; navigation.md NAV-01; Practitioner`
- Map each top task end to end, with steps outside the app. Email, app, and support join up. `W N; standards-and-methods.md FLOW-17; Standard`
- An audit with no users labels its results "estimated, no users". `W N B; workflow-complexity.md FLOW-01, FLOW-02; Practitioner`

## Principles

The seven ISO 9241-110 principles from `standards-and-methods.md`, grade Standard, for every profile. Each line names the checks that test it.

- Suitability for the user's tasks. Every step serves the user's goal. `FLOW-01, CPLX-04`
- Self-descriptiveness. Users see what each thing is and what the system is doing. `PSY-04, PSY-05`
- Conformity with user expectations. Platform and domain conventions hold. `PSY-06, LOOK-03`
- Learnability. A first-time user finds how to do a task and remembers it. `FLOW-01, CPLX-11`
- Controllability. Users set pace and order, and can pause, undo, or cancel. `FLOW-06, FLOW-14`
- Use error robustness. The product prevents errors and makes recovery easy. `FLOW-07, TRUST-04`
- User engagement. The product earns continued use and trust without tricks. `TRUST-01, DECEPT-01`

## Information architecture

- Derive navigation from the domain's objects and top tasks. No primary item maps to a team, technology, or format. `W N; navigation.md NAV-01, NAV-02; Practitioner`
- Labels are nouns in the user's words, key word first. "Manage", "View", "Tools", "General", "Misc", and "More" name no category. Each item has one obvious home. `W N B; navigation.md NAV-03, NAV-04; Research`
- Order a group by workflow sequence, then frequency. Use A to Z only for known-name lists of about 20 or more. Positions stay fixed, and only users personalise. `W N B; navigation.md NAV-08, NAV-09, NAV-10; Research and Practitioner`
- Group size is a review trigger, not a cap. Past 5 primary items, use labelled groups. Past 7, group them or add "More". `W; navigation.md NAV-05; Design-system rule`
- Keep sidebars to 2 levels: broad top, narrow middle, broad leaves. Deeper content uses tabs or list-detail views with breadcrumbs. `W N; navigation.md NAV-06, NAV-07, NAV-16; Standard and Research`
- The sidebar holds object and task areas. Search, create, and the workspace switcher sit at the top. Profile, personal settings, and sign-out sit in the footer or account menu, primary links first. Pinned and recent items get their own section. `W; navigation.md NAV-11, NAV-14, NAV-23, NAV-24; Design-system rule and Research`
- Mark the current location. Every nav item, and every tab that goes to a destination, changes the URL. A tab set that only switches panels may keep the URL. Desktop navigation stays visible, and icons carry text labels. Collapsible group headers are not links. Local tabs never wrap, and one tab set never mixes URL tabs with panel tabs. `W B; navigation.md NAV-15, NAV-17, NAV-18, NAV-19, NAV-20, NAV-21; Research and Design-system rule`
- Split settings into personal, workspace, and per-feature. Keep workflow controls out. A settings screen holds about 15 items and shows current values. `W N; navigation.md NAV-12, NAV-13; Design-system rule`
- A command palette and shortcuts serve frequent actions. They never form the only path. `W; navigation.md NAV-22, workflow-complexity.md CPLX-06; Research`
- A mobile tab bar holds 3 to 5 single-word tabs, for navigation only. No tab hides or disables, and each keeps its own stack. Large screens use a sidebar or rail. `N; navigation.md NAV-25, NAV-26, NAV-27; Standard`
- Walk each top task through the labels alone. An ambiguous first click is a finding. `W N B; navigation.md NAV-28; Research`
- A brochure logo links home. Navigation stays visible, and each call to action has a specific label. `B; standards-and-methods.md NAV-29; Research`

## Workflow

- Judge interaction cost, not clicks. Reading, scanning, typing, waiting, and memory all count. Estimate each core task with KLM. Compare it with the last audit or a competitor. `W N B; workflow-complexity.md FLOW-02; Practitioner and Research`
- Every step of a core task passes two questions. Will users know what to do? Will they know it worked? `W N B; workflow-complexity.md FLOW-01; Research`
- Cut fields before steps. Each field has a recorded reason. `W N B; workflow-complexity.md FLOW-03, CPLX-02; Research`
- Pick wizard or single page by user and frequency. Wizards suit novice, infrequent, branching, or fixed-order tasks. Repeat tasks get one page. Steps that users switch between share a screen. `W N; workflow-complexity.md FLOW-04, FLOW-05; Practitioner`
- Destructive and bulk actions offer undo by default. Confirm only when undo cannot work. The button names the item and the outcome. `W N; workflow-complexity.md FLOW-06; Practitioner`
- Constrain input and forgive formats. Show requirements before submit. An error keeps what the user typed. `W N B; workflow-complexity.md FLOW-07; Practitioner`
- Navigation, refresh, and backgrounding lose no work. Use autosave or an unsaved-changes guard. An autosaved form may also guard while edits stay unsaved, with autosave pending or failed. Never mix autosaved and explicitly saved controls in one form. `W N; workflow-complexity.md FLOW-08; Design-system rule`
- Interrupted work resumes with its state. Drafts, a continue entry point, and pending items stay visible. `W N; workflow-complexity.md FLOW-09, psychology-trust.md PSY-10; Research`
- Respond within 0.1 s. Past 1 s, show a busy state, with text from 2 s. Past 10 s, show percent done or "n of N" with cancel. Multistep progress stays honest, and finished work counts. `W N B; psychology-trust.md PSY-02, PSY-09, workflow-complexity.md FLOW-10, FLOW-11; Practitioner and Research`
- No dead ends. Success, empty, error, and denied states each offer a next action and a way back. `W N B; workflow-complexity.md FLOW-13, FLOW-14; Practitioner`
- Notifications separate action-required from passive. Passive events never interrupt. `W N; workflow-complexity.md FLOW-12; Research`
- Ask screening questions first. Branching hides the rest. `W N B; workflow-complexity.md FLOW-15; Standard`
- Users explore safely through preview, drafts, and version history. `W; workflow-complexity.md FLOW-16; Practitioner`

## Complexity

- Frequent actions come first. Secondary actions sit behind one labelled trigger, at most 2 levels deep. `W N; workflow-complexity.md CPLX-01; Practitioner`
- Defaults carry the complexity: smart defaults, prefill, and last-used values. Never ask for what the app knows. `W N B; workflow-complexity.md CPLX-03; Practitioner`
- Every feature serves a core task. Duplicate routes to one function are a finding. `W N; workflow-complexity.md CPLX-04; Research`
- Density matches the user. Repeat experts get dense single screens. Novices get staged layouts. `W N; workflow-complexity.md CPLX-08, look-type-colour.md LOOK-06; Practitioner`
- Each mode shows at least 2 cues. No slip in a mode loses data. Use a modal only when you need a response. `W N; workflow-complexity.md CPLX-05; Practitioner`
- Tables lead with a readable identifier and show active filters. They allow bulk actions and open deep edits in a side panel. `W; workflow-complexity.md CPLX-07, CPLX-09; Practitioner`
- An empty state explains the area and links to the first action. It never says "no data" while loading. `W N; workflow-complexity.md CPLX-10; Practitioner`
- No up-front tour. Help appears in context, at the moment of need. `W N; workflow-complexity.md CPLX-11; Research`

## Psychology and feedback

Only replicated findings, plus signifiers and clear status.

- Frequent targets are large and near the user's focus. `W N B; psychology-trust.md PSY-01; Research`
- No flow asks users to hold more than about 4 new items across steps. Show them instead. `W N; psychology-trust.md PSY-03; Research`
- Every interactive element has a visible signifier. Nothing static looks clickable. Status labels state the current state, with no double negatives. `W N B; psychology-trust.md PSY-04, PSY-05; Practitioner`
- Conventions follow the platform and the category. `W N B; psychology-trust.md PSY-06; Practitioner`
- Each key flow ends with a clear success state. No upsell or guilt modal follows it. `W N B; psychology-trust.md PSY-07; Research`
- Fix the three worst friction points in each core flow before any delight work. `W N B; psychology-trust.md PSY-08; Research`
- Notifications are opt-in, per category, with marketing off by default. Work tools carry no streaks or badges unless tied to real competence. `W N; psychology-trust.md MOT-01, MOT-02; Research`

## Trust

- The real organisation, a contact route, and policies are reachable from every page. `W N B; psychology-trust.md TRUST-01; Research`
- Full price, fees, and renewal terms appear before the payment form. `W N B; psychology-trust.md TRUST-02; Standard`
- Payment, sign-in, and landing pages have no typos, broken links, or layout bugs. `W N B; psychology-trust.md TRUST-03; Research`
- An error appears at its cause. It names the problem and gives a remedy, in a neutral tone. `W N B; psychology-trust.md TRUST-04; Practitioner`
- An outage message says what broke, what still works, and when the next update comes. `W N; psychology-trust.md TRUST-05; Practitioner`
- Ask for a permission in context, not at first launch, unless the app cannot work without it. An Apple pre-alert screen has one "Continue" button and no incentive. An Android rationale screen can be cancelled. A denial degrades gracefully, with no repeat prompt. `N W; psychology-trust.md TRUST-06, TRUST-07, TRUST-08; Standard`
- Testimonials name their source, or link to external reviews. `B W; psychology-trust.md TRUST-09; Practitioner`

## Deceptive patterns

Each item is a hard fail for every profile. Audit severity is Blocker. No deviation waives one.

- Cancelling takes no more steps than signing up, through the same channel. `W N B; psychology-trust.md DECEPT-01; Standard`
- Every timer and stock claim rests on real data. `W N B; psychology-trust.md DECEPT-02; Standard`
- Decline options get equal weight and neutral wording. A declined prompt stays gone in that context. `W N B; psychology-trust.md DECEPT-03, DECEPT-04; Standard`
- No consent box or add-on comes pre-ticked, and nothing goes into the basket unasked. Signup states trial conversion terms. `W N B; psychology-trust.md DECEPT-05, DECEPT-06; Standard`
- The most-sharing privacy option is never the easiest path. Ads carry a label, and activity messages are real. `W N B; psychology-trust.md DECEPT-07, DECEPT-08; Standard`
- Wording never tricks users into a choice. Getting what they came for needs no unrelated condition. `W N B; psychology-trust.md DECEPT-09, DECEPT-10; Research`
- Prices stay comparable. Real money never hides behind a virtual currency. `W N B; psychology-trust.md DECEPT-11; Practitioner`

## Look and feel

Fit to purpose. The theme standard owns contrast, the type floor, tokens, and colour roles. The design-system skill owns the method for choosing a look.

- A written record maps each brand adjective to type, colour, radius, density, and tone. Every lever points to one personality. `W N B; look-type-colour.md LOOK-01, LOOK-02; Practitioner`
- Layout is prototypical for the category. Be distinctive in brand levers and conventional in layout and interaction. `W N B; look-type-colour.md LOOK-03; Research`
- Visual complexity stays moderate, with one clear focal point per screen. `W N B; look-type-colour.md LOOK-04; Research`
- Hierarchy uses size, weight, and contrast before colour. Spacing groups items before borders do. `W N B; look-type-colour.md LOOK-05; Research`
- A brochure site and its app share seed colour and type family. The site may use the same system stack, or the app records the brand face as a deviation. Only the brochure site uses expressive scale or motion. `W B; look-type-colour.md LOOK-07; Design-system rule`
- Usability evidence comes from tasks, never from praise for the look. `W N B; look-type-colour.md LOOK-08; Research`
- Applications use the system sans stack and download no font. Device fonts cost no download bytes and stop products drifting to several families. A downloaded font is allowed only when `DESIGN.md` records it as a deviation with a reason, for example a brand display face. Use two type families at most; a monospace face for code or data does not count. The display face appears only at heading sizes. Body and labels use weight 400 or more. `W N B; look-type-colour.md TYPE-01, TYPE-03; Standard`
- The system stacks are:
  - Sans, for interface, body, and reading text: `-apple-system, BlinkMacSystemFont, system-ui, 'Segoe UI', Roboto, sans-serif`.
  - Mono, for code and tabular data: `ui-monospace, SFMono-Regular, Menlo, Consolas, monospace`.
  - Serif, opt-in only, for display titles when the brand asks for a serif: `ui-serif, Georgia, 'Times New Roman', serif`. Only WebKit supports `ui-serif`, so Chrome and Edge show Georgia and titles differ by browser.
- The UI face has legible features and covers every shipped script. A downloaded font records its licence. `W N B; look-type-colour.md TYPE-02, TYPE-04, TYPE-05; Research`
- Native text scales with the OS setting without truncating key content. A downloaded web font ships as subset WOFF2 with a matched fallback. `N W B; look-type-colour.md TYPE-06, TYPE-07; Standard and Design-system rule`
- The palette comes from a fixed OKLCH lightness ladder, one use per step. Neutrals carry little accent chroma. Dark mode mirrors the steps, then contrast gets a fresh check. P3 colours keep sRGB fallbacks. `W N B; look-type-colour.md COLOR-01, COLOR-02, COLOR-03, COLOR-06, COLOR-09; Design-system rule`
- No colour means two things. Status pairs colour with an icon or label. `W N B; look-type-colour.md COLOR-04, COLOR-05; Standard`
- A hue earns its place by distinctiveness, category convention, contrast, and colour-blind safety. `W N B; look-type-colour.md COLOR-07, COLOR-08; Research`
- A brochure homepage says what the business does, in plain words, above the fold. It has no autoplay without pause, no delayed hero, and no popup unless the law requires one. `B; standards-and-methods.md LOOK-10, LOOK-11; Research`

## Voice

- Each product records a position on four tone scales in `DESIGN.md` section 1. The scales are formal to casual, serious to funny, respectful to irreverent, and plain to enthusiastic. `W N B; standards-and-methods.md LOOK-09; Research`
- Tone follows the user's state. Errors sound serious and plain, and success can sound warmer. Copy mechanics stay with the writing system. `W N B; standards-and-methods.md LOOK-09; Research`

## Deviations

- A product records each deviation in its `DESIGN.md` with a one-line reason, as the design and theme standards require. Audits skip a recorded deviation. `W N B; psychology-trust.md PSY-06; Practitioner`
- No deviation waives a deceptive pattern or a native app standard failure class. `W N B; psychology-trust.md DECEPT-01 to DECEPT-11; Standard`
