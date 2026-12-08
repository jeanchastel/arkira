# Per-surface method

Run in steps 2 and 3, before scoring the check files. Paths are relative to the harness root (see `../SKILL.md`). Inputs: the confirmed context from step 1, the schema and migrations, the RLS policies, the routes, server actions, edge functions, and webhooks, the UI code, and screenshots when available. In every check file, a check whose standard rule names only markets the product does not serve is `not run: market not served`.

## 1. Inventory the surfaces

List every surface where one user's content or actions reach another: profiles,
posts, comments, DMs, groups, media, live audio or video, and reports. Find them
three ways and reconcile the lists:

- **Schema:** tables that hold user content, relationships (follows, members,
  blocks, mutes), and moderation state (reports, cases, strikes, limits).
- **Routes:** every API route, server action, edge function, `security
  definer` function, and service-role query that reads or writes those tables.
- **UI:** every screen, dialog, and sheet that shows or creates that content.

One row per surface: tables, read paths, write paths, UI places, each with a
file path. Read paths include the side channels: notifications, search,
mention autocomplete, suggestions, email digests, exports, and chat vendor
channels. A surface found in one list and not the others is a lead.

## 2. Draft the harms register

Per surface: harm, likelihood, severity, and the control that answers it,
following the Risk assessment section. Seed the harms from spam, scams, fake
accounts, harassment, doxxing, impersonation, NCII, sextortion, grooming, and
CSAM. A harm with no control is a lead for the check files.

## 3. Attacker walk

Per surface, act in the code as each abusive account: a new-tier account, a
blocked account, a muted account, a feature-limited account, a suspended or
banned account, and a logged-out viewer. For every read and write path in the
inventory, ask: can this account reach the target's content, profile, or
inbox, or act on them? Trace the answer to file:line.

## 4. Target walk

Per surface, act as the person harmed. Can they report the item from where they
see it, block, mute, limit interactions, filter, and hide replies? Do they get
a receipt and a decision? Can the reported user appeal? Note each missing step.

## 5. The evidence rule: UI, API, and RLS

Every block, mute, and restriction (feature limit, suspension, ban, trust-tier
limit) needs three pieces of evidence on every inventoried path that exposes
the data or action the control withholds. A path it does not withhold, such as
a restricted sender reading their own inbox, is not a row and not a failure:

- **UI:** where the control is offered and what changes on screen.
- **API:** the server route, action, function, or webhook that refuses the
  write or filters the read, at file:line.
- **RLS:** the policy for the affected operation, at file:line, or a direct
  database test under the restricted identity that attempts that operation. A
  zero-row read is evidence for a read filter only, never a write restriction.

A path missing API or RLS evidence fails, even when the UI hides the content.
Missing code is a fail, not "unverified". Record each path in the report's
control evidence table: control, surface, path, UI, API, RLS, result.
