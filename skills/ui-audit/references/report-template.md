# Report template

Include every section, in this order. A section with nothing to report says so in one line.

```markdown
# UI audit: <product> (<date>)

## 1. Scope and evidence
One paragraph: what was audited, which exemplar screens set the target, the design system and its owner, and what evidence was used (rendered at which widths and themes, or code only). Name what was not covered.

## 2. Screen inventory
| Screen | Route or trigger | Components (paths) | Captures |

## 3. Pattern matrix
Rows = pattern categories (references/patterns.md), plus a Standards row for the standards sweep. Columns = screens.
Cells: `=` matches, `~` minor drift, `✗` departs, `n/a`. Every `~` and `✗` cell cites a finding ID.

## 4. Standards conformance
One line for every applicable item of the SKILL.md step 7 checklist, grouped under its source section.
Each line says `pass`, `fail` plus the finding ID, or `not run` plus a reason. "No browser" is not a valid reason for the contrast item.

## 5. State grid
Rows = views. Columns = loading, empty (day one), empty (result), error, overflow, permission.
Cells: present, missing, or inconsistent, with finding IDs.

## 6. Findings, ranked by user impact
Summary table: | ID | Sev | Conf | Screens | Finding | Contract | Effort | Owner |
Conf keeps the full label (`rendered`, `code`, `code; rendering inferred`); never shorten a compound label to `code`.
Then one block per finding using the finding schema in SKILL.md.

## 7. Proposed unified patterns
One subsection per category with departures: anatomy, tokens and primitives, states, keyboard, and the exemplar it comes from.

## 8. Push upstream
Findings whose fix belongs in the upstream design system (tokens, fonts, button recipe, primitives). Include items the user already listed.

## 9. Behavior bugs seen
Functional defects noticed along the way. These are not UX findings; each gets file:line and one line.

## 10. What works (keep)
2-5 things to preserve, each naming the heuristic it satisfies.

## 11. Open questions
Deliberate-looking differences and product decisions the audit cannot settle.

## 12. Fix plan
Group findings into fix candidates. Each candidate is one pattern or one screen family, about one Executor dispatch (for example "row anatomy everywhere", then "empty states everywhere"). Order by severity times reach. The operator approves each candidate before it runs through `/goal`.
One block per candidate:
- Objective: one sentence.
- Finding IDs: the findings it closes.
- Likely files: paths from the screen inventory.
- Acceptance: observable criteria.
- Non-goals: what it leaves alone.
- Suggested tier: Quick, Normal, or Elevated.
- Suggested focused check: the command that proves it.
```

Mark screenshot references as `[cap: <screen>-<width>-<theme>.png]` so a reader can link or embed them.
