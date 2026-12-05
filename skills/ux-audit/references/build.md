# Build checklist

Use this when work changes flows or navigation. Paths are relative to the
harness root (see `../SKILL.md`). Each line names its rule source in
`governance/ux-standard.md`; read the section for the values. UI mechanics
(tokens, states, contrast) stay with `skills/ui-audit/references/build.md`.

- [ ] Name the users, the top tasks, and the context of use from the product `DESIGN.md` section 1 before you design (Context first).
- [ ] Place a new area under the domain object or top task it serves, with a noun label in the users' words (Information architecture).
- [ ] Order a menu by workflow sequence, then frequency, never A to Z by default (Information architecture).
- [ ] Keep sidebar depth and group size within the section's limits; deeper content uses tabs or list-detail views (Information architecture).
- [ ] Web apps and brochure sites: give every destination its own URL; a tab set either changes the URL or only switches panels, never both (Information architecture).
- [ ] Cut fields before steps, and record a reason for each field (Workflow).
- [ ] Pick wizard or single page by user and frequency (Workflow).
- [ ] Offer undo for destructive and bulk actions; confirm only when undo cannot work (Workflow).
- [ ] Lose no work on navigation, refresh, or backgrounding, and let interrupted work resume (Workflow).
- [ ] Give every end state a next action and a way back (Workflow).
- [ ] Put frequent actions first and secondary ones behind one labelled trigger; let defaults carry the complexity (Complexity).
- [ ] Explain each empty area and link to its first action; add no up-front tour (Complexity).
- [ ] Show price and terms before payment, and ask for permissions in context (Trust).
- [ ] Ship none of the deceptive patterns, and make cancelling no harder than signing up (Deceptive patterns).
- [ ] Keep layout conventional for the category and brand levers pointing at one personality (Look and feel).
- [ ] Skip a rule only where the product `DESIGN.md` records the deviation with a reason; nothing waives a deceptive pattern (Deviations).
