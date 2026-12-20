# Design handoff: App Store pictures

The real app, captured with a curated dataset (`-JamaalStoreShots`), in Light appearance. **The system status bar, the iPadOS window grip and the Duo's status pill have been taken out**; please do not draw one back in. Nothing here is composed: turning these into the store slides is the job in [the brief](../../../docs/design/app-store-screenshots-brief).

Regenerate with `capture-ios.sh`, `capture-iphone-extra.sh`, `capture-ipad.sh`, `capture-mac.sh` and `capture-duo.sh` (the Duo poses are set by hand in Device Hub), then `prepare-handoff.py`. Capture between 08:00 and midnight: Night Planning behaves differently in the small hours.

## iPhone 6.9"
Canvas to make: 1320 × 2868. App Store Connect, iPhone (the required set). The first three are what show in search.

| File | Pixels | What it shows |
|---|---|---|
| `iphone-6.9/01-today.png` | 1320 × 2868 | Today, compact top: the headline, the day's load folded to one line, Jamaal's cards, Anchors and Habits folded, the next-gap line |
| `iphone-6.9/01b-today-open.png` | 1320 × 2868 | A task open as a sheet: the task detail is the editor (title, note checklist, category, effort, importance, due, repeat, history), with Begin, Mark done, Defer and Drop |
| `iphone-6.9/01c-today-tasks.png` | 1320 × 2868 | Today scrolled to the task list: the next-gap line, the tasks, then Yesterday and Coming up. The header floats over the list, so some faint text shows under it: keep it or crop it |
| `iphone-6.9/02-night-planning-build.png` | 1320 × 2868 | Night Planning step 3 of 5: tomorrow's shape, with its fixed commitments and free time |
| `iphone-6.9/02b-night-planning-load.png` | 1320 × 2868 | Night Planning step 4 of 5: the load check, "About right" |
| `iphone-6.9/02c-night-planning-review.png` | 1320 × 2868 | Night Planning step 1 of 5: reviewing today |
| `iphone-6.9/03-habits.png` | 1320 × 2868 | Habits: a group's 14-day strip with its key, then the habits; the fullest square is a finished day |
| `iphone-6.9/04-anchors.png` | 1320 × 2868 | Anchors: prayer times, the school run, bin night, plants |
| `iphone-6.9/05-wellbeing.png` | 1320 × 2868 | The gentle wellbeing reading |
| `iphone-6.9/06-focus.png` | 1320 × 2868 | The focus timer, with the task's checklist |
| `iphone-6.9/07-coming-up.png` | 1320 × 2868 | Coming up: tasks dated later wait here, off Today |
| `iphone-6.9/08-day-review.png` | 1320 × 2868 | Day review: yesterday, what was done, deferred or carried, and the habits |

## iPhone 6.9", dark appearance
Canvas to make: 1320 × 2868. **Social posts only**, not an App Store set (those are Light). Pair a dark post with a light one.

| File | Pixels | What it shows |
|---|---|---|
| `iphone-6.9-dark/01-today.png` | 1320 × 2868 | Today, compact top: the headline, the day's load folded to one line, Jamaal's cards, Anchors and Habits folded, the next-gap line |
| `iphone-6.9-dark/01b-today-open.png` | 1320 × 2868 | A task open as a sheet: the task detail is the editor (title, note checklist, category, effort, importance, due, repeat, history), with Begin, Mark done, Defer and Drop |
| `iphone-6.9-dark/02-night-planning-build.png` | 1320 × 2868 | Night Planning step 3 of 5: tomorrow's shape, with its fixed commitments and free time |
| `iphone-6.9-dark/02b-night-planning-load.png` | 1320 × 2868 | Night Planning step 4 of 5: the load check, "About right" |
| `iphone-6.9-dark/03-habits.png` | 1320 × 2868 | Habits: a group's 14-day strip with its key, then the habits; the fullest square is a finished day |
| `iphone-6.9-dark/04-anchors.png` | 1320 × 2868 | Anchors: prayer times, the school run, bin night, plants |
| `iphone-6.9-dark/05-wellbeing.png` | 1320 × 2868 | The gentle wellbeing reading |
| `iphone-6.9-dark/06-focus.png` | 1320 × 2868 | The focus timer, with the task's checklist |

## iPad 13", landscape
Canvas to make: 2752 × 2064. App Store Connect, iPad 13".

| File | Pixels | What it shows |
|---|---|---|
| `ipad-13-landscape/01-today-task-open.png` | 2752 × 2064 | Today with a task open beside the list: the task detail is the editor |
| `ipad-13-landscape/01b-today.png` | 2752 × 2064 | Today on the wide layouts, nothing open |
| `ipad-13-landscape/02-night-planning-build.png` | 2752 × 2064 | Night Planning step 3 of 5: tomorrow's shape, with its fixed commitments and free time |
| `ipad-13-landscape/02b-night-planning-load.png` | 2752 × 2064 | Night Planning step 4 of 5: the load check, "About right" |
| `ipad-13-landscape/03-habits-open.png` | 2752 × 2064 | Habits with the Water habit open: its six-week grid and key |
| `ipad-13-landscape/04-anchors-open.png` | 2752 × 2064 | Anchors with the School run rule open |
| `ipad-13-landscape/05-wellbeing.png` | 2752 × 2064 | The gentle wellbeing reading |
| `ipad-13-landscape/06-focus.png` | 2752 × 2064 | The focus timer, with the task's checklist |

## Mac window
Canvas to make: 2880 × 1800 (the pictures are the window, 2048 × 1250; the Settings window is smaller). App Store Connect, Mac.

| File | Pixels | What it shows |
|---|---|---|
| `mac/01-today-task-open.png` | 2048 × 1250 | Today with a task open beside the list: the task detail is the editor |
| `mac/02-night-planning-build.png` | 2048 × 1250 | Night Planning step 3 of 5: tomorrow's shape, with its fixed commitments and free time |
| `mac/03-habits-open.png` | 2048 × 1250 | Habits with the Water habit open: its six-week grid and key |
| `mac/04-anchors-open.png` | 2048 × 1250 | Anchors with the School run rule open |
| `mac/05-wellbeing.png` | 2048 × 1250 | The gentle wellbeing reading |
| `mac/06-focus.png` | 2048 × 1250 | The focus timer, with the task's checklist |
| `mac/07-settings-window.png` | 620 × 728 | The Mac's own Settings window |

## iPhone Duo, by pose
Canvas to make: your choice. Website, social and product-page art. There is no Duo slot in App Store Connect.

### half-open: half open, vertical crease: the inner display, the two panes meeting at the crease

| File | Pixels | What it shows |
|---|---|---|
| `iphone-duo/half-open/1-today-open.png` | 2853 × 2007 |  |
| `iphone-duo/half-open/2-habits-open.png` | 2853 × 2007 |  |

### inner-landscape: fully open, landscape: the inner display (951 × 669 pt)

| File | Pixels | What it shows |
|---|---|---|
| `iphone-duo/inner-landscape/1-today-open.png` | 2853 × 2007 |  |
| `iphone-duo/inner-landscape/2-night-build.png` | 2853 × 2007 |  |
| `iphone-duo/inner-landscape/3-habits-open.png` | 2853 × 2007 |  |
| `iphone-duo/inner-landscape/4-anchors-open.png` | 2853 × 2007 |  |
| `iphone-duo/inner-landscape/5-wellbeing.png` | 2853 × 2007 |  |

### outer: closed: the outer display (466 × 678 pt)

| File | Pixels | What it shows |
|---|---|---|
| `iphone-duo/outer/1-today.png` | 1398 × 2034 |  |
| `iphone-duo/outer/2-habits.png` | 1398 × 2034 |  |
| `iphone-duo/outer/3-anchors.png` | 1398 × 2034 |  |
| `iphone-duo/outer/4-focus.png` | 1398 × 2034 |  |
| `iphone-duo/outer/5-wellbeing.png` | 1398 × 2034 |  |

### tabletop: tabletop: the inner display, portrait, the timer split at the crease

| File | Pixels | What it shows |
|---|---|---|
| `iphone-duo/tabletop/1-focus.png` | 2007 × 2853 |  |

Total: 9.4 MB.
