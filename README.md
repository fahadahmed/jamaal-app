# Jamaal

**One list. Just today. Beautifully ordered.**

Jamaal is a calm daily planner for iPhone, iPad and Mac. One "Today" list holds your tasks, your habits and the fixed points your day moves around (prayer times, the school run, bin night), in a sensible order; a short Night Planning each evening sets up tomorrow. It is **live on the App Store** (December 2026): [jamaal.app](https://jamaal.app).

It is built by one independent developer, for their own use first. It is deliberately general: Islamic practice and exercise are just presets of the same habit engine.

## Three things it tracks

- **Tasks:** something you *do*. One flat list: no projects, no tags; categories are only labels.
- **Habits:** something you *cultivate*, shown as a grid of days, never a streak.
- **Anchors:** something your day *moves around*. Fixed windows, from prayer times to the school run.

A deterministic rules engine (no machine learning) orders the day, checks the load against your energy and free time, and drives Night Planning. There is no chat interface. The companion voice, "Jamaal", is calm and never urgent.

## The repository

| Folder | What is in it |
|---|---|
| `Jamaal/` | The Xcode project: the app (SwiftUI, one multiplatform target for iOS, iPadOS and macOS), the widget extension, the tests and the Xcode Cloud script |
| `JamaalCore/` | A local Swift package: the SwiftData models and the rules engine. No UI imports |
| `docs/` | The specs, journeys, architecture, release and launch docs; published to the wiki |
| `mockups/` | The design frames (the source of truth for the screens) |
| `assets/` | The App Store pictures and the social media tooling |

The design system (colours, type, spacing) is [ThreadsKit](https://github.com/fahadahmed/threads-kit), a separate package.

## Build and test

You need Xcode 27 (Swift 6.4) and an iOS or macOS 26 SDK; the minimum OS is **iOS 26 and macOS 26**.

```sh
# The models and the rules engine (Swift Testing)
cd JamaalCore && swift test

# The app's unit tests (Swift Testing) and UI tests (XCUITest), on a simulator
xcodebuild test -project Jamaal/Jamaal.xcodeproj -scheme Jamaal -destination 'platform=iOS Simulator,name=<a simulator>'
```

The Mac UI tests drive the real desktop and are run by hand; `CLAUDE.md` says how. UI tests pass debug launch arguments (for example `-JamaalInMemory`) that exist only in debug builds.

## Where to read next

Start at [`docs/Home.md`](docs/Home.md) (it is also the wiki's home page): the screens and flows, the schema, the rules engine, and how a change reaches the App Store. `CLAUDE.md` holds the working rules for this repo (an issue, a branch and a pull request for every change; docs first).
