#!/bin/bash
set -euo pipefail
xcodebuild -version
xcrun --sdk iphoneos --show-sdk-version
plutil -lint App/PrivacyInfo.xcprivacy
device=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
devices = json.load(sys.stdin)["devices"]
def version(key):
    return tuple(map(int,key.split("iOS-")[-1].split("-")))
for runtime in sorted((k for k in devices if ".iOS-" in k), key=version, reverse=True):
    phones = [d for d in devices[runtime] if d["name"].startswith("iPhone")]
    if phones:
        print(phones[0]["udid"])
        break
else:
    sys.exit("No available iPhone simulator")
')
xcodebuild -quiet -project AnomalyAI.xcodeproj -scheme AnomalyAI -configuration Debug \
    -destination "platform=iOS Simulator,id=$device" -parallel-testing-enabled NO \
    -resultBundlePath "$RUNNER_TEMP/Match.xcresult" test
xcrun xcresulttool get test-results summary --path "$RUNNER_TEMP/Match.xcresult" | python3 -c '
import sys,json
r=json.load(sys.stdin)
print(r["result"], "passed:", r["passedTests"], "failed:", r["failedTests"])
if r["failedTests"] or r["passedTests"] < 13: sys.exit("Incomplete test suite")
'
