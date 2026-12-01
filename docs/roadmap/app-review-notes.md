# App Review notes

The text to paste into App Store Connect for Jamaal 1.0, with what each part is for. It belongs to step D6 of the [release day runbook](release-day-runbook) and to the [release process](release-process). Written 1 Dec 2026 (#428). If a sentence stops being true, change it here and in App Store Connect together.

## What App Review needs to know

| Question a reviewer will have | The answer, and where it is said |
|---|---|
| Do I need an account or a demo login? | No. There is no sign-in, no account and no server. **Sign-in required: off**, and no demo account is entered. |
| How do I see the subscriptions? | Settings, then Subscription, then **See plans**. The paywall also appears by itself once the 14-day trial has ended. |
| Is the trial a StoreKit introductory offer? | No. It is **app-managed**: it starts at first launch, with no payment details, and is counted from the App Store download date. It is not an offer inside the subscription products. |
| What happens after the trial? | The app becomes **read-only**, not locked. See the note below. |
| Which build is this? | A build from a `v` tag. It behaves like the App Store (trial, paywall, plans), not like a TestFlight beta (full access, no paywall). The runbook's rehearsal proves this before submission. |
| Why these permissions? | Location (while in use) to work out prayer times for where the person is; notifications for reminders. Both are optional and requested in context. |

## App Review Information: Notes (paste this)

```
Jamaal is a calm daily planner: one Today list of tasks, habits and "Anchors" (fixed points such as prayer windows or the school run). It runs on iPhone, iPad and Mac from one App Store record.

NO ACCOUNT. There is no sign-in, no account and no server of ours; nothing needs a demo login. The person's data stays on their devices and syncs only through their own iCloud (CloudKit private database). The app collects no data (App Privacy: Data Not Collected). It has no ads and no tracking.

SUBSCRIPTIONS (auto-renewing, group "Jamaal"): Jamaal Yearly $24.99 and Jamaal Monthly $2.99. To see them: open Settings (bottom tab bar), then Subscription, then "See plans". The paywall states the price, the period, the automatic renewal, how to cancel, and links the Terms of Use (Apple's standard EULA) and the Privacy Policy. Restore Purchases is on the same screen. Purchases in review use the sandbox.

14-DAY TRIAL (managed inside the app, not an App Store introductory offer): the app is free to download and every feature works for 14 days from first launch, with no payment details asked. Settings > Subscription shows the days left.

AFTER THE TRIAL the app is read-only, not locked. Today, habits, history and wellbeing stay visible, and the things that are part of living the day keep working: ticking a task off, logging a habit, marking an Anchor attended, and the focus timer. Creating or editing items, Night Planning and changing the plan need a subscription; a locked control stays visible and opens a short, calm sheet that offers the plans. "Export my data" always works. Subscribing lifts everything at once and nothing is lost. The paywall appears once a day after the trial and has a plain "Not now".

PERMISSIONS (both optional): Location, while in use, only to work out prayer times for the person's place (they can search for a place instead). Notifications, for reminders the person chooses (evening planning, habits, Anchors). Both are requested in context, when the person uses the feature.

HOW TO TRY IT in two minutes: finish the short onboarding, add a task on Today and tick it off, open Habits and log one, then open Settings > Subscription > See plans.

Contact: support@jamaal.app
```

Length: about 2,300 characters, inside App Store Connect's 4,000 limit.

## Per-subscription review notes

Each of the two subscriptions needs a screenshot and a note when it is attached to the version (runbook step D4). Use the same note for both, changing the plan name.

```
Auto-renewing subscription in the group "Jamaal". It unlocks shaping the plan after the app's own 14-day trial (creating and editing tasks, habits and Anchors, Night Planning, capacity). To find it: Settings > Subscription > See plans. The screenshot is the paywall in the release build.
```

**Screenshot:** the paywall, retaken from the release candidate (an iPhone simulator launched with `-JamaalInMemory -JamaalAccess readOnly` shows it; replace `docs/images/subscription-paywall.png` if the paywall has changed since).

## Before you press Submit

- [ ] The build attached to the version is from a **`v` tag**, and its post-clone log said *marked this build as an App Store build*.
- [ ] In that build's TestFlight install, Settings > Subscription does **not** say Beta.
- [ ] Both subscriptions are *Ready to Submit*, in the group **Jamaal**, and attached to this version.
- [ ] **Sign-in required** is off; the contact name, email and **phone number** (App Store Connect asks for one) are filled in.
- [ ] `https://jamaal.app/privacy` and `https://jamaal.app/support` open.
- [ ] The Terms of Use link on the paywall is Apple's standard EULA, and the listing's **License Agreement** field is left as the standard one.

## Things App Review may ask

- *"The trial isn't an introductory offer."* Correct and deliberate: the trial is app-managed so that no card is needed to try the app. The paywall says what the trial is and when it ends. Reply in the Resolution Center with the 14-day trial paragraph above.
- *"How do I reach the read-only state?"* The trial is 14 days from first launch, so it cannot be reached in a review session. The sentences above describe it; if a reviewer needs to see it, say that the paywall and the locked controls appear after the 14 days.
- *"Does it need iCloud?"* It is used for sync between the person's own devices, and for nothing else. There is no account of ours.
