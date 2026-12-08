# Build checklist

Use this when work adds or changes a social surface: profiles, posts, comments,
DMs, groups, media, or live audio or video. Paths are relative to the harness
root (see `../SKILL.md`). Each line names its rule source in
`governance/trust-safety-standard.md`; read the section for the values. Auth
mechanics stay with `security/auth-standard.md`, and safety copy with the Trust
section of `governance/ux-standard.md`.

- [ ] Record the surface, markets, and ages admitted in the product `DESIGN.md` Safety section before you design (Scope).
- [ ] Add a harms register row for the surface: harm, likelihood, severity, control (Risk assessment).
- [ ] Give every item and profile on the surface a report action, inside chat too (User controls).
- [ ] Enforce block, mute, and every restriction in the server route and in RLS on every read and write path, side channels included; a UI-only hide is not a control (User controls).
- [ ] Add a test that proves a blocked session reads zero rows, and a database test in which the restricted identity attempts each restricted write and the database refuses it (User controls).
- [ ] Route new DMs from non-connections to requests, and create chat channels only on the server after block and setting checks (User controls).
- [ ] Give authors reply, mention, and comment controls with the section's defaults (User controls).
- [ ] Capture each report with a server snapshot, join reports on one target into one case, and send a receipt and a decision (Reporting and enforcement).
- [ ] Send a statement of reasons with every restriction, and offer an appeal a human decides (Reporting and enforcement).
- [ ] Read the trust tier on the server for write limits, links, and DMs to non-connections; never let the client set it (Proactive safety).
- [ ] Hash-match uploads through a vetted vendor before other users see them, and test only with the vendor's test path (Proactive safety).
- [ ] Wire the CSAM, NCII, and law enforcement routes the section lists, with preservation holds that block deletion, and confirm each market's values with counsel (Illegal content duties).
- [ ] Gate moderator actions by a server-checked role and RLS, and write each action to the append-only audit log (Operations).
- [ ] Keep new profile fields private by default, enforce each privacy setting in RLS, and strip location metadata from uploads (User-facing security).
- [ ] Keep the product adults only with the section's age screen, unless a recorded decision admits minors; then apply the teen rules (Minors).
- [ ] Skip a rule only where `DESIGN.md` records the deviation with a reason and a review date; nothing waives a legal duty or an illegal content rule (Deviations).
