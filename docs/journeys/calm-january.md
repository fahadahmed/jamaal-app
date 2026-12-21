# A calm January (the Today card)

A small, temporary card on Today for **January 2027**, so the App Store in-app event A calm January (`docs/roadmap/in-app-event.md`) has something to point at (#453, #455). Shipped in 1.0.1. It adds no data and no model, and it is gone on 1 February.

## What it says

A card above Anchors on Today, in the companion's voice (calm, never urgent):

> **A calm January**
> One list, one Anchor, one habit. Start with whichever is next.
>
> ◯ **One list:** add a task
> ◯ **One Anchor:** add something your day moves around
> ◯ **One habit:** add one to build

- A step is **ticked** when it is true: at least one task exists, at least one Anchor rule exists, at least one habit exists. (Counted across all time, not just today.)
- An undone step is a button: *add a task* opens the Add sheet (and honours the read-only rule like the + button); *add an Anchor* and *add a habit* open the Anchors and Habits tabs.
- When **all three are done** the steps give way to one line: *"All three are in. At the end of the week, look at your grid of days."* with **Open Habits**.
- **Dismiss:** a small ✕ hides it for the rest of January, on this device. Nothing else changes.

## When it shows

- Only from **1 to 31 January 2027** (the event's window). The rule is a pure function in JamaalCore (`CalmJanuary`), tested with a fixed day, so the same state and day always give the same card.
- Not once it is dismissed. Not outside the window, whatever the data.
- It does not ask for anything, send a notification or count a streak. It is the one companion card that can be dismissed for good.

## What it is not

No new model or CloudKit field (the dismissal is a small flag in the app's defaults). No change to Today's order, the load, or Night Planning. No promise of anything: it is an invitation.

## Tests

JamaalCore: the window (31 Dec and 1 Feb give nothing; 1 and 31 January give the card), each step's tick, all-done, dismissed. App: a UI test per behaviour (the card on an empty store, the steps ticking on sample data, dismissal), run with `-JamaalCalmJanuary`, which makes the card show whatever the date.
