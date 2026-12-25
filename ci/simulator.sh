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
test_status=0
xcodebuild -quiet -project AnomalyAI.xcodeproj -scheme AnomalyAI -configuration Debug \
    -destination "platform=iOS Simulator,id=$device" -parallel-testing-enabled NO \
    -only-testing:AnomalyAITests/ArenaTests/testSnapshots -resultBundlePath "$RUNNER_TEMP/Match.xcresult" test || test_status=$?
for name in light dark; do
    echo "BEGIN-$name"; base64 -b 1000 -i "/tmp/anomaly-$name.jpg"; echo "END-$name"
done
exit "$test_status"
