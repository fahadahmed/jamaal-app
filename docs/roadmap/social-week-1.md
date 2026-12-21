# Social: the first week (Tue 22 to Sun 27 Dec)

The first week of the [Social plan](social-plan), as a queue you can paste into Buffer (or post by hand). Three posts, a Story and a question. **Nothing is posted by anyone but you.** Times are in your local time (Melbourne). Skip 25 December: a calm app posting on Christmas Day gets lost. The week starts on Tuesday because the Monday 8 am slot had passed when the drafts were made.

## What is already in Buffer (21 Dec)

- **Instagram (@jamaal_app) drafts, with the media attached and a planned time:** the launch Reel (Tue 22, 8:00 am), the "It's live" Story with the App Store link sticker (Tue 22, 12:00), "Why I built it" (Wed 23, 7:00 pm), the Anchors Reel (Sat 26, 9:00 am) and the question Story (Sun 27, 6:00 pm). They are **drafts**: open each in Buffer, check it, and press the schedule button. Nothing publishes until you do.
- **Ideas for the other channels** (Threads, Facebook, TikTok, YouTube), with the captions and media, because only Instagram is connected to this Buffer account (the free plan allows three channels). Connect the channels and turn each idea into a post.
- **The bio link:** Instagram's bio link probably still points at the waitlist or TestFlight page from the beta. **Change it to the App Store link** before the launch post goes out, or "link in bio" sends people to the wrong place.
- **How the files got there:** the clips and cards were uploaded from disk with Buffer's upload tool, not by a public link. The three still images (the two Stories and the "Why I built it" card) were made from the real screens; they are in `assets/appstore/social/` (local).

**Attaching the video.** Buffer takes video and image files only from a public web address, so a clip on your Mac is attached **in Buffer's own composer** (upload the file), not through a connection. The clips are in `assets/appstore/social/` (made by `make-clip.sh`; not in git). For every video: turn on captions, and add music in the platform's editor. The link everywhere: `https://apps.apple.com/app/id6824754770` (open it once to check); on Instagram say "link in bio" and put it in the bio.

## Tue 22 Dec, 8:00 am: Launch (master post 1)

- **Asset:** `today-light.mp4` (vertical, light, mint ground, 19 s). **Alt text / description:** *The Jamaal app's Today screen: "Four things, gently paced", then a slow scroll down to a list of tasks.*
- **Where:** Instagram Reel, TikTok, YouTube Short, Facebook Reel; Threads as text (with the link).

**Instagram and Facebook (long)**
```
Jamaal is on the App Store.

It is a calm daily planner for iPhone, iPad and Mac: one list for today, your tasks, habits and the fixed points of your day, in a sensible order.

I built it because three apps for one day never worked for me. Free to try for 14 days, no card needed. Link in bio.

#dailyplanner #habittracker #productivityapp #calmproductivity #iosapps
```

**TikTok and YouTube Shorts** (title: `One list. Just today.`)
```
One list. Just today. Jamaal, a calm daily planner for iPhone, iPad and Mac. Free to try for 14 days. #dailyplanner #productivityapp #calmproductivity
```

**Threads**
```
Jamaal is on the App Store: one calm list for today, with your tasks, habits and the fixed points of your day. Built because three apps for one day never stuck for me. Free to try for 14 days. https://apps.apple.com/app/id6824754770
```

## Tue 22 Dec, 12:00: an Instagram Story

- **Asset:** `story-live.png` (1080 × 1920, "It's live." on the mint ground with the Today screen).
- **Link:** the App Store link is set on the Story draft; check the sticker shows in Instagram.

## Wed 23 Dec, 7:00 pm: Why I built it (master post 6, dark)

- **Asset:** `why-built.png` (1080 × 1350, the dark Today screen under "Why I built it."). **Alt text** is set on the draft.
- **Where:** Instagram (single image), Facebook, Threads.

**Instagram and Facebook (long)**
```
For years my day lived in three places, and none of them stuck.

I wanted one list, in a sensible order, that also knew about the things my day moves around, like the school run. So I built it. Jamaal is the app I wanted to use. It is calm on purpose.

Link in bio.

#dailyplanner #calmproductivity #indieapp #iosapps
```

**Threads**
```
I kept bouncing between a reminders app, a task app and a calendar, and none of them stuck. So I built the one I wanted: one list, in a sensible order, that knows about the fixed points of my day. https://apps.apple.com/app/id6824754770
```

## Sat 26 Dec, 9:00 am: Anchors (master post 2)

- **Asset:** `anchors-light.mp4` (12 s). **Alt text / description:** *The Anchors list in Jamaal: Bin night, School run, Swimming lessons, Water the plants; then the School run's coming-up pick-up and drop-off times.*
- **Where:** Instagram Reel, TikTok, YouTube Short, Facebook Reel; Threads as text.

**Instagram and Facebook (long)**
```
Some things in your day are not tasks. They are fixed.

The school run. Bin night. Swimming lessons. Watering the plants. These are not things you "get done": your day moves around them.

Jamaal calls them Anchors. It shows them in their windows and plans the rest of your day around the gaps. Not a task. An anchor.

#dailyplanner #productivityapp #calmproductivity #parenting #iosapps
```

**TikTok and YouTube Shorts** (title: `What your day moves around`)
```
Some things in your day are not tasks. The school run. Bin night. Jamaal calls them Anchors and plans around them. #dailyplanner #productivityapp #calmproductivity
```

**Threads**
```
Some things in your day are not tasks: the school run, bin night, swimming lessons. Your day moves around them. Jamaal calls them Anchors and plans the gaps between. https://apps.apple.com/app/id6824754770
```

## Sun 27 Dec, 6:00 pm: A question (master post 9), a Story and Threads

**Asset:** `story-question.png` (1080 × 1920, deep blue).

```
What are the fixed points of your day? The school run, a class, the bins? What does your day move around? Tell me and I will tell you what it would look like as an Anchor in Jamaal.
```
Reply to every answer for the first hour. It is the best research you will get.

## Next week (already made, to schedule)

- **Wed 30 Dec, 7:00 pm:** `night-dark.mp4`, "Plan tomorrow, tonight" (master post 4).
- **Fri 1 Jan, 8:00 am:** "A calm January" (master post 8), with the in-app event image once Design has made it.

## Before you post, every time

- [ ] The clip is the right one and plays to the end (it loops).
- [ ] Captions are on; alt text is added.
- [ ] No prayer times in the clip (these three are general; the Islamic clip is separate).
- [ ] The link opens Jamaal's page.
- [ ] No price, no streak, no exclamation marks, nothing that is not built.
- [ ] The platform's AI label is set only if you used AI footage or an AI voice (none of these use either).
