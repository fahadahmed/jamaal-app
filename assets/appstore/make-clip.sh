#!/bin/sh
# Records a real screen recording of the app (a UI test drives it) and cuts it into a vertical 1080 x 1920 clip for Reels, TikTok and
# Shorts (#440). No camera: the app is the video.
#
#   assets/appstore/make-clip.sh <today|night|anchors> <light|dark> "<headline>" [path to Jamaal.app built for the iOS Simulator]
#
# The raw recording goes to assets/appstore/raw/clips/, the finished clip to assets/appstore/social/. Needs ffmpeg and Pillow.
set -eu
CLIP="${1:?clip name: today, night or anchors}"
THEME="${2:?light or dark}"
HEADLINE="${3:?a headline}"
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
UDID="${IPHONE_UDID:-59602FFB-69B4-418F-838F-081126245D1A}"      # iPhone 18 Pro Max (6.9")
APP="${4:-}"
RAW="$HERE/raw/clips"; OUT="$HERE/social"
mkdir -p "$RAW" "$OUT"
VIDEO="$RAW/$CLIP-$THEME.mp4"; rm -f "$VIDEO"

xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl ui "$UDID" appearance "$THEME"
[ -n "$APP" ] && xcrun simctl install "$UDID" "$APP"
# A status bar the same every time, and none of the clutter (the clip crops the top anyway).
xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4 2>/dev/null || true

# Build first, outside the recording, so the recording is the app and not a long wait for Xcode.
TEST_RUNNER_JAMAAL_SOCIAL_CLIPS=1 xcodebuild build-for-testing -project "$ROOT/Jamaal/Jamaal.xcodeproj" -scheme Jamaal \
  -destination "id=$UDID" -only-testing:JamaalUITests/SocialClipsUITests > /dev/null
xcrun simctl io "$UDID" recordVideo --codec h264 --force "$VIDEO" > /dev/null 2>&1 &
REC=$!
sleep 2
case "$CLIP" in today) TEST="testToday" ;; anchors) TEST="testAnchors" ;; night) TEST="testNightPlanning"; export CLIP_SKIP=3.5 ;;   # Today shows, then an empty day, before the planning sheet is filled in
   *) echo "unknown clip: $CLIP"; exit 1 ;; esac
TEST_RUNNER_JAMAAL_SOCIAL_CLIPS=1 TEST_RUNNER_JAMAAL_THEME="$THEME" xcodebuild test-without-building -project "$ROOT/Jamaal/Jamaal.xcodeproj" -scheme Jamaal \
  -destination "id=$UDID" -parallel-testing-enabled NO -only-testing:JamaalUITests/SocialClipsUITests/$TEST > /dev/null || echo "the test run reported a problem"
sleep 1
kill -INT "$REC" 2>/dev/null || true; wait "$REC" 2>/dev/null || true
xcrun simctl status_bar "$UDID" clear 2>/dev/null || true

${CLIP_PYTHON:-python3} "$HERE/build-clip.py" "$VIDEO" "$THEME" "$HEADLINE" "$OUT/$CLIP-$THEME.mp4"
