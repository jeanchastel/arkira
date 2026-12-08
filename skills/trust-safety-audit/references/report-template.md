# Report template

Write the report to `docs/audits/YYYY-MM-DD-trust-safety-audit.md` in the product repo. Include every section, in this order. A section with nothing to report says so in one line. Mark screenshot references as `[cap: <screen>-<width>-<theme>.png]` so a reader can link or embed them.

```markdown
# Trust and safety audit: <product> (<date>), not legal advice

## 1. Scope and evidence
One paragraph: the product, the evidence used (code, schema, RLS policies, repo tests run on a local stack, screenshots), and what was not covered. Name any `security-audit`, `ux-audit`, or `production-audit` report it cites, or say none exists.

## 2. Context
The audience, the markets with user counts per market and the enterprise size, and the ages admitted, as confirmed in the Q&A and written to the `DESIGN.md` Safety section. Then each incident lead, with the finding ID that covers it or "checked, not confirmed" plus the evidence.

## 3. Surface inventory
| Surface | Tables | Read paths | Write paths | UI places (paths) |

## 4. Harms register
| Surface | Harm | Likelihood | Severity | Control | Check IDs |

## 5. Control evidence
One row per block, mute, and restriction on each inventoried path that exposes the data or action it withholds, under the evidence rule in references/method.md. A read path the control does not withhold, such as a restricted sender's own inbox, is not a row:
| Control | Surface | Path | UI | API (file:line) | RLS (file:line or test) | Result |
A row with no API or RLS evidence fails and cites its finding ID, for example under CTRL-06, CTRL-07, CTRL-12, ENF-06, or ENF-07.

## 6. Conformance
One line for every check in references/controls.md, enforcement.md, legal.md, account.md, and minors.md, grouped by file.
Each line says `pass`, `fail` plus the finding ID, or `not run` plus a reason, such as an unserved market or an adults-only product.
Each LAW line also says "confirm with counsel". No line says compliant or non-compliant.

## 7. Findings, ranked by harm
Summary table: | ID | Sev | Conf | Surfaces | Finding | Contract | Effort | Owner |
Contract names the check ID and the trust-safety-standard section.
Then one block per finding using the finding schema in SKILL.md.

## 8. Questions for counsel
One line per LAW finding, size-gated duty, and applicable PRO-40 (an EU-served product, even when its contact check passes): the check ID, the market, what the code and records show, and the question to ask. No deadline, threshold, or age values.

## 9. Shared with other audits
Problems another audit's report already holds: its finding ID and the check here that shares the root cause. Not filed again.

## 10. What works (keep)
2-5 controls to preserve, each naming its check ID.

## 11. Open questions
Product and policy decisions the audit cannot settle, and doubts that arose after the Q&A.

## 12. Fix plan
Group findings into fix candidates. Each candidate is one control across all its paths, one surface, or one check family, about one Executor dispatch. Order by severity times reach, Blockers first. The operator approves each candidate before it runs through `/goal`.
One block per candidate:
- Objective: one sentence.
- Finding IDs: the findings it closes.
- Counsel dependency: the section 8 question it waits on, or none.
- Likely files: paths from the inventory.
- Acceptance: observable criteria, such as a test proving a blocked session reads zero rows.
- Non-goals: what it leaves alone.
- Suggested tier: Quick, Normal, or Elevated.
- Suggested focused check: the command that proves it.
```
