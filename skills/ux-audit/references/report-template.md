# Report template

Include every section, in this order. A section with nothing to report says so in one line.

```markdown
# UX audit: <product> (<date>), estimated, no users

## 1. Scope and evidence
One paragraph: the product, its profile (workflow app, native app, brochure site), the evidence used (rendered walk-throughs, screenshots, or code only), and what was not covered. Name the `ui-audit` report it cites, or say none exists.

## 2. Context
The users, the top tasks in frequency order, and the context of use, as confirmed in the Q&A and written to `DESIGN.md` section 1. Then each "feels wrong" lead, with the finding ID that covers it or "checked, not confirmed" plus the evidence.

## 3. Object and task inventory
Domain objects and their relationships. | Place | Route or trigger | Components (paths) |

## 4. Navigation review
The expert tree walk: | Top task | First click | Direct | Success | Finding |

## 5. Per-task results
One table per top task from references/method.md: counts, KLM seconds, walkthrough failures by step, and each FLOW check as pass, fail plus finding ID, or n/a with a reason.

## 6. Conformance
One line for every check in references/navigation.md, flow.md (CPLX), trust.md, and look.md, grouped by file.
Each line says `pass`, `fail` plus the finding ID, or `not run` plus a reason, such as a profile the rule does not name.

## 7. Findings, ranked by user impact
Summary table: | ID | Sev | Conf | Top tasks | Finding | Contract | Effort | Owner |
Conf keeps the full label plus "estimated, no users". Contract names the check ID and the ux-standard section.
Then one block per finding using the finding schema in SKILL.md.

## 8. Shared with ui-audit
Problems the `ui-audit` report already holds: its finding ID and the check here that shares the root cause. Not filed again.

## 9. What works (keep)
2-5 things to preserve, each naming the ux-standard Principles line it satisfies.

## 10. Open questions
Product decisions the audit cannot settle, and doubts that arose after the Q&A.

## 11. Fix plan
Group findings into fix candidates. Each candidate is one task flow, one navigation area, or one check family across the product, about one Executor dispatch. Order by severity times reach, DECEPT Blockers first. The operator approves each candidate before it runs through `/goal`.
One block per candidate:
- Objective: one sentence.
- Finding IDs: the findings it closes.
- Likely files: paths from the inventory.
- Acceptance: observable criteria, such as a passing walkthrough step or a lower KLM estimate.
- Non-goals: what it leaves alone.
- Suggested tier: Quick, Normal, or Elevated.
- Suggested focused check: the command that proves it.
```

Mark screenshot references as `[cap: <screen>-<width>-<theme>.png]` so a reader can link or embed them.
