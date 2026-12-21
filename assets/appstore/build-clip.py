#!/usr/bin/env python3
"""Cuts a real screen recording of the app into a vertical 1080 x 1920 clip (#440).

    python3 assets/appstore/build-clip.py <recording.mp4> <light|dark> "<headline>" <out.mp4>

The recording is of the simulator (1320 px wide); its status bar is cropped off, the screen is set in rounded corners on a flat brand ground
with the headline above it in Fraunces, and the result is an H.264 MP4 for Instagram Reels, TikTok and YouTube Shorts. The ground follows the
app's appearance: paper for light, deep blue for dark. Needs ffmpeg and Pillow. The fonts are ThreadsKit's (SIL Open Font License).
"""
import glob
import os
import subprocess
import sys
import tempfile

from PIL import Image, ImageDraw, ImageFont

W, H = 1080, 1920
STATUS = 200          # status bar height in recording pixels (the same as the pictures' status bar)
SCREEN_W = 780        # the screen's width on the canvas
TOP = 330             # where the screen starts, below the headline
SPEED = float(os.environ.get("CLIP_SPEED", "1.4"))   # a calm run, a little faster, so it fits a Reel
# (ground, headline colour): the soft mint for light, so the paper-coloured screen stands out from it; the deep blue for dark.
GROUNDS = {"light": ((207, 230, 220), (10, 58, 83)), "dark": ((12, 71, 103), (231, 241, 244))}


def fonts_dir():
    for pattern in (os.path.expanduser("~/Library/Developer/Xcode/DerivedData/Jamaal-*/SourcePackages/checkouts/threads-kit/Sources/ThreadsTokens/Resources/Fonts"),
                    os.path.expandvars("$CLAUDE_JOB_DIR/tmp/dd-shots/SourcePackages/checkouts/threads-kit/Sources/ThreadsTokens/Resources/Fonts")):
        found = glob.glob(pattern)
        if found:
            return found[0]
    sys.exit("ThreadsKit's fonts weren't found: build the app in Xcode once so its packages are checked out.")


def probe(path):
    out = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height", "-of", "csv=p=0", path],
                         capture_output=True, text=True, check=True).stdout.strip()
    width, height = (int(v) for v in out.split(","))
    return width, height


def app_run(video, max_length=32):
    """(start, length) in seconds of the part of the recording where the app is on screen. The recording begins on the Home Screen and
    ends back on it; the app's run is whatever differs from that first frame. One frame in two is enough."""
    work = tempfile.mkdtemp()
    subprocess.run(["ffmpeg", "-loglevel", "error", "-i", video, "-vf", "fps=2,scale=24:48", os.path.join(work, "f%04d.png")], check=True)
    frames = sorted(glob.glob(os.path.join(work, "f*.png")))
    base = Image.open(frames[0]).convert("L")
    def diff(path):
        im = Image.open(path).convert("L")
        return sum(abs(a - b) for a, b in zip(base.getdata(), im.getdata())) / (24 * 48)
    away = [i for i, f in enumerate(frames) if diff(f) > 25]
    if not away:
        return 0.0, max_length
    skip = float(os.environ.get("CLIP_SKIP", "0"))         # extra seconds, for a clip whose first screen is not the one to start on
    start = away[0] / 2 + 5.0 + skip                      # past the white launch screen
    end = away[-1] / 2                                   # the last moment the app is up
    return start, min(max(end - start, 5.0), max_length)


def main():
    video, theme, headline, out = sys.argv[1:5]
    ground, ink = GROUNDS[theme]
    width, height = probe(video)
    scale = width / 1320                                   # recordings are 1320 wide on this simulator; scale if not
    crop_top = round(STATUS * scale)
    screen_h = round(SCREEN_W * (height - crop_top) / width)
    fonts = fonts_dir()
    display = ImageFont.truetype(os.path.join(fonts, "FrauncesDisplay-Regular.ttf"), 96)
    italic = ImageFont.truetype(os.path.join(fonts, "FrauncesDisplay-Italic.ttf"), 96)

    work = tempfile.mkdtemp()
    background = Image.new("RGB", (W, H), ground)
    draw = ImageDraw.Draw(background)
    # "One list. *Just today.*": text between asterisks is the italic accent, each on its own line.
    lines = headline.split("|")
    y = 90
    for line in lines:
        accent = line.startswith("*") and line.endswith("*")
        draw.text((90, y), line.strip("*"), font=italic if accent else display, fill=ink)
        y += 112
    background.save(os.path.join(work, "bg.png"))
    mask = Image.new("L", (SCREEN_W, screen_h), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, SCREEN_W - 1, screen_h - 1), radius=54, fill=255)
    mask.save(os.path.join(work, "mask.png"))

    x = (W - SCREEN_W) // 2
    start, length = app_run(video)
    print(f"the app runs from {start:.1f}s for {length:.1f}s")
    graph = (f"[1:v]trim=start={start}:duration={length},setpts=(PTS-STARTPTS)/{SPEED},crop={width}:{height - crop_top}:0:{crop_top},scale={SCREEN_W}:{screen_h},format=rgba[s];"
             f"[2:v]format=gray[m];[s][m]alphamerge[r];[0:v][r]overlay={x}:{TOP}:shortest=1,format=yuv420p[v]")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-loop", "1", "-t", str(length / SPEED), "-i", os.path.join(work, "bg.png"), "-i", video,
                    "-loop", "1", "-t", str(length / SPEED), "-i", os.path.join(work, "mask.png"), "-filter_complex", graph, "-map", "[v]", "-r", "30",
                    "-c:v", "libx264", "-crf", "18", "-preset", "medium", "-movflags", "+faststart", "-an", out], check=True)
    print("made", out)


if __name__ == "__main__":
    main()
