#!/bin/sh
# The Mac's App Store app preview (#462): a Mac UI test drives the app, and you screen-record the whole screen while it runs (the build tooling
# can't record the desktop). It drives the real desktop: keep your hands off the mouse and keyboard until it is done.
#
#   1. Close other windows and notifications. Do Not Disturb on. Menu bar and Dock may show; only the app's window is used.
#   2. assets/appstore/make-mac-preview.sh          (it asks you to start the recording, runs the test, then asks you to stop it)
#   3. assets/appstore/make-mac-preview.sh cut <recording.mov>     (cuts it to the window, 1920 x 1080, into assets/appstore/social/)
#
# Start the recording with Shift-Command-5, "Record Entire Screen", and stop it from the menu bar; the file lands on the Desktop.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
if [ "${1:-}" = cut ]; then
  exec ${PREVIEW_PYTHON:-python3} "$HERE/build-mac-preview.py" "${2:?the screen recording, a .mov}" "$HERE/raw/mac-preview-window.json" "$HERE/social/preview-mac"
fi
RESULT="${TMPDIR:-/tmp}/jamaal-mac-preview.xcresult"
rm -rf "$RESULT"; mkdir -p "$HERE/raw"
echo "Building the Mac test first (no recording yet)..."
TEST_RUNNER_JAMAAL_MAC_PREVIEW=1 xcodebuild build-for-testing -project "$ROOT/Jamaal/Jamaal.xcodeproj" -scheme JamaalMac -destination 'platform=macOS' \
  -only-testing:JamaalMacUITests/MacPreviewUITests > /dev/null
echo "Start the screen recording now (Shift-Command-5, Record Entire Screen), wait for it to begin, then press Return here."
read -r _
echo "Running: keep your hands off the mouse and keyboard (about 35 seconds)..."
TEST_RUNNER_JAMAAL_MAC_PREVIEW=1 xcodebuild test-without-building -project "$ROOT/Jamaal/Jamaal.xcodeproj" -scheme JamaalMac -destination 'platform=macOS' \
  -resultBundlePath "$RESULT" -only-testing:JamaalMacUITests/MacPreviewUITests > "${TMPDIR:-/tmp}/make-mac-preview.log" || echo "the test run reported a problem"
echo "Done: stop the screen recording now."
EXPORT="$(mktemp -d)"
xcrun xcresulttool export attachments --path "$RESULT" --output-path "$EXPORT" > /dev/null
python3 - "$EXPORT" "$HERE/raw/mac-preview-window.json" <<'PY'
import json, os, shutil, sys
export, out = sys.argv[1:3]
for test in json.load(open(os.path.join(export, "manifest.json"))):
    for a in test.get("attachments", []):
        if a["suggestedHumanReadableName"].startswith("window"):
            shutil.copy(os.path.join(export, a["exportedFileName"]), out); print("saved the window frame:", open(out).read())
PY
echo "Then: assets/appstore/make-mac-preview.sh cut ~/Desktop/<your recording>.mov"
