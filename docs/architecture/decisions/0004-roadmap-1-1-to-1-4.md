# ADR 0004: The roadmap from 1.1 to 1.4

**Status:** accepted by the owner, 30 December 2026. **Supersedes in part:** [ADR 0003](0003-widgets-in-v1-watch-in-v1-1) (point 2).

## Context

1.0 is live and 1.0.1 is in review. ADR 0003 (8 October) had put everything that did not make v1 into one "v1.1": the watch, Live Activity, interactive widgets, App Intents, Control Center controls, a share extension and quick capture, detected habits, and sharing. That was a list of wishes, not a release. The owner has now planned the releases that follow, with dates, in [Upcoming releases](../../roadmap/upcoming-releases).

## Decision

1. **1.1 (23 March 2027): Apple Watch, Live Activities and four languages** (Spanish, German, French, Arabic with right-to-left layouts, and the App Store pages for each).
2. **1.2 (15 June 2027): calendar, Siri and an interactive widget.** **This moves interactive widgets and App Intents (Siri) from 1.1 to 1.2**, which supersedes point 2 of ADR 0003. The watch and Live Activity stay as ADR 0003 decided, in 1.1.
3. **Calendar reading is decided for 1.2.** It was an open decision in [App flow](../../journeys/app-flow). It is read-only (Jamaal never changes a calendar), on the device, and nothing leaves it; the details are a separate decision (#488) before the build.
4. **1.3 (second half of 2027) and 1.4 (after 1.3) are concepts**, not yet decided. 1.3 would add notes beyond tasks, which **reverses** the earlier decision that there is no separate notes area (CLAUDE.md); that reversal is to be recorded as its own ADR before anything is built (#496). 1.4 starts only when people the owner does not know are paying and a test on real meetings shows the transcription is good enough.
5. **Later, with no date:** an MCP server on the Mac, and a native Android app.
6. **Not assigned to a release:** Control Center controls, the share extension and quick capture, detected habits, "What makes this score" (WB-04), and sharing and referral. They are in the backlog and are no longer called v1.1.
7. **Dropped:** publishing notes to the web, and a CarPlay app.
8. **A price rise for new subscribers in 1.2** (suggested US$4.99 a month or US$29.99 a year) is a decision still to be made (#492); the pricing in CLAUDE.md stands until it is.
9. **Releases are run by the [delivery framework](../../roadmap/delivery-framework):** stages with gates, a RAID log, estimates against capacity, change control and a weekly status.

## Why

- A release with a theme can be finished, tested and explained to a reader of the App Store page; "v1.1" as a pile could not.
- Siri and the interactive widget belong with the calendar: all three are about acting on what is next with less effort, and each is a small App Intents or EventKit surface on top of the same snapshot. Putting them in 1.1 would have added a third large area to a release that already holds the watch and four languages.
- The dates are targets. The rule is **move the date and keep the scope**, and the capacity check (hours drafted against hours available) exists so that a slip shows early.

## Consequences

- CLAUDE.md, [Phases](../../roadmap/phases) and the screens register say "1.2", not "1.1", for App Intents and interactive widgets.
- The open decisions about calendar events and localisation in App flow become issues (#488, #477).
- A model change in any release means the CloudKit schema is deployed first (the runbook's update checklist).
