# In-app event: A calm January

The fields for an App Store in-app event for January 2027 (#453). Paste each into the matching field in App Store Connect (**Distribution > In-App Events**). The limits below are the ones App Store Connect has had; it shows its own, so **verify** each and trim to fit. Only claims the app can back up are made.

## The fields

| Field | Value | Limit |
|---|---|---|
| **Reference name** (internal) | `A calm January 2027` | 64 |
| **Event badge** | Special Event (the choices are Challenge, Competition, Live Event, Major Update, New Season, Premiere, Special Event) | |
| **Event name** | `A calm January` (14) | 30 |
| **Short description** | `Begin the year with one list, not a streak.` (43) | 50 |
| **Long description** | `Start with one list, one Anchor and one habit. At the end of each week, look at your grid of days, not your guilt.` (114) | 120 |
| **Starts** | Fri 1 Jan 2027, 12:00 am, your time zone | |
| **Ends** | Sun 31 Jan 2027, 11:59 pm (31 days: an event may run at most 31 days) | |
| **Publish** | As soon as it is approved (events can be shown up to about two weeks before they start: verify) | |
| **Purpose** | Attract new users (it can also keep active users) | |
| **Priority** | Normal | |
| **Territories and languages** | Where the app is sold; English | |
| **Who can take part** | Everyone (the app is free to try) | |
| **Deep link** | `jamaal://today` (the app opens on Today). If App Store Connect only accepts a web link, leave it empty: opening the App Store page is fine. | |

## The images (made, in `assets/appstore/social/`, local)

- **Event card:** `event-card.png`, **1920 × 1080** (landscape, 16:9): the habit grid on a soft mint ground.
- **Event details page image or video:** a **portrait** asset, **1080 × 1920 or 2160 × 3840** (App Store Connect's own list of supported sizes): `event-details-1080x1920.png` (dark, on deep blue; the main one), `event-details-2160x3840.png` (the same at double size) and `event-details-light-1080x1920.png` (light, on mint). The card and the details page take different shapes: do not upload the card there.
- Both are **text-free** on purpose: App Store Connect lays the event name and badge over the card, and text in the picture can clash with it (verify the current guidance). The left side is left quiet for that. They show only the real Habits screen, with no prayer times.
- If Design makes a final version, it replaces these: 1920 × 1080, 16:9, the same rules.

## What the event needs in the app

An in-app event belongs to the **app record**, not to a build, and it is reviewed separately from app updates: **it can be created and submitted now against the live 1.0**. Everything it describes already exists in 1.0 (one list, Anchors, habits, the Habits grid), and so does the `jamaal://today` link.

A reviewer may still ask what the event does *inside* the app, because 1.0 has nothing January-specific. If it is queried, the reply comes back in a day or two and the wording can be changed. To make it concrete there is a small **January card on Today** ([A calm January](../journeys/calm-january), merged and waiting for the 1.0.1 release): three steps ticking as they are done, then one line pointing at the Habits grid; January 2027 only, dismissible, no data or model. **It is a bonus, not a requirement**: release 1.0.1 when it suits; the event does not wait for it.

## Timing

Submit the event for review **now** (it is reviewed separately from the app, and the review takes a day or two: verify). If it is not approved by 1 January, it can start late: the dates can be changed.

## Then

- **Nominate the event** for featuring (the form has an *In-App Event* type) once it is approved: [Featuring nomination](featuring-nomination).
- **Post about it** on 1 January: master post 8 in the [Social plan](social-plan).
