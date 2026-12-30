# Upcoming releases

Last updated: 30 December 2026

Dates are targets. If a release isn't ready, move the date and keep the scope. How a release is run (stages, gates, RAID, estimates against capacity, change control) is in the [Delivery framework](delivery-framework); the decision behind this plan is [ADR 0004](../architecture/decisions/0004-roadmap-1-1-to-1-4). Every item below is a GitHub issue in a milestone of the same name, and all of them are in the **Jamaal roadmap** Project.

| Release | Theme | Target | Status |
| --- | --- | --- | --- |
| **1.0.1** | Small fixes and A calm January | This week | In review, submitted 30 December 2026 |
| **1.1** | Apple Watch, Live Activities, four languages | 23 March 2027 | Planned: [release page](releases/1.1) |
| **1.2** | Calendar, Siri and an interactive widget | 15 June 2027 | Planned: [release page](releases/1.2) |
| **1.3** | Notes and spoken recap | Second half of 2027 | Concept, not yet decided |
| **1.4** | Meeting recording and transcription | After 1.3 | Concept, not yet decided |
| **Later** | MCP server on Mac, Android | No date | Ideas |

---

## 1.0.1: small fixes

- [x] Times open as an inline wheel on a solid card, which is easier to read in dark mode (#458)
- [x] "A calm January" card on Today, for January 2027 only (#456)
- [x] New App Store name: "Jamaal: Daily Planner" (#466)
- [x] New subtitle: "Calm to-do list and habits" (#466)
- [x] New keywords (#466)
- [x] Version bumped and submitted for review (#464)
- [ ] Approved by Apple
- [ ] Live on the App Store, with the date added to `CHANGELOG.md`

## 1.1: Apple Watch, Live Activities and languages

**Goal:** see and act on today without opening the iPhone, in more languages. About 177 hours drafted against 113 to 226 available (see the [release page](releases/1.1)).

### Apple Watch
- [ ] Today: the next task, with Done and Undo (#468)
- [ ] Anchors: the open window, time left and Attended (#468)
- [ ] Habits: counted, timed and avoid habits (#468)
- [ ] Focus timer: start, pause and finish (#469)
- [ ] Watch face complications for the next Anchor and Today (#470)
- [ ] Works when the iPhone is out of reach, then catches up (#471)

### Live Activities
- [ ] Focus timer on the Lock Screen (#472)
- [ ] Focus timer in the Dynamic Island (#472)

### Languages
- [ ] The foundation: String Catalog, formats, pseudo-languages (#473)
- [ ] Spanish, German and French (#474)
- [ ] Arabic, including right-to-left layouts (#475)
- [ ] App Store page translated for each language (#476)
- [ ] Decision: the localisation plan (#477)

**Not in 1.1:** Siri, interactive widgets and calendar. These are in 1.2.

## 1.2: calendar, Siri and an interactive widget

**Goal:** plan around the commitments you already have, and act on them faster. About 123 hours drafted against 120 to 240 available.

### Calendar
- [ ] Read events from the calendars you choose (Jamaal never changes them) (#483)
- [ ] Show events as fixed commitments, like one-off Anchors (#484)
- [ ] Take events off free time, using the existing Working day and Normal day settings (#484)
- [ ] Show them in Night Planning, in the Build and Load steps (#484)
- [ ] Offer to turn a repeating event into an Anchor; never do it silently (#485)
- [ ] Keep work titles private, showing "Busy" where needed (#486)
- [ ] Leave imported events out of Wellbeing, so an unmarked meeting never counts as missed (#486)
- [ ] Proposed: focus hours for each category, such as work from 9 to 5 (#487)
- [ ] Decision: reading calendars (#488)

### Siri and widgets
- [ ] Ask Siri "What's next?" (#489)
- [ ] Interactive Anchor widget, with confirm and defer (#490)

### Before release
- [ ] Redraw the 1.2 capacity screens to match the app's two existing settings (#491)
- [ ] Decide on a price rise for new subscribers (suggested: US$4.99 a month or US$29.99 a year) (#492)

## 1.3: notes and spoken recap (concept)

**Goal:** record something, decide on it and get it done in one place.

- [ ] Notes on Anchors and days, as well as tasks (#497)
- [ ] Rich text: headings and formatting shown as you write (#497)
- [ ] Mermaid diagrams (#497)
- [ ] A 30-second spoken recap after a meeting, turned into text on the device (#498)
- [ ] Follow-ups offered as tasks at Night Planning (#498)

**Decide first:** the project currently rules out a separate notes area. Record the change as a new decision before building (#496).

## 1.4: meeting recording and transcription (concept)

**Goal:** leave a meeting with the notes and follow-ups already sorted. All in #499.

- [ ] Record in-person meetings on iPhone and iPad
- [ ] Record video calls on Mac
- [ ] Transcribe and summarise on the device only
- [ ] Label different speakers
- [ ] Delete the audio once the notes are ready

**Start when:** people you don't know are paying for Jamaal, and a test on real meetings shows the transcription is good enough.

## Later

- **MCP server, Mac only:** lets AI apps such as Claude and ChatGPT work with your Jamaal data, with your permission (#500)
- **Android:** a native app, once the Apple version is growing (#501)

## Not assigned to a release

These were listed under 1.1 in earlier docs, but they aren't part of the scope above. They are in the backlog:

- Control Center controls (#502)
- Share extension and quick capture (#503)
- Detected habits (offering to turn a repeating task into a habit) (#504)
- "What makes this score" in Wellbeing (#505)
- Sharing and referral (#506)

## Dropped

- Publishing notes to the web
- CarPlay app
