# Report template

Write the report to `docs/audits/YYYY-MM-DD-privacy-audit.md` in the product repo. Include every section, in this order. A section with nothing to report says so in one line. Never put personal data in the report; cite the file, column, or setting.

```markdown
# Privacy audit: <product> (<date>), not legal advice

## 1. Scope and evidence
One paragraph: the product, the evidence used (code, migrations, config, repo tests, the `DESIGN.md` Personal data section), and what was not covered. Name any `security-audit`, `trust-safety-audit`, or `production-audit` report it cites, or say none exists.

## 2. Context
The markets, whether the product verifies identity, and the laws counsel confirmed, as confirmed in the Q&A and written to the `DESIGN.md` Personal data section. Then each incident or request lead, with the finding ID that covers it or "checked, not confirmed" plus the evidence.

## 3. Data inventory
| Data item | Fields | Purpose | Retention | Vendors | File | In DESIGN.md |

## 4. Export and deletion reach
| Data item | Export reaches it | Deletion reaches it | Evidence (file:line) |
A row that deletion or export does not reach fails and cites its finding ID.

## 5. Conformance
One line for every check in references/data.md and identity.md, grouped by file.
Each line says `pass`, `fail` plus the finding ID, or `not run` plus a reason, such as no identity verification or a dashboard setting not confirmed.
Each legal line also says "confirm with counsel". No line says compliant or non-compliant.

## 6. Findings, ranked by harm
Summary table: | ID | Sev | Conf | Data items | Finding | Contract | Effort | Owner |
Contract names the check ID and the security-baseline section.
Then one block per finding using the finding schema in SKILL.md.

## 7. Questions for counsel
One line per legal check: the check ID, the market, what the code and records show, and the question to ask. No legal values.

## 8. Shared with other audits
Problems another audit's report already holds: its finding ID and the check here that shares the root cause. Not filed again.

## 9. What works (keep)
2-5 practices to preserve, each naming its check ID.

## 10. Open questions
Product and policy decisions the audit cannot settle, and doubts that arose after the Q&A.

## 11. Fix plan
Group findings into fix candidates. Each candidate is one data item across all its paths, or one check family, about one Executor dispatch. Order by severity times reach, Blockers first. The operator approves each candidate before it runs through `/goal`.
One block per candidate:
- Objective: one sentence.
- Finding IDs: the findings it closes.
- Counsel dependency: the section 7 question it waits on, or none.
- Likely files: paths from the inventory.
- Acceptance: observable criteria, such as a test proving deletion removes the user's Storage objects.
- Non-goals: what it leaves alone.
- Suggested tier: Quick, Normal, or Elevated.
- Suggested focused check: the command that proves it.
```
