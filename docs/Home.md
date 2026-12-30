# Jamaal

**One list. Just today. Beautifully ordered.**

Jamaal is a calm-focus app for iPhone, iPad and Mac (with first-class iPhone Duo support). It replaces bouncing between reminder, task and calendar apps with a single "Today" list spanning personal, family and work — and a short guided **Night Planning** each evening that decides what belongs on tomorrow's list.

Jamaal is also the name of the companion voice: calm, supportive and non-judgmental. It nudges gently, notices patterns, and stays out of the way otherwise.

## Three primitives

| Primitive | Created by | Tracked via | Nature |
| --------- | ---------- | ----------- | ------ |
| **Task** | You | Completion | Something you *do* |
| **Habit** | You | Density — a grid of days, never streaks | Something you *cultivate* |
| **Anchor** | You, as a recurring rule or a one-off | Attendance | Something your life *moves around* — prayer times, the school run, bin night |

A deterministic **rules engine** (no machine learning) orders the day, checks the load against your energy and your free time, and drives Night Planning. There is no chat interface and no projects, boards or tags — categories are just labels.

## Where to start reading

- **See it:** the [Screen gallery](journeys/screen-gallery) shows the design beside the built app, and [Diagrams](architecture/diagrams) draws how the pieces fit (components, data, sync, widgets and the state machines).
- **Every screen and flow:** the [Screens and flows register](journeys/screens).
- **How a day works, end to end:** [App flow](journeys/app-flow), then [Today](journeys/today-list), [Night Planning](journeys/night-planning) and [Onboarding](journeys/onboarding).
- **What is stored:** [Schema overview](schema/overview), then [Task](schema/task), [Habit](schema/habit) and [Anchor](schema/anchor).
- **How it decides things:** [Architecture overview](architecture/overview) and the [Rules engine](architecture/rules-engine).
- **Why things are the way they are:** [ADR 0001: Anchor object type](architecture/decisions/0001-anchor-object-type), [ADR 0002: Reconciling the earlier planning](architecture/decisions/0002-reconcile-master-summary-v2) and [ADR 0003: Widgets in v1, a watch companion in v1.1](architecture/decisions/0003-widgets-in-v1-watch-in-v1-1) (spec: [Widgets and the watch](architecture/widgets-and-watch)).
- **How it looks:** [ThreadsKit usage](design/threadskit-usage).
- **What happens when:** [Roadmap](roadmap/phases) and the [upcoming releases](roadmap/upcoming-releases), run by the [delivery framework](roadmap/delivery-framework); **how a change reaches testers and the App Store:** [Release process](roadmap/release-process).

## Status

**Jamaal 1.0 is live on the App Store** (December 2026) for iPhone, iPad and Mac, with widgets. The pages here were written first and kept in step with the build: the [Schema overview](schema/overview) matches the 14 models, and the [Rules engine](architecture/rules-engine) ends with a map of every file. See the [Roadmap](roadmap/phases) for where things stand, and the [Launch plan](roadmap/launch-plan) for what comes next. The decisions still open are at the bottom of [App flow](journeys/app-flow).
