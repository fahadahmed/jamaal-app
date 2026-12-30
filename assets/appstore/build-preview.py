#!/usr/bin/env python3
"""Cuts a screen recording of the app into an App Store app preview (#462): full screen, no frame or headline, 30 fps, H.264, a silent audio track.

    python3 assets/appstore/build-preview.py <recording.mp4> <out-prefix>

Writes <out-prefix>-886x1920.mp4 (iPhone 6.9") and <out-prefix>-1080x1920.mp4 (the other iPhone sizes); PREVIEW_SIZES=1600x1200,1200x900 makes the iPad's. An app preview must be 15 to 30
seconds: a shorter run is slowed down to 16 s, a longer one is sped up (at most 1.25x) and cut to 29.5 s. PREVIEW_HEAD and PREVIEW_TAIL trim the start and the end. The recording's start and end are found as in build-clip.py (the
app on screen, between the Home Screen before and after). Needs ffmpeg and Pillow. Check the accepted sizes on App Store Connect's upload page.
"""
import importlib.util
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
spec = importlib.util.spec_from_file_location("build_clip", os.path.join(HERE, "build-clip.py"))
clip = importlib.util.module_from_spec(spec)
spec.loader.exec_module(clip)

MIN_LENGTH, MAX_LENGTH, TARGET_MIN = 15.0, 30.0, 16.0


def main():
    video, prefix = sys.argv[1:3]
    start, length = clip.app_run(video, max_length=40.0)
    head, tail = float(os.environ.get("PREVIEW_HEAD", 0)), float(os.environ.get("PREVIEW_TAIL", 0.5))   # seconds cut off the start and the end
    start, length = start + head, length - head - tail
    slow = max(1.0, TARGET_MIN / length)                      # a short run is slowed down so the preview is long enough
    if length > 29.0:                                         # a long one is sped up (at most 1.25x), and what is left over is cut
        slow = max(1 / 1.25, 29.0 / length)
    out_length = min(length * slow, 29.5)                     # never over the 30 s the App Store allows
    print(f"the app runs from {start:.1f}s for {length:.1f}s; slowed {slow:.2f}x to {out_length:.1f}s")
    for size in os.environ.get("PREVIEW_SIZES", "886x1920,1080x1920").split(","):
        width, height = (int(n) for n in size.split("x"))
        out = f"{prefix}-{width}x{height}.mp4"
        graph = f"[0:v]trim=start={start}:duration={length},setpts=(PTS-STARTPTS)*{slow},scale={width}:{height}:flags=lanczos,fps=30,format=yuv420p[v]"
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", video, "-f", "lavfi", "-i", "anullsrc=channel_layout=stereo:sample_rate=44100",
                        "-filter_complex", graph, "-map", "[v]", "-map", "1:a", "-t", f"{out_length:.2f}", "-c:v", "libx264", "-crf", "17", "-preset", "medium",
                        "-c:a", "aac", "-b:a", "128k", "-movflags", "+faststart", out], check=True)
        print("made", out)


if __name__ == "__main__":
    main()
