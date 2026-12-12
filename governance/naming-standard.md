# Naming Standard

Status: canonical. Design record: `docs/specs/2026-12-11-naming-standard-design.md`
in the standards repository.

This standard sets one way to name and rank work in every repo. It covers
the priority scale, ticket titles, branches, files, code identifiers, and
Supabase and Vercel names. It follows common industry practice. A developer
can open any repo and read its names without a guide.

## The check

`ai-engineering/scripts/naming-checks.sh` runs in product CI as the Naming
check step, and in this repository's CI. It reads only what a pull request
adds against its base, and it never fails the pull request. It checks four
rules.

- `severity-number`: a new line in an audit or backlog doc gives a bare
  number as severity.
- `title-bracket`: the pull request title starts with `[`.
- `file-name`: a new path breaks the file and folder rule below. Renames do
  not count.
- `migration-name`: a new migration breaks the Supabase migration rule.

Findings print as `NAMING <rule>: <path> <detail>` lines and go to the job
summary.

## Old names stay

Existing files, applied migrations, and past reports keep their names and
values. New work follows this standard. Do not rename a file or rewrite an
old doc only to match it. Renaming an applied migration breaks migration
history.

## The standard

| Item | Rule | Example |
|---|---|---|
| Severity and priority | `P0` to `P3` only, one scale for both. Definitions come from `governance/root-agents.md`. Words like `high` and numbers like `2` never stand alone. | `P1` |
| Audit severity | Reports write the `P` value alone. The `ui-audit` 1 to 4 scale keeps its own ordering rules (impact times frequency) and maps Blocker to `P0`, Major to `P1`, Minor to `P2`, Cosmetic to `P3`. Level names come from `governance/root-agents.md` (`P2 Medium`), not from the audit scale. | `P2` |
| Ticket title | Imperative verb phrase, sentence case, no trailing period, no `[TAG]` prefix. It must complete "If applied, this ticket will ___". | `Report write errors instead of swallowing them` |
| Type | The GitHub issue type (`task`, `bug`, `feature` are the GitHub defaults), not title text. | type `bug` |
| Area | A namespaced label, as Kubernetes does. Each repo defines its areas. | label `area/auth` |
| Commit and PR title | Conventional Commits, `type(scope): description`, with the issue or PR number last. | `fix(auth): reject expired tokens (#725)` |
| Branch | `arkira/<slug>`. Keep slugs short: Vercel truncates preview URLs at 63 characters. | `arkira/device-list-retry` |
| File and folder | Lowercase kebab-case, ASCII, no spaces. Where a directory already uses one style consistently, new files match it. | `local-db-guard.sh` |
| Dated doc | `YYYY-MM-DD-topic.md` for specs, plans, and audits, as in `docs/document-contract.md`. | `2026-12-11-naming-standard-design.md` |
| ADR | `NNNN-title.md`, four digits (MADR). | `0005-ci-runner-and-cost.md` |
| Uppercase convention files | Any file whose whole name is uppercase letters, digits, and underscores, with an optional `.md`, at any depth, plus `Dockerfile` and `Makefile`. Underscore-led partials such as `_template.md` pass too. | `SECURITY.md`, `docs/BACKLOG.md`, `LICENSE` |
| Framework file exceptions | React component files are PascalCase. Next.js reserved names stay as defined (`page.tsx`, `[slug]`, `(group)`, `_private`). Expo Router reserved names stay as defined (`_layout.tsx`, `index.tsx`, `[id].tsx`, `(tabs)`, `+not-found.tsx`). Expo recommends kebab-case for other route files. | `Button.tsx` |
| Static site assets | Lowercase kebab-case that describes the content, never camera or export names. The file path is the URL, so it follows the kebab-case URL rule in `static-web/static-web-standard.md`. | `rack-diagram-front.webp` |
| Generated and fixture files | Generated output keeps its tool's names and the check skips it. Fixtures use kebab-case and name the case they cover. | `viation-crm-config.toml` |
| Code identifiers | TypeScript: `lowerCamelCase` variables, functions, and properties; `UpperCamelCase` types, interfaces, enums, and components; `UPPER_SNAKE_CASE` constants. | `getAppUser`, `AppUser` |
| Environment variables | `UPPER_SNAKE_CASE`. Browser-visible ones carry the framework prefix (`NEXT_PUBLIC_` in Next.js). | `NEXT_PUBLIC_SUPABASE_URL` |
| Test files | Unit and integration tests end `.test.ts` or `.test.tsx` and sit beside the code or in `tests/`. End-to-end tests end `.spec.ts`. | `profile-card.test.tsx` |
| Version tags | `vMAJOR.MINOR.PATCH`, SemVer with a `v` prefix. Product repos tag only if they release. | `v0.136.172` |
| Supabase migration | `<timestamp>_snake_case_name.sql`, the CLI's own form with a 14-digit UTC timestamp. | `20261212100000_member_profiles.sql` |
| Supabase objects | snake_case for tables, columns, functions, and indexes, no uppercase. Plural table names, singular column names, foreign keys as `<singular>_id`. Policy names read `<table>_<action>_<scope>`. Edge function directories use lowercase hyphens. | `member_profiles`, `profile_id` |
| Storage bucket | Lowercase letters, numbers, dots, and hyphens only, the Studio rule. | `catalog-assets` |
| Vercel project | Lowercase, up to 100 characters, letters, digits, `.`, `_`, `-`, no `---`, no spaces. Prefer the repo name. | `rackvision` |

The check covers four of these rows. The rest are for authors and reviewers.

## Evidence behind the rules

Each source names its strength.

- Google developer documentation style guide (official): lowercase, hyphens,
  ASCII file names; match the directory's existing style.
- Supabase docs (official): `<timestamp>_name.sql` migrations. The tables
  guide says lowercase with underscores. The troubleshooting guide advises
  against uppercase identifiers. The development tips recommend hyphenated
  edge function names. The SQL style guide page is an AI prompt page on the
  docs site. It asks for plural tables, singular columns, and `<singular>_id`
  foreign keys.
- Supabase Storage (mixed): the quickstart points to AWS object key rules.
  Studio accepts lowercase letters, numbers, dots, and hyphens. The API also
  accepts underscores and uppercase, so the rule is ours to enforce.
- Vercel docs (official): project names are lowercase, up to 100 characters,
  and may use letters, digits, `.`, `_`, and `-`, but not `---`. Vercel
  documents the 63 character limit on generated preview URL labels.
- GitHub docs (official): default issue types `task`, `bug`, `feature`, and
  nested sub-issues. GitHub sets no branch naming rule.
- Next.js docs (official): reserved file names and folder syntax. Neither
  Next.js nor Vercel sets a general casing rule.
- Expo docs (official): `_layout`, `index`, `[param]`, `(group)` and
  `+not-found` notation, and kebab-case route files as best practice.
- TypeScript casing (common practice): found in secondary summaries of the
  Google TypeScript guide, not on its official page. Fleet repos already
  follow it.
- SemVer (official) does not require a `v` prefix. Go and the harness use
  `v`, and `vX.Y.Z` is the most common form.
- Fleet repos (observed): `.test.ts` and `.test.tsx` dominate, and `.spec.ts`
  appears mostly for end-to-end tests.
- MADR (project convention): `NNNN-title-with-dashes.md` for decision records.
- Kubernetes (project convention): namespaced `kind/`, `area/`, `priority/`
  labels. The fleet uses issue types for kind.
- Conventional Commits, and Atlassian and Linear title guidance (community
  and vendor advice, not a formal standard).
- Many teams use the `P0` to `P3` scale, but no standards body defines it. The
  fleet already uses it, which is why it wins.

Not yet verified: the official Google TypeScript naming page and a Supabase
bucket name length limit. One Vercel page says a project name starts with a
letter or digit.
