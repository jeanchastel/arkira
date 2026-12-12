# Heuristics, named checks, severity

## Severity (Nielsen 0-4 scale, rated by user consequence × frequency)

| Rating | Label | Report as | Meaning |
|---|---|---|---|
| 4 | Blocker | `P0` | User cannot complete a core task, risks irreversible loss, or hits a keyboard trap or dead end |
| 3 | Major | `P1` | Significant friction or misunderstanding on a core path; many users hesitate or get it wrong |
| 2 | Minor | `P2` | Noticeable on secondary paths, or costs seconds on a core path; inconsistency users notice |
| 1 | Cosmetic | `P3` | Polish: alignment, an off-scale value, a slightly-off tone |

Reports write the P value alone, with level names from `governance/root-agents.md`. Ordering still follows consequence × frequency, not the P number.

Severity 3 and 4 (`P1` and `P0`) need a named contract and visible evidence (rendered or file:line).

## Nielsen's 10 usability heuristics (cite as "Nielsen #N")

1. **Visibility of system status.** Timely feedback; progress, confirmation, and current state are always visible.
2. **Match with the real world.** The user's words and concepts, in a logical order; no internal jargon.
3. **User control and freedom.** Undo, cancel, clear exits; no forced paths.
4. **Consistency and standards.** Same thing, same look, same behavior, same name; follow platform conventions.
5. **Error prevention.** Constraints, good defaults, confirmation for costly actions.
6. **Recognition over recall.** Options visible; nothing has to be remembered across screens.
7. **Flexibility and efficiency.** Shortcuts and accelerators for frequent users that don't get in novices' way.
8. **Aesthetic and minimalist design.** Nothing irrelevant competes with what matters.
9. **Help users recover from errors.** Plain language: what happened, why, how to fix.
10. **Help and documentation.** Contextual, task-focused, findable.

Behavioral findings worth citing by name: **Grouping and scanning** (users scan menus for a matching label; long menus need labelled groups and good order, not a count limit), **Fitts** (primary targets large and near; tiny targets at edges), **Jakob** (a departure from convention must earn its cost), **Working memory** (about four new items at most; anything held across steps stays visible), **Response limits** (0.1 s feels instant, past 1 s show a busy state, past 10 s show progress and cancel). Hick's law and Miller's 7±2 are not menu rules; see the "Do not use as a rule" list in `governance/ux-standard.md`, Scope and profiles.

## Named checks (stable IDs; the same issue always gets the same tag)

| ID | Check |
|---|---|
| PATTERN-DRIFT | Same component looks or behaves differently across screens |
| ACTION-DRIFT | Same action triggered, labeled, or confirmed differently across surfaces |
| CTA-AMBIGUITY | Primary action unclear, or several actions of equal weight |
| DEAD-END | Screen or state with no forward action or escape, including empty and error states |
| FAKE-AFFORDANCE | Looks interactive but isn't, or is interactive but doesn't look it |
| HOVER-ONLY | Affordance or information available only on hover; missing on touch |
| SILENT-ACTION | Action with no visible acknowledgement, or a save with no confirmation |
| STATE-GAP | Missing loading, empty, error, or success state |
| ERROR-VAGUE | Error without cause and remedy |
| DESTRUCT-UNGUARDED | Destructive action with no confirmation or undo, or a guard that names no object |
| HIERARCHY-FLAT | No clear visual priority; everything shouts, or nothing does |
| COLOR-OVERLOAD | One hue means two things, or meaning is carried by color alone |
| JARGON-LEAK | Internal or system language exposed to users |
| RECALL-TAX | User must remember something from another screen to proceed |
| KEYBOARD-GAP | Mouse-only interaction (drag, hover) with no keyboard or menu alternative |
| FOCUS-LOST | Focus not visible, or not restored after a dialog, drawer, or menu closes |
| TOUCH-TARGET | Target too small or too crowded for touch |
| PURPOSE-UNCLEAR | A first-time user cannot tell what the screen is for, its headline number misleads, or it sits under the wrong navigation section |
| COPY-MECHANISM | Copy says one thing, the mechanism does another |

When the same unnamed issue appears in two audits, propose a new check ID in the audit report. Do not edit this skill from a product repo.
