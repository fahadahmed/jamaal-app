#!/bin/sh
# Records a real run of the app (a UI test drives it) and cuts it into App Store app previews (#462).
#
#   assets/appstore/make-preview.sh <today|habits|ipad-today|ipad-habits>
#
# The recording goes to assets/appstore/raw/clips/, the previews to assets/appstore/social/ (git-ignored). Light appearance, a fixed status bar
# (9:41, full battery). Needs ffmpeg and Pillow (set PREVIEW_PYTHON to a Python that has it).
set -eu
CLIP="${1:?today, habits, ipad-today or ipad-habits}"
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
UDID="${IPHONE_UDID:-59602FFB-69B4-418F-838F-081126245D1A}"      # iPhone 18 Pro Max (6.9")
case "$CLIP" in
  ipad-today)  UDID="${IPAD_UDID:-3C1C0B76-8FD7-4E08-B2A7-E1EF97BDBCC8}"; TEST=testPreviewIPadToday;  export PREVIEW_SIZES="1600x1200,1200x900" ;;   # iPad Pro 13-inch
  ipad-habits) UDID="${IPAD_UDID:-3C1C0B76-8FD7-4E08-B2A7-E1EF97BDBCC8}"; TEST=testPreviewIPadHabits; export PREVIEW_SIZES="1600x1200,1200x900" ;;
esac
case "$CLIP" in ipad-*) ;; today) TEST=testPreviewToday ;; habits) TEST=testPreviewHabits; export PREVIEW_HEAD="${PREVIEW_HEAD:-3.8}" PREVIEW_TAIL="${PREVIEW_TAIL:-1.5}" ;; *) echo "unknown preview: $CLIP"; exit 1 ;; esac
RAW="$HERE/raw/clips"; OUT="$HERE/social"; mkdir -p "$RAW" "$OUT"
VIDEO="$RAW/preview-$CLIP.mp4"; rm -f "$VIDEO"

xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl ui "$UDID" appearance light
xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4 2>/dev/null || true
TEST_RUNNER_JAMAAL_SOCIAL_CLIPS=1 TEST_RUNNER_JAMAAL_THEME=light xcodebuild build-for-testing -project "$ROOT/Jamaal/Jamaal.xcodeproj" -scheme Jamaal \
  -destination "id=$UDID" -only-testing:JamaalUITests/SocialClipsUITests > /dev/null
case "$CLIP" in ipad-*)      # turn the iPad to landscape first: a recording keeps the orientation it starts in
  TEST_RUNNER_JAMAAL_SOCIAL_CLIPS=1 xcodebuild test-without-building -project "$ROOT/Jamaal/Jamaal.xcodeproj" -scheme Jamaal -destination "id=$UDID" \
    -parallel-testing-enabled NO -only-testing:JamaalUITests/SocialClipsUITests/testRotateIPadToLandscape > /dev/null || true ;;
esac
xcrun simctl io "$UDID" recordVideo --codec h264 --force "$VIDEO" > /dev/null 2>&1 &
REC=$!
sleep 2
TEST_RUNNER_JAMAAL_SOCIAL_CLIPS=1 TEST_RUNNER_JAMAAL_THEME=light xcodebuild test-without-building -project "$ROOT/Jamaal/Jamaal.xcodeproj" -scheme Jamaal \
  -destination "id=$UDID" -parallel-testing-enabled NO -only-testing:JamaalUITests/SocialClipsUITests/$TEST > "${TMPDIR:-/tmp}/make-preview-test.log" || echo "the test run reported a problem"
grep -q "skipped" "${TMPDIR:-/tmp}/make-preview-test.log" && { echo "the test was SKIPPED, so the recording is only the Home Screen"; exit 1; }
sleep 1
kill -INT "$REC" 2>/dev/null || true; wait "$REC" 2>/dev/null || true
xcrun simctl status_bar "$UDID" clear 2>/dev/null || true
CLIP_SKIP="${CLIP_SKIP:-1.5}" ${PREVIEW_PYTHON:-python3} "$HERE/build-preview.py" "$VIDEO" "$OUT/preview-$CLIP"
