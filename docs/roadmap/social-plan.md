# Social plan and master posts

For Jamaal's launch (see the launch plan, `docs/roadmap/launch-plan.md`). A plan for one person with a few hours a week, and **master posts**: each idea is written once, with a version for every kind of channel, so making a post is cutting it down, not starting again. Drafts only: **nothing is posted without the owner's say-so.**

## The idea: make once, post where it fits

Five channels do not need five kinds of content. Two kinds are enough:

- **A vertical video, 15 to 30 seconds**: made once, posted to Instagram Reels, TikTok, YouTube Shorts and Facebook Reels. Same file, four uploads.
- **A text or image post**: the same idea as a carousel (Instagram), a short text post (Threads), and a link post (Facebook).

## Channels and their jobs

| Channel | Its job | What goes there | Effort |
|---|---|---|---|
| **Instagram** (@jamaal_app) | The home. Where people check the app is real and looks right. | Reels, carousels, a few Stories | The main one |
| **Threads** | Talking like a person: building in public, replies, small thoughts. | The short caption of each master post, plus replies | Low: text only, five minutes |
| **TikTok** | Reach beyond people who know the app. | The vertical video, reposted | Almost none after the video |
| **YouTube** | The permanent, searchable home for video. | The same vertical videos as **Shorts**, plus **one** 60 to 90 second "Jamaal in 90 seconds" on launch | One extra video, once |
| **Facebook** | A Page that exists, for parents and for people who search. | Cross-post from Instagram (Meta does it for you) | None, after setting it up |

**Start with Instagram and Threads**, post the video to TikTok and Shorts, and let Facebook follow Instagram. That is two channels to *write for* and three to *copy to*. Add nothing else until the first month's numbers say it is worth it.

**Rhythm:** three master posts a week, two or three Stories, a reply session. About three to four hours a week, with batch-making on one day.

## The theme: day is light, night is dark (and no face)

- **Light and dark by time of day.** Posts about the *day* (Today, the list, Habits, Anchors, the next gap) use the app's **Light** appearance on a soft mint or paper ground. Posts about the *evening* (Plan tomorrow, tonight; Night Planning; Focus) use **Dark** on the deep-blue ground (`#0C4767`). Alternate them down the feed so the Instagram grid reads as a pattern: light, dark, light. The dark screens are in `assets/appstore/design-handoff/iphone-6.9-dark/` (social only: the App Store pictures stay Light).
- **The app is the star, and nobody is on camera.** Every video is a **real screen recording** of the real app (a UI test drives it, so it is calm and steady), with the headline in Fraunces above it, captions, and music or an optional AI voice-over. `assets/appstore/make-clip.sh` makes them: it needs no camera and no editing skills.
- **Recurring series** give the posts a shape without a person: **Anchor of the week** (a real fixed point shown as an Anchor), **Plan tomorrow, tonight** (the dark evening post), **The grid of the month**, and **Jamaal says** (the companion card's calm one-liners as posts; the round "J." is the character).
- **AI-generated video is for backgrounds, never for the app.** It would invent screens that do not exist, and the house rule is real screens only. Fine uses: calm ambient b-roll behind a real recording, abstract transitions, a voice-over. Label realistic AI footage with each platform's AI-content setting.

## House rules

- **Voice:** calm, supportive, never urgent. No "don't miss out", no countdowns, no exclamation marks, no "hack your life". Short sentences.
- **Real screens only.** The captures in `assets/appstore/design-handoff/` (or a screen recording of the live app). Nothing redrawn.
- **Say only what is built:** no Apple Watch, no Live Activity, no sharing. Price only as the app says it: *free to try for 14 days, then $2.99 a month or $24.99 a year*; better to leave it out of posts.
- **No streaks, no scores to chase** in the copy either.
- **The link:** `https://apps.apple.com/app/id6824754770` (open it once to check). On Instagram say "link in bio" and put it in the bio.
- **Hashtags:** three to five, at the end, never a wall. Suggested pool: `#dailyplanner` `#habittracker` `#productivityapp` `#calmproductivity` `#iosapps`; for Anchors, add `#prayertimes` only where the post is about prayer.
- **Accessibility:** add alt text to every image, and captions (subtitles) to every video, both in the app's own words.

## Master posts

Each one: a **hook** (the first line, which carries the post), a **visual**, a **long caption** (Instagram, Facebook), a **short caption** (Threads, under 500 characters), and a **video script** (15 to 30 seconds, with the on-screen text).

### 1. Launch: "One list. Just today."
- **Visual:** carousel: Today (`01-today`), the task list (`01c-today-tasks`), Night Planning, Habits, Anchors. Video: a 20-second screen recording of Today.
- **Hook:** Jamaal is on the App Store.
- **Long:** *Jamaal is on the App Store. It is a calm daily planner for iPhone, iPad and Mac: one list for today, tasks, habits and the fixed points your day moves around, in a sensible order. I built it because three apps for one day never worked for me. It is free to try for 14 days, no card needed. Link in bio.*
- **Short:** *Jamaal is on the App Store: one calm list for today, with your tasks, habits and the fixed points of your day. Built because three apps for one day never stuck for me. Free to try for 14 days. [link]*
- **Video script:** 0-3s on-screen "One list. Just today." showing Today. 3-12s scroll the list, tick a task. 12-18s "Plan tomorrow, tonight." (the moon button). 18-22s "Jamaal. On the App Store." No voice-over needed.

### 2. Anchors: "What your day moves around"
- **Visual:** carousel or video of Anchors (`04-anchors`): Bin night, Salah, School run, Swimming lessons.
- **Hook:** Some things in your day are not tasks. They are fixed.
- **Long:** *Prayer times. The school run. Bin night. Watering the plants. These are not things you "get done": your day moves around them. Jamaal calls them Anchors: it shows them in their windows and plans the rest of your day around the gaps. Not a task. An anchor.*
- **Short:** *Some things in your day are not tasks: prayer times, the school run, bin night. Your day moves around them. Jamaal calls them Anchors and plans the gaps between. [link]*
- **Video script:** 0-3s "Not everything is a task." 3-10s the Anchors list, one row after another. 10-18s Today showing the next-gap line ("Free until Dentist. 2h. Fits: …"). 18-22s "Plan around what is fixed."

### 3. Habits: "A grid of days, not a streak"
- **Visual:** the Morning strip with its key, then the Water habit's six-week grid (`03-habits`, `03-habits-open`).
- **Hook:** A missed day should not erase the rest.
- **Long:** *Streaks punish a missed day by wiping out everything before it. Jamaal shows habits as a grid of days. A miss is one pale square. The days you did are still dark. Look at the grid and see how the month really went, not whether you broke a chain.*
- **Short:** *Streaks wipe out a month because of one missed day. Jamaal shows habits as a grid of days: a miss is one pale square, and the rest of the month still counts. [link]*
- **Video script:** 0-3s "Missed a day?" 3-10s the grid fills in, square by square. 10-16s point at one pale square: "One pale square." 16-22s "Not a broken streak."

### 4. Night Planning: "Plan tomorrow, tonight"
- **Visual:** Night Planning step 3 (`02-night-planning-build`) and the load check (`02b`), five steps.
- **Hook:** Tomorrow goes better if you decide tonight.
- **Long:** *Five short steps, once a day: look back at today, carry forward what is left, build tomorrow around your fixed points, check that the load is about right, and close the day. You can skip it any night. By morning the list is ready.*
- **Short:** *Five short steps each evening: review today, carry forward, build tomorrow, check the load, close the day. You can skip any night. By morning the list is ready. [link]*
- **Video script:** 0-3s "Five minutes. Tonight." 3-16s the five steps ticking off. 16-22s "Tomorrow starts ready."

### 5. A day in Jamaal (the 90-second video, also cut into Shorts)
- **Visual:** a screen recording of a real day: the morning list, ticking a task, a focus session, a habit, the evening plan.
- **Hook:** This is what a day in Jamaal looks like.
- **Long:** *A day in Jamaal, in ninety seconds: the list in the morning, a focus session with its checklist, a habit logged, and the evening plan for tomorrow.*
- **Short:** *A day in Jamaal in 90 seconds. [YouTube link]*
- **Video script (cut into three 20-second Shorts):** morning list; focus timer with the checklist; evening plan.

### 6. Why I built it
- **Visual:** the app icon or a calm real screen (no photo of a person needed), in Dark.
- **Hook:** I kept bouncing between a reminders app, a task app and a calendar.
- **Long:** *For years my day lived in three places, and none of them stuck. I wanted one list, in a sensible order, that also knew about the things my day moves around, like prayer times and the school run. So I built it. Jamaal is the app I wanted to use. It is calm on purpose.*
- **Short:** *I kept bouncing between a reminders app, a task app and a calendar, and none of them stuck. So I built the one I wanted: one list, in a sensible order, that knows about prayer times and the school run. [link]*
- **Video:** no camera: the same words as large on-screen text over a slow screen recording (or an AI voice-over). Use the Dark appearance if it is posted in the evening.

### 7. The next gap: "What fits before your next thing"
- **Visual:** the next-gap card on Today ("Free until Dentist. 2h. Fits: Draft the architecture review.").
- **Hook:** How long until your next fixed thing, and what fits?
- **Long:** *Between a school run and an appointment there is a gap. Jamaal tells you how long it is and which task fits. Not a schedule, just a nudge.*
- **Short:** *Jamaal looks at the gap before your next fixed thing and tells you what fits. Not a schedule, just a nudge. [link]*
- **Video script:** 0-3s "Free until 11:00." 3-10s the card, then tapping the suggested task. 10-15s "What fits."

### 8. A calm January (the in-app event)
- **Visual:** the event image (16:9), made in Design.
- **Hook:** You do not need a perfect streak to begin.
- **Long:** *A calm January: start with one list, one anchor and one habit. Look at your grid at the end of the week, not your guilt. Jamaal is free to try for 14 days.*
- **Short:** *A calm January: one list, one anchor, one habit. Look at your grid at the end of the week, not your guilt. [link]*
- **Video:** the three setup steps, 20 seconds.

### 9. A question: "What does your day move around?"
- **Visual:** a plain card with the question, or the Anchors list.
- **Hook:** What are the fixed points of your day?
- **Short and long (the same):** *Prayer times, the school run, a class, the bin? What does your day move around? Tell me and I will tell you what it would look like as an Anchor.*
- **Why:** a question gets replies, and replies are the best research on what people want.

## The first two weeks (a calendar to adapt)

| Day | Post | Where |
|---|---|---|
| Day 1 | 1. Launch (carousel + video) | Instagram, Threads, TikTok, Shorts, Facebook |
| Day 2 | Story: "It's live" + link sticker | Instagram |
| Day 3 | 6. Why I built it | Instagram, Threads |
| Day 5 | 2. Anchors | Instagram, Threads, TikTok, Shorts |
| Day 7 | 9. A question | Threads, Instagram Story |
| Day 9 | 3. Habits: a grid of days | all |
| Day 11 | 4. Night Planning | all |
| Day 12 | **5. Jamaal in 90 seconds** on YouTube | YouTube, link elsewhere |
| Day 14 | 7. The next gap | all |
| Jan 1 | 8. A calm January | all |

## Making the posts, in one batch

1. **One recording session:** `make-clip.sh <name> <light|dark> "<headline>"` records the simulator while a test drives the app, and cuts a 1080 x 1920 clip: about five minutes per clip. Today in Light is made; add one test per clip (Night Planning in Dark, Habits, Anchors, Focus). The sample data is the same every time.
2. **Design:** for the carousels and the event image, ask Claude Design for covers in the brand look (Fraunces headline, soft grounds); the handoff file for the App Store slides already carries the rules.
3. **Captions:** copy from this page; read each aloud once.
4. **Queue them:** in Buffer, one master post per slot, with each channel's version. Claude Code can create the drafts when the images exist. Drafts only: you approve each.
5. **Reply:** ten minutes a day, for the first two weeks.

## Measuring

Per master post: reach, saves and replies (more than likes), and clicks on the link. Per week: product page views and downloads in App Analytics. After two weeks, drop the format that did worst and make more of the one that did best. Judge by downloads and trial starts, not follower counts.

## To decide

1. **A voice-over or not:** captions and music alone, or an AI voice-over (labelled) for the 90-second video.
2. **TikTok and Facebook:** whether you want to open the accounts now, or after the first month.
3. **A launch giveaway of offer codes** (free time on a subscription) for a few people, or none.
