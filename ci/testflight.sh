#!/bin/bash
set -euo pipefail
umask 077
[[ "$GITHUB_EVENT_NAME" == workflow_dispatch && "$GITHUB_REF" == refs/heads/main ]]
: "${ASC_KEY_ID:?}" "${ASC_ISSUER_ID:?}" "${ASC_KEY_BASE64:?}" "${DIST_P12_BASE64:?}" "${DIST_P12_PASSWORD:?}" "${PROFILE_BASE64:?}"
work=$(mktemp -d "$RUNNER_TEMP/pulse.XXXXXXXX")
chain="$work/distribution.keychain-db"
profile=""
cleanup() {
    security delete-keychain "$chain" >/dev/null 2>&1 || true
    if [[ -n "$profile" ]]; then rm -f "$profile"; fi
    rm -rf "$work"
}
trap cleanup EXIT
printf '%s' "$ASC_KEY_BASE64" | base64 -D > "$work/key.p8"
printf '%s' "$DIST_P12_BASE64" | base64 -D > "$work/dist.p12"
printf '%s' "$PROFILE_BASE64" | base64 -D > "$work/app.mobileprovision"
security cms -D -i "$work/app.mobileprovision" > "$work/profile.plist"
uuid=$(/usr/libexec/PlistBuddy -c 'Print :UUID' "$work/profile.plist")
team=$(/usr/libexec/PlistBuddy -c 'Print :TeamIdentifier:0' "$work/profile.plist")
app=$(/usr/libexec/PlistBuddy -c 'Print :Entitlements:application-identifier' "$work/profile.plist")
bundle=com.cjaratech.anomalyai
[[ "$uuid" =~ ^[A-Fa-f0-9-]{36}$ && "$team" =~ ^[A-Z0-9]{10}$ && "$app" == "$team.$bundle" ]]
echo "::add-mask::$team"
echo "::add-mask::$uuid"
profiles="$HOME/Library/Developer/Xcode/UserData/Provisioning Profiles"
mkdir -p "$profiles"
[[ ! -e "$profiles/$uuid.mobileprovision" ]]
profile="$profiles/$uuid.mobileprovision"
cp "$work/app.mobileprovision" "$profile"
password=$(openssl rand -hex 24)
security create-keychain -p "$password" "$chain"
security set-keychain-settings -lut 1800 "$chain"
security unlock-keychain -p "$password" "$chain"
security import "$work/dist.p12" -P "$DIST_P12_PASSWORD" -k "$chain" -T /usr/bin/codesign -T /usr/bin/security >/dev/null
security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$password" "$chain" >/dev/null
security list-keychains -d user -s "$chain" "$HOME/Library/Keychains/login.keychain-db"
unset DIST_P12_PASSWORD DIST_P12_BASE64 ASC_KEY_BASE64 PROFILE_BASE64 password
# Keep signing identity, profile details and distribution logs off the public console.
if ! xcodebuild -project AnomalyAI.xcodeproj -scheme AnomalyAI -configuration Release \
    -destination 'generic/platform=iOS' -archivePath "$work/Game.xcarchive" \
    CURRENT_PROJECT_VERSION="$GITHUB_RUN_NUMBER.$GITHUB_RUN_ATTEMPT" DEVELOPMENT_TEAM="$team" \
    CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY="Apple Distribution" PROVISIONING_PROFILE_SPECIFIER="$uuid" \
    archive > "$work/archive.log" 2>&1; then
    echo "::error::Archive failed. Verify distribution identity, profile and bundle ID."
    exit 1
fi
cat > "$work/export.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>method</key><string>app-store-connect</string>
<key>destination</key><string>upload</string>
<key>teamID</key><string>$team</string>
<key>signingStyle</key><string>manual</string>
<key>signingCertificate</key><string>Apple Distribution</string>
<key>provisioningProfiles</key><dict><key>$bundle</key><string>$uuid</string></dict>
<key>manageAppVersionAndBuildNumber</key><false/>
<key>uploadSymbols</key><false/>
</dict></plist>
PLIST
if ! xcodebuild -exportArchive -archivePath "$work/Game.xcarchive" -exportPath "$work/export" \
    -exportOptionsPlist "$work/export.plist" -authenticationKeyPath "$work/key.p8" \
    -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID" \
    > "$work/distribute.log" 2>&1; then
    echo "::error::Upload failed. Check App Store Connect app record, key, version and agreements."
    exit 1
fi
echo "Xcode upload succeeded for build $GITHUB_RUN_NUMBER.$GITHUB_RUN_ATTEMPT. Check Apple processing and tester availability separately."
