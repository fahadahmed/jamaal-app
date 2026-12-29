#!/usr/bin/env python3
"""Cuts a screen recording of the whole Mac screen into the Mac's App Store app preview (#462): cropped to the app's window, 1920 x 1080,
30 fps, H.264, a silent audio track, 15 to 30 seconds.

    python3 assets/appstore/build-mac-preview.py <recording.mov> <window.json> <out-prefix>

<window.json> is what MacPreviewUITests attached: the screen's size and the window's frame, in points. The recording is in pixels, so the
scale is the recording's width over the screen's. The app's run is found as in build-clip.py, by where the cropped picture stops matching the
first frame (the desktop before the app opens, and after it closes). The window may be a little taller than 16:9 (the title bar); the top is trimmed.
"""
import importlib.util
import json
import os
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("build_clip", os.path.join(HERE, "build-clip.py"))
clip = importlib.util.module_from_spec(spec)
spec.loader.exec_module(clip)


def probe_width(video):
    out = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width", "-of", "default=nw=1:nk=1", video],
                         capture_output=True, text=True, check=True).stdout
    return int(out.strip())


def main():
    video, window_json, prefix = sys.argv[1:4]
    window = json.load(open(window_json))
    scale = probe_width(video) / window["screenWidth"]
    w, h = window["width"] * scale, window["height"] * scale
    x, y = window["x"] * scale, window["y"] * scale
    crop_h = w * 9 / 16
    y += max(0.0, h - crop_h)                                  # trim the title bar off the top if the window is taller than 16:9
    crop = f"crop={int(w) // 2 * 2}:{int(min(h, crop_h)) // 2 * 2}:{int(x)}:{int(y)}"
    work = tempfile.mkdtemp()
    cropped = os.path.join(work, "cropped.mp4")
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", video, "-vf", f"{crop},fps=30", "-an", "-c:v", "libx264", "-crf", "12", cropped], check=True)
    start, length = clip.app_run(cropped, max_length=45.0)
    head, tail = float(os.environ.get("PREVIEW_HEAD", 0.5)), float(os.environ.get("PREVIEW_TAIL", 0.5))
    start, length = start + head, length - head - tail
    speed = 1.0
    if length > 29.0:
        speed = max(1 / 1.25, 29.0 / length)                   # sped up, at most 1.25x
    elif length < 16.0:
        speed = 16.0 / length                                  # slowed down to reach the 15 s minimum
    out_length = min(length * speed, 29.5)
    print(f"the app runs from {start:.1f}s for {length:.1f}s; x{speed:.2f} gives {out_length:.1f}s")
    out = f"{prefix}-1920x1080.mp4"
    graph = f"[0:v]trim=start={start}:duration={length},setpts=(PTS-STARTPTS)*{speed},scale=1920:1080:flags=lanczos,fps=30,format=yuv420p[v]"
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", cropped, "-f", "lavfi", "-i", "anullsrc=channel_layout=stereo:sample_rate=44100",
                    "-filter_complex", graph, "-map", "[v]", "-map", "1:a", "-t", f"{out_length:.2f}", "-c:v", "libx264", "-crf", "17", "-preset", "medium",
                    "-c:a", "aac", "-b:a", "128k", "-movflags", "+faststart", out], check=True)
    print("made", out)


if __name__ == "__main__":
    main()
