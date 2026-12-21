#!/usr/bin/env python3
"""Store-ready pictures straight from the handoff, with no composing (#430): the real screens at the exact sizes App Store Connect asks for.

    python3 assets/appstore/store-ready.py

A fallback so the first submission is never held up by the designed slides: Apple accepts plain screenshots of the app, and the designed
ones can replace these later without a new build (the screenshots are metadata). Reads assets/appstore/design-handoff/, writes
assets/appstore/store-ready/<device>/ in the upload order. iPhone 1320 x 2868 and iPad 2752 x 2064 are already the right size, so they are
copied; a Mac window (2048 x 1250) is set on a 2880 x 1800 canvas, in the page colour with a soft shadow. Needs Pillow.
"""
import os
import re
import shutil

from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
HANDOFF = os.path.join(HERE, "design-handoff")
OUT = os.path.join(HERE, "store-ready")
PAPER = (239, 244, 240)

# Upload order. The first three iPhone pictures are what shows in search: Today, Night Planning, Habits; the task list comes fourth.
ORDER = {
    "iphone-6.9": ["01-today", "02-night-planning-build", "03-habits", "01c-today-tasks", "04-anchors", "07-coming-up", "06-focus", "05-wellbeing", "08-day-review"],
    "ipad-13-landscape": ["01-today-task-open", "02-night-planning-build", "03-habits-open", "04-anchors-open", "06-focus", "05-wellbeing"],
    "mac": ["01-today-task-open", "02-night-planning-build", "03-habits-open", "04-anchors-open", "06-focus", "05-wellbeing"],
}
SIZES = {"iphone-6.9": (1320, 2868), "ipad-13-landscape": (2752, 2064), "mac": (2880, 1800)}


def on_mac_canvas(window):
    canvas = Image.new("RGB", SIZES["mac"], PAPER)
    scale = min((SIZES["mac"][0] - 300) / window.width, (SIZES["mac"][1] - 240) / window.height)
    piece = window.resize((round(window.width * scale), round(window.height * scale)), Image.LANCZOS).convert("RGBA")
    mask = Image.new("L", piece.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, piece.width - 1, piece.height - 1), radius=26, fill=255)
    piece.putalpha(mask)
    x, y = (canvas.width - piece.width) // 2, (canvas.height - piece.height) // 2
    shadow = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle((x, y + 18, x + piece.width, y + piece.height + 18), radius=26, fill=(10, 58, 83, 70))
    canvas.paste(shadow.filter(ImageFilter.GaussianBlur(28)), (0, 0), shadow.filter(ImageFilter.GaussianBlur(28)))
    canvas.paste(piece, (x, y), piece)
    return canvas


# The iPhone Duo (the foldable): its displays at the sizes the system draws them, no resizing. Whether App Store Connect takes them, and in
# which size, is for its upload page to say; copied as they are, by pose, in order.
DUO = {
    "outer": ["1-today", "2-habits", "3-anchors", "4-focus", "5-wellbeing"],
    "inner-landscape": ["1-today-open", "2-night-build", "3-habits-open", "4-anchors-open", "5-wellbeing"],
    "half-open": ["1-today-open", "2-habits-open"],
    "tabletop": ["1-focus"],
}


def duo():
    for pose, names in DUO.items():
        out = os.path.join(OUT, "iphone-duo", pose)
        os.makedirs(out, exist_ok=True)
        for number, name in enumerate(names, 1):
            src = os.path.join(HANDOFF, "iphone-duo", pose, name + ".png")
            if not os.path.exists(src):
                print("missing", pose, name); continue
            image = Image.open(src).convert("RGB")
            label = re.sub(r"^\d+-", "", name)
            image.save(os.path.join(out, f"{number:02d}-{label}.png"), optimize=True)
            print("iphone-duo", pose, f"{number:02d}-{label}", image.size)


def main():
    shutil.rmtree(OUT, ignore_errors=True)
    for folder, names in ORDER.items():
        out = os.path.join(OUT, folder)
        os.makedirs(out, exist_ok=True)
        number = 0
        for name in names:
            src = os.path.join(HANDOFF, folder, name + ".png")
            if not os.path.exists(src):
                print("missing", folder, name); continue
            image = Image.open(src).convert("RGB")
            if folder == "mac":
                image = on_mac_canvas(image)
            if image.size != SIZES[folder]:
                raise SystemExit(f"{folder}/{name} is {image.size}, not {SIZES[folder]}")
            number += 1
            label = re.sub(r"^\d+[a-z]?-", "", name)
            image.save(os.path.join(out, f"{number:02d}-{label}.png"), optimize=True)
            print(folder, f"{number:02d}-{label}", image.size)
    duo()


if __name__ == "__main__":
    main()
