#!/usr/bin/env python3
"""Prepares the pictures for Design (#362): the raw captures with the system's own furniture taken out (the status bar, iPadOS's window grip).

    python3 assets/appstore/prepare-handoff.py

Reads assets/appstore/raw/<device>/ (capture-ios.sh, capture-ipad.sh, capture-mac.sh, capture-duo.sh) and writes assets/appstore/design-handoff/.
Needs Pillow. Composing the final slides is Design's job: see docs/design/app-store-screenshots-brief.md. (build.py is an earlier attempt at the
composing, kept as a reference for the sizes and the idea; it is not part of the handoff.)
"""
import os
import shutil

from PIL import Image

from build import DEVICES, clean_chrome

HERE = os.path.dirname(os.path.abspath(__file__))

# device: (raw folder, handoff folder, [(raw name, handoff name)])
SETS = {
    "iphone": ("iphone", "iphone-6.9", [
        ("1-today", "01-today"), ("2-night-build", "02-night-planning-build"), ("2-night-load", "02b-night-planning-load"),
        ("2-night-review", "02c-night-planning-review"), ("3-habits", "03-habits"), ("4-anchors", "04-anchors"),
        ("5-wellbeing", "05-wellbeing"), ("6-focus", "06-focus"), ("1c-today-tasks", "01c-today-tasks"),
        ("7-coming-up", "07-coming-up"), ("8-day-review", "08-day-review"), ("1b-today-open", "01b-today-open")]),
    # The dark appearance, for the social posts only (the App Store pictures are Light): `THEME=dark capture-ios.sh iphone`.
    "iphone-dark": ("iphone-dark", "iphone-6.9-dark", [
        ("1-today", "01-today"), ("2-night-build", "02-night-planning-build"), ("2-night-load", "02b-night-planning-load"),
        ("3-habits", "03-habits"), ("4-anchors", "04-anchors"), ("5-wellbeing", "05-wellbeing"), ("6-focus", "06-focus"),
        ("1b-today-open", "01b-today-open")]),
    "ipad": ("ipad", "ipad-13-landscape", [
        ("1b-today-open", "01-today-task-open"), ("1-today", "01b-today"), ("2-night-build", "02-night-planning-build"),
        ("2-night-load", "02b-night-planning-load"), ("3-habits-open", "03-habits-open"), ("4-anchors-open", "04-anchors-open"),
        ("5-wellbeing", "05-wellbeing"), ("6-focus", "06-focus")]),
    "mac": ("mac", "mac", [
        ("1-today-open", "01-today-task-open"), ("2-night-build", "02-night-planning-build"), ("3-habits-open", "03-habits-open"),
        ("4-anchors-open", "04-anchors-open"), ("5-wellbeing", "05-wellbeing"), ("6-focus", "06-focus"), ("7-settings-day", "07-settings-window")]),
}


# The Duo's own status pill (the time and the battery ring) sits at the top of its side column, per pose: the rectangle to paint out in
# capture pixels, and where to take the colour to paint it with (a point of the page beside it).
DUO_STATUS = {
    "outer": ((1150, 215, 1340, 490), (1100, 350)),
    "inner-landscape": ((2610, 40, 2853, 380), (2580, 235)),
    "half-open": ((2610, 40, 2853, 380), (2580, 235)),
    "tabletop": ((1600, 40, 2007, 240), (1500, 140)),
    "inner-portrait": ((1600, 40, 2007, 240), (1500, 140)),
}


# Pictures taken part-way down a screen, where the status strip needs the header's colour (see main).
HEADER_FADE = {"01c-today-tasks"}


def prepare_duo(out_root):
    """The Duo pictures are the displays as the system draws them; only the status pill is taken out."""
    from PIL import ImageDraw
    duo_raw = os.path.join(HERE, "raw", "duo")
    if not os.path.isdir(duo_raw):
        return
    for pose in sorted(os.listdir(duo_raw)):
        folder = os.path.join(duo_raw, pose)
        if not os.path.isdir(folder) or pose not in DUO_STATUS:
            continue
        rect, sample = DUO_STATUS[pose]
        out = os.path.join(out_root, "iphone-duo", pose)
        os.makedirs(out, exist_ok=True)
        for name in sorted(os.listdir(folder)):
            if not name.endswith(".png"):
                continue
            image = Image.open(os.path.join(folder, name)).convert("RGB")
            ImageDraw.Draw(image).rectangle(rect, fill=image.getpixel(sample))
            image.save(os.path.join(out, name), optimize=True)
            print("iphone-duo", pose, name, image.size)


def main():
    out_root = os.path.join(HERE, "design-handoff")
    for device, (raw_dir, folder, names) in SETS.items():
        spec = DEVICES[device.replace("-dark", "")]
        out = os.path.join(out_root, folder)
        os.makedirs(out, exist_ok=True)
        for raw_name, name in names:
            src = os.path.join(HERE, "raw", raw_dir, raw_name + ".png")
            if not os.path.exists(src):
                print("missing", src); continue
            image = Image.open(src).convert("RGB")
            if device != "mac":
                image = clean_chrome(image, spec["status_bar"], spec["grip"], "paint")      # painted out, never a made-up one drawn in
            if device == "iphone" and name in HEADER_FADE:   # (the Light set only)
                # Scrolled, the header floats over the list and the strip's top margin is whatever sits behind it (a button's tint once made it
                # pink): take the colour from the header itself, just under the strip.
                from PIL import ImageDraw
                raw = Image.open(src).convert("RGB")
                ImageDraw.Draw(image).rectangle((0, 0, image.width, spec["status_bar"]), fill=raw.getpixel((image.width // 2, spec["status_bar"] + 4)))
            image.save(os.path.join(out, name + ".png"), optimize=True)
            print(folder, name, image.size)
    prepare_duo(out_root)



# The README of the handoff folder: every file and its size, written from what is there.
NOTES = {
    "iphone-6.9": ("iPhone 6.9\"", "1320 × 2868", "App Store Connect, iPhone (the required set). The first three are what show in search."),
    "ipad-13-landscape": ("iPad 13\", landscape", "2752 × 2064", "App Store Connect, iPad 13\"."),
    "iphone-6.9-dark": ("iPhone 6.9\", dark appearance", "1320 × 2868", "**Social posts only**, not an App Store set (those are Light). Pair a dark post with a light one."),
    "mac": ("Mac window", "2880 × 1800 (the pictures are the window, 2048 × 1250; the Settings window is smaller)", "App Store Connect, Mac."),
    "iphone-duo": ("iPhone Duo, by pose", "your choice", "Website, social and product-page art. There is no Duo slot in App Store Connect."),
}
DUO_POSES = {
    "outer": "closed: the outer display (466 × 678 pt)",
    "inner-landscape": "fully open, landscape: the inner display (951 × 669 pt)",
    "half-open": "half open, vertical crease: the inner display, the two panes meeting at the crease",
    "tabletop": "tabletop: the inner display, portrait, the timer split at the crease",
    "inner-portrait": "fully open, portrait: the inner display, one column",
}


# What each picture shows, by file name (the same screen has the same name on every device), for the README's table.
SHOWS = {
    "01-today": "Today, compact top: the headline, the day's load folded to one line, Jamaal's cards, Anchors and Habits folded, the next-gap line",
    "01b-today": "Today on the wide layouts, nothing open",
    "01c-today-tasks": "Today scrolled to the task list: the next-gap line, the tasks, then Yesterday and Coming up. The header floats over the list, so some faint text shows under it: keep it or crop it",
    "01b-today-open": "A task open as a sheet: the task detail is the editor (title, note checklist, category, effort, importance, due, repeat, history), with Begin, Mark done, Defer and Drop",
    "01-today-task-open": "Today with a task open beside the list: the task detail is the editor",
    "02-night-planning-build": "Night Planning step 3 of 5: tomorrow's shape, with its fixed commitments and free time",
    "02b-night-planning-load": "Night Planning step 4 of 5: the load check, \"About right\"",
    "02c-night-planning-review": "Night Planning step 1 of 5: reviewing today",
    "03-habits": "Habits: a group's 14-day strip with its key, then the habits; the fullest square is a finished day",
    "03-habits-open": "Habits with the Water habit open: its six-week grid and key",
    "04-anchors": "Anchors: prayer times, the school run, bin night, plants",
    "04-anchors-open": "Anchors with the School run rule open",
    "05-wellbeing": "The gentle wellbeing reading",
    "06-focus": "The focus timer, with the task's checklist",
    "07-coming-up": "Coming up: tasks dated later wait here, off Today",
    "07-settings-window": "The Mac's own Settings window",
    "08-day-review": "Day review: yesterday, what was done, deferred or carried, and the habits",
}


def write_readme():
    root = os.path.join(HERE, "design-handoff")
    lines = [
        "# Design handoff: App Store pictures", "",
        "The real app, captured with a curated dataset (`-JamaalStoreShots`), in Light appearance. **The system status bar, the iPadOS window grip and "
        "the Duo's status pill have been taken out**; please do not draw one back in. Nothing here is composed: turning these into the store slides "
        "is the job in [the brief](../../../docs/design/app-store-screenshots-brief).", "",
        "Regenerate with `capture-ios.sh`, `capture-iphone-extra.sh`, `capture-ipad.sh`, `capture-mac.sh` and `capture-duo.sh` (the Duo poses are set by hand "
        "in Device Hub), then `prepare-handoff.py`. Capture between 08:00 and midnight: Night Planning behaves differently in the small hours.", "",
    ]
    total = 0
    for folder in ["iphone-6.9", "iphone-6.9-dark", "ipad-13-landscape", "mac", "iphone-duo"]:
        path = os.path.join(root, folder)
        if not os.path.isdir(path):
            continue
        title, canvas, where = NOTES[folder]
        lines += [f"## {title}", f"Canvas to make: {canvas}. {where}", ""]
        for dirpath, _dirs, files in sorted(os.walk(path)):
            files = sorted(f for f in files if f.endswith(".png"))
            if not files:
                continue
            if folder == "iphone-duo":
                pose = os.path.basename(dirpath)
                lines += [f"### {pose}: {DUO_POSES.get(pose, '')}", ""]
            lines += ["| File | Pixels | What it shows |", "|---|---|---|"]
            for name in files:
                file_path = os.path.join(dirpath, name)
                image = Image.open(file_path)
                total += os.path.getsize(file_path)
                shows = SHOWS.get(os.path.splitext(name)[0], "")
                lines.append(f"| `{os.path.relpath(file_path, root)}` | {image.width} × {image.height} | {shows} |")
            lines.append("")
    lines.append(f"Total: {total / 1e6:.1f} MB.")
    with open(os.path.join(root, "README.md"), "w") as out:
        out.write("\n".join(lines) + "\n")
    print("wrote design-handoff/README.md")


if __name__ == "__main__":
    main()
    write_readme()
