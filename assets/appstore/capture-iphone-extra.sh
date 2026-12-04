#!/bin/sh
# Captures the raw iPhone pictures that need a tap or a scroll (#362): a UI test (the iPhone one) taps and scrolls to reach the screens and attaches a picture of each screen, which this
# exports to assets/appstore/raw/iphone/ (not committed: build.py makes the final images from them).
#
#   assets/appstore/capture-iphone-extra.sh
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
UDID="${IPHONE_UDID:-59602FFB-69B4-418F-838F-081126245D1A}"    # iPhone 18 Pro Max (6.9")
RESULT="${TMPDIR:-/tmp}/jamaal-store-shots.xcresult"
rm -rf "$RESULT"; mkdir -p "$HERE/raw/iphone"      # adds to what capture-ios.sh made; does not clear it

xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl ui "$UDID" appearance light
TEST_RUNNER_JAMAAL_STORE_SHOTS=1 xcodebuild test -project "$ROOT/Jamaal/Jamaal.xcodeproj" -scheme Jamaal \
  -destination "id=$UDID" -parallel-testing-enabled NO -resultBundlePath "$RESULT" \
  -only-testing:JamaalUITests/StoreShotsUITests/testTheIPhoneScreensThatNeedATap > /dev/null

EXPORT="$(mktemp -d)"
xcrun xcresulttool export attachments --path "$RESULT" --output-path "$EXPORT" > /dev/null
python3 - "$EXPORT" "$HERE/raw/iphone" <<'PY'
import json, os, shutil, sys
export, out = sys.argv[1:3]
for test in json.load(open(os.path.join(export, "manifest.json"))):
    for a in test.get("attachments", []):
        name = a["suggestedHumanReadableName"]
        if a["exportedFileName"].endswith(".png") and "_0_" in name:
            target = os.path.join(out, name.split("_0_")[0] + ".png")
            shutil.copy(os.path.join(export, a["exportedFileName"]), target)
            print("captured", name.split("_0_")[0])
PY
