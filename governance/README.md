# Governance

Canonical AI-agent operating instructions and governance standards. Product
repositories receive these under lowercase `governance/`; the root context file
remains the conventional `AGENTS.md`.

- [candidate-gate-standard.md](./candidate-gate-standard.md): certification tiers, publication, and the Verifier review contract
- [role-contracts.md](./role-contracts.md): Planner, Executor, and Verifier contracts and the Git boundary
- [operating-directive.md](./operating-directive.md): prime directive, stop rule, and verification budget
- [root-agents.md](./root-agents.md)
- [agent-swarm-standard.md](./agent-swarm-standard.md): `prefer_agent_swarms` policy
- [harness-review-standard.md](./harness-review-standard.md): harness review cadence
- [next-steps-standard.md](./next-steps-standard.md): `verbose_next_steps` policy
- [checkpoint-standard.md](./checkpoint-standard.md): `time_checkpoint` policy
- [session-segmentation-standard.md](./session-segmentation-standard.md): semantic conversation boundaries and provider-neutral handoffs
- [sync-standard.md](./sync-standard.md): `/arkira-sync` two-tier merge policy
- [model-selection-standard.md](./model-selection-standard.md): `model_selection_policy` (whole-task quality, time, and tokens)
- [naming-standard.md](./naming-standard.md): one priority scale and naming rules for tickets, files, and Supabase objects; product CI reports drift
- [engineering-vocabulary-standard.md](./engineering-vocabulary-standard.md): everyday phrases mapped to precise operations with a risk tag, and the five required spec slots
- [code-quality-standard.md](./code-quality-standard.md): code quality rules the Executor follows and the Verifier checks (error handling, shape, structure, page load, comments, tests, security); product CI reports drift on changed lines
- [mode-routing-standard.md](./mode-routing-standard.md): execution-mode policy
- [eval-standard.md](./eval-standard.md): eval discipline for non-deterministic agent output
- [self-improving-standard.md](./self-improving-standard.md): `self_improving_claude_md` propose-only reflection policy
- [intent-layer-standard.md](./intent-layer-standard.md): hierarchical `AGENTS.md` context standard
- [design-standard.md](./design-standard.md): advisory UI baseline (WCAG 2.2, platform guidelines, web craft)
- [ux-standard.md](./ux-standard.md): advisory UX standard (navigation, workflow, trust, look and feel); evidence in `ux-research/`
- [trust-safety-standard.md](./trust-safety-standard.md): advisory trust and safety standard for social products (user controls, reporting, legal duties, minors); evidence in `trust-safety-research/`
- [file-management-standard.md](./file-management-standard.md): contained, atomic, recoverable scaffold and file operations
- [version-alignment-standard.md](./version-alignment-standard.md): current stable everywhere; Renovate for repository pins, a 7-day wait, and dated holds
- [rtk-token-killer-standard.md](./rtk-token-killer-standard.md): `rtk` token-optimizing CLI proxy (reference, not synced)
