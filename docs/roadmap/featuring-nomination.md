# Featuring nomination

The text for Apple's featuring nomination form in App Store Connect (#442). Paste each block into the field it fits; the form shows its own limits and fields, so trim to them. **Verify** the form's current fields and lead times in App Store Connect: they change, and this page cannot see them. Only claims the repo can back up are made here; the list at the end is what you must confirm before pressing Submit.

## Which nominations

1. **Now: the launch (1.0).** Jamaal is live; nominate it as a new app, with the January reset as the reason for now.
2. **Soon: the in-app event** *A calm January*, once it exists in App Store Connect (an event can be nominated on its own).
3. **Later: the 1.1 update** (Apple Watch app, Live Activity, interactive widgets), as an update nomination, once it is built. Do not describe 1.1 as available before it ships.

## The blocks (for the launch)

### One line (157 characters)
```
A calm daily planner: one list for today, habits as a grid of days instead of streaks, and the fixed points of your day, from prayer times to the school run.
```

### Short description (353)
```
Jamaal puts tasks, habits and the fixed points of your day (prayer windows, the school run, bin night) in one calm list for today. It shows habits as a grid of days, never a streak, and helps you plan tomorrow in five short steps each evening. Built by one independent developer for iPhone, iPad and Mac, with widgets, iCloud sync and nothing collected.
```

### Why now, and what makes it special (622)
```
Every January people look for a way to start again, and most planners answer with streaks that punish a missed day. Jamaal is the opposite: one list, just today, in a sensible order; habits shown as a grid of days where a miss is a single pale square, not a broken chain; and "Anchors", the fixed points a day moves around (prayer windows, school runs, bin night), which other planners treat as ordinary tasks. A short Night Planning flow each evening sets up tomorrow around those anchors, with a gentle check that the load is about right. The voice is calm and non-judgemental throughout: no urgency, no scores to chase.
```

### Apple technologies (417)
```
Built natively in SwiftUI and SwiftData for iPhone, iPad and Mac from one app. iCloud (CloudKit) sync across devices with no account and no server of ours. Home Screen and Lock Screen widgets (Next Anchor and Today). The Liquid Glass design language. Two-pane layouts for the iPhone Duo and its tabletop pose, where the focus timer splits at the crease. Swift Charts for the wellbeing reading. StoreKit subscriptions.
```

### Accessibility (220)
```
Dynamic Type and accessibility labels on its controls, with accessibility audits run in the automated tests. Colour is never the only carrier of meaning: every habit grid has a key in words, and states are named in text.
```

### Privacy (190)
```
Data Not Collected. There is no account, no tracking and no advertising; the app's data stays in the person's own iCloud, and diagnostics stay on the device unless they choose to share them.
```

### About the developer (311)
```
Jamaal is made by one independent developer, for their own use first: a replacement for bouncing between a reminders app, a task app and a calendar that never stuck. It is general, not religion-specific: Islamic practice (Qur'an reading, dhikr) and exercise or running are just presets of the same habit engine.
```

## Facts for the form

| Field | Value |
|---|---|
| App | Jamaal, bundle ID `dev.fhdamd.Jamaal`, one record for iPhone, iPad and Mac |
| Category | Productivity |
| Platforms | iPhone, iPad, Mac (and the iPhone Duo's layouts) |
| Price | Free to download; 14-day free trial; $2.99 a month or $24.99 a year |
| Release | Live since December 2026 (set the date to the real one) |
| Support / marketing / privacy | `https://jamaal.app/support`, `https://jamaal.app`, `https://jamaal.app/privacy` |
| Languages | English (do not claim others) |
| Art to have ready | The app icon; the App Store screenshots (`assets/appstore/store-ready/`); the Design slides when they exist; a 16:9 image if you nominate the event (made in Design) |

## What to leave out

- The Apple Watch app, Live Activity, interactive widgets, sharing or referral: not built.
- Any claim of awards, downloads, ratings or press: none yet.
- "Best" or "only". Say what it does.
- Praise for the editors, or urgency. The tone is the app's: calm.

## Confirm before you submit

1. **The four technologies claims** are in the build you shipped: iCloud sync, widgets (Next Anchor, Today), the foldable layouts, Swift Charts for Wellbeing. (Checked in the code on 21 Dec.)
2. **VoiceOver:** the pass on a real iPhone is still to do. The block says *accessibility labels* and *audits*, not "fully VoiceOver-tested". Do the pass before you say more.
3. **The iPhone Duo.** The first listing text left it out as "not a shipping device"; App Store Connect now has a Duo section, so it is real. Keep the sentence only if you are happy to name it.
4. **"Independent developer".** Add where you are based if you want to; the page does not say.
5. **The dates.** The form asks when; give the real launch date and the date of any event.
6. **A person's name and contact** on the form is yours to fill in; none is written here.

## After you submit

Nothing visible happens unless Apple's editors choose to feature the app. Do not wait for it: the rest of the launch plan (`docs/roadmap/launch-plan.md`) does not depend on it. Re-nominate when 1.1 ships.
