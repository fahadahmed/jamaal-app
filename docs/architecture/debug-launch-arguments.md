# Debug launch arguments

Launch arguments the app understands **in debug builds only** (`Jamaal/Jamaal/App/DebugLaunch.swift`, behind `#if DEBUG`: a release build ignores every one of them). They are how a UI test or a store picture gets the same app every time: a fixed store, fixed data, a fixed clock and a chosen screen. A test passes them in `app.launchArguments`; a person can pass them in a scheme or with `xcrun simctl launch`. A check in the docs tests fails if a flag in `DebugLaunch.swift` is missing from this page (#460).

Flags with a value take the next argument: `-JamaalTab habits`.

## The store and the data

| Flag | What it does |
|---|---|
| `-JamaalInMemory` | Keeps the store out of the real data (and onboarding skipped, the clock-dependent cards off, so tests do not change with the time of day). **Every UI test passes it.** |
| `-JamaalSampleData` | Adds a few tasks, Anchors and habits for today. |
| `-JamaalStoreShots` | The sample data made presentable for the App Store pictures and the social clips: a month of habit history with a few honest misses, Anchor rules without the "needs attention" and archived rows. Implies `-JamaalSampleData`. |
| `-JamaalNoPrayer` | Leaves the Salah rule out of the sample data, for a picture or clip for a general audience. |
| `-JamaalAnchorRules` | Adds real rules for the Anchors tab: a school run, bin night, plants (due now), a rule on a holiday break, one that needs attention. |
| `-JamaalComingUp` | Adds tasks dated later, for *Coming up*. |
| `-JamaalPastDays` | Adds a few past days (done, deferred and carried tasks, a day record), for *Day review*. |
| `-JamaalRepeating` | Adds a weekly repeating task for today, for the repeat-scope question. |
| `-JamaalScheduled` | Adds tasks scheduled for today ahead of time, for the morning card to name. |
| `-JamaalNormalDayHistory` | Gives the last 14 days 2h 45m of work each and a 4h normal day, so Settings offers its quiet suggestion. |
| `-JamaalPickUp` | Adds a session the rollover closed this morning (42 minutes), for the carried-over row. |
| `-JamaalFailOpen` | The store will not open until it is reset (the recovery screen). |
| `-JamaalNoCloudKit` | Keeps the store local even when the app is signed with iCloud (to rule sync out). |

## The clock and the state of the day

| Flag | What it does |
|---|---|
| `-JamaalDayStartMinute N` | Sets the working day's start (0 to 1439 minutes) for this launch. A UI test that opens Night Planning passes `0`, because between midnight and the start time the flow is different (see CLAUDE.md). |
| `-JamaalWeekdayLevel low\|medium\|high` | Makes every weekday start on that level. Weekends default to Low, which hides tasks that are not urgent and important, so a test that expects a task on Today passes `medium`. |
| `-JamaalMorning` / `-JamaalEvening` | Pretend it is 09:00 / 21:00 for the morning card and the evening row. |
| `-JamaalNextGap` | Pretends it is 09:00 and adds a fixed Anchor at 11:00 (30 minutes), so the next-gap line has a two-hour gap whatever the time. |
| `-JamaalNextGapAfterHours` | Pretends it is 20:00, after the working day, so the next-gap line has nothing to point at. |
| `-JamaalCompactToday` | Keeps Today's folded parts (slider, Anchors, Habits) closed, as on a real first launch. |
| `-JamaalWellbeing gathering\|steady\|strained` | Gives Wellbeing a history. |
| `-JamaalAccess subscribed\|readOnly\|trial:N` | Forces the access state: subscribed, read-only, or N days left in the trial. |
| `-JamaalBeta` | Makes the storefront behave as in a TestFlight beta, for the beta-only Subscription screen. |
| `-JamaalCalmJanuary` | Shows the January card on Today whatever the date (without it, a debug in-memory run never shows it). |
| `-JamaalExitNotice` | Shows the "didn't close properly" card on Today. |

## Where to start and what to open

| Flag | What it does |
|---|---|
| `-JamaalTab today\|habits\|anchors\|wellbeing\|settings` | Opens that tab first. |
| `-JamaalOpenAdd` | Opens the Add sheet. |
| `-JamaalOpenTask` / `-JamaalOpenDefer` | Opens the sample clinic task's detail; with `-JamaalOpenDefer`, its defer sheet too. |
| `-JamaalOpenHabit` / `-JamaalOpenRule` | On a wide layout (iPad, Mac, Duo), starts with the Water habit or the School run rule selected, so the pane is not empty. |
| `-JamaalBegin` / `-JamaalOpenFocus` | Starts a session on the sample "Draft" task, 24 minutes in; the second opens the focus screen. |
| `-JamaalPlan N` | Opens Night Planning at step N (1 Review to 4 Load). |
| `-JamaalOnboarding` / `-JamaalOnboardingStep N` | Shows first-launch onboarding (in-memory runs skip it otherwise), starting at step N. |
| `-JamaalOpenURL jamaal://…` | Opens that link as a widget tap would. |

## Appearance and size

| Flag | What it does |
|---|---|
| `-JamaalTheme light\|dark` | Forces the appearance. |
| `-JamaalWidthClass compact\|regular` | Forces the horizontal size class the app's layout reads, and shows a small control to switch it (to stand in for the two displays of an iPhone Duo). |
| `-JamaalSizeHUD` | Shows the size the app is laid out at. |
| `-JamaalMacWindow WxH` | Opens the Mac window at that size (for the store pictures). |
| `-JamaalWidgetGallery` | Shows the widget views in each state, light and dark, to look at them without a Home Screen. |

Not listed here: `-ApplePersistenceIgnoreState YES` is a system argument the Mac store-picture test passes so the window opens fresh.
