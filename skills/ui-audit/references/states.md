# States, feedback, and error recovery

## State inventory (per significant view)

Record which states exist. The report includes this as a views × states grid.

| State | Question |
|---|---|
| Loading | First load, and reload of content already on screen |
| Empty (day one) | Never had data |
| Empty (result) | Had data, but the filter or search returns none |
| Sparse | One item where the layout assumed many |
| Error | Failed to load, failed to save, partial failure |
| Offline or degraded | No connection, or a dependency is down |
| Overflow | Very long strings, very many rows, very large numbers |
| Permission | Read-only or not allowed |

From code, a missing branch is `Observed (code)`. From a design file, a missing frame is not evidence; ask.

## Loading: match the indicator to the wait

| Wait | Indicator |
|---|---|
| < ~300ms | Nothing; a flashing spinner is worse than none |
| ~0.3-1s, in place | Inline spinner on the control, label kept |
| ~1s+, content region | Skeleton shaped like the real content, swapped in without layout shift |
| Several seconds, known steps | Progress with a step label |
| Long, unknown | Progress, an honest message, and a way to leave |

A skeleton is never the empty state. An infinite skeleton usually means the empty case is unhandled.

## Empty states

Each empty state has three parts: what goes here, why it is useful, and the one action that fills it. A result-empty state offers to clear the filter. An error state offers retry. Empty and error look different from each other. One item in a three-column grid should look deliberate, not broken.

## Feedback

- Every press is acknowledged within ~100ms: a pressed state, an inline spinner, or a value change.
- Distinguish "received" from "done".
- An optimistic update that fails rolls back visibly, names what failed, and offers retry.
- Use the quietest channel that works: inline > toast > dialog. Toasts that carry an action (undo) stay long enough to use.

## Destructive actions and undo

- Name the object and the consequence: "Delete *Q3 forecast*? This can't be undone." Never a bare "Are you sure?".
- The destructive action gets danger styling. Focus starts on the safe option.
- Friction is proportional. Recoverable actions get **undo instead of a dialog**. Irreversible ones get a confirm. Catastrophic ones get type-to-confirm.
- Bulk actions state the count.
- Confirm and Cancel sit in the same order everywhere.

## Overlays

Modal dialogs and drawers move focus in on open, trap it while open, and restore it on close. Menus and non-modal popovers move focus in on open. Escape closes them and restores focus to the trigger. Tab and Shift+Tab close them and let focus continue in that direction. Escape closes every overlay. Clicking outside behaves the same way for every overlay of the same kind. On phone, a drawer or sheet replaces a small floating popover.
