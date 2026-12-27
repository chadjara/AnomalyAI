#!/bin/bash
set -euo pipefail
umask 077
[[ "$GITHUB_EVENT_NAME" == push && "$GITHUB_REF" == refs/heads/verification/anomaly-signed-binary-20261227 && "$GITHUB_REPOSITORY" == chadjara/AnomalyAI ]]
source_commit=8b8e3580a492ab04d7f8bc4eb63b5d5bfd67f7a6
[[ "$(git rev-parse HEAD^)" == "$source_commit" ]]
git diff --quiet "$source_commit" HEAD -- . ':!.github/workflows/verify-signed-binary.yml' ':!ci/verify-signed.sh'
echo "Exact application source: $source_commit"
if [[ -z "$DIST_P12_BASE64" || -z "$DIST_P12_PASSWORD" || -z "$PROFILE_BASE64" ]]; then
  echo "::error::Existing distribution credentials unavailable to this verification branch. No settings changed."
  exit 1
fi
work=$(mktemp -d "$RUNNER_TEMP/anomaly-verify.XXXXXXXX")
chain="$work/distribution.keychain-db"
profile=""
cleanup() {
  security delete-keychain "$chain" >/dev/null 2>&1 || true
  if [[ -n "$profile" ]]; then rm -f "$profile"; fi
  rm -rf "$work"
}
trap cleanup EXIT
printf '%s' "$DIST_P12_BASE64" | base64 -D > "$work/dist.p12"
printf '%s' "$PROFILE_BASE64" | base64 -D > "$work/app.mobileprovision"
security cms -D -i "$work/app.mobileprovision" > "$work/profile.plist" 2>"$work/profile.log"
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
security create-keychain -p "$password" "$chain" > "$work/keychain.log" 2>&1
security set-keychain-settings -lut 1800 "$chain" >> "$work/keychain.log" 2>&1
security unlock-keychain -p "$password" "$chain" >> "$work/keychain.log" 2>&1
security import "$work/dist.p12" -P "$DIST_P12_PASSWORD" -k "$chain" -T /usr/bin/codesign -T /usr/bin/security >> "$work/keychain.log" 2>&1
security set-key-partition-list -S apple-tool:,apple:,codesign: -s -k "$password" "$chain" >> "$work/keychain.log" 2>&1
security list-keychains -d user -s "$chain" "$HOME/Library/Keychains/login.keychain-db"
unset DIST_P12_PASSWORD DIST_P12_BASE64 PROFILE_BASE64 password
rm -f "$work/dist.p12"
# This build is local-only, with the same source/version as 13.1; no App Store Connect authentication.
if ! xcodebuild -project AnomalyAI.xcodeproj -scheme AnomalyAI -configuration Release \
    -destination 'generic/platform=iOS' -archivePath "$work/Game.xcarchive" \
    CURRENT_PROJECT_VERSION=13.1 DEVELOPMENT_TEAM="$team" \
    CODE_SIGN_STYLE=Manual CODE_SIGN_IDENTITY="Apple Distribution" PROVISIONING_PROFILE_SPECIFIER="$uuid" \
    archive > "$work/archive.log" 2>&1; then
    echo "::error::Local archive/signing failed (private build log retained only until cleanup)."
    exit 1
fi
verify_app() {
  local signed="$1" label="$2" d="$work/check-$2"
  mkdir "$d"
  if ! codesign --verify --deep --strict --verbose=2 "$signed" > "$d/verify.log" 2>&1; then
    echo "::error::$label strict/deep signature check failed."
    return 1
  fi
  if ! codesign --verify -R "identifier \"$bundle\" and anchor apple generic and certificate leaf[subject.OU] = \"$team\"" "$signed" > "$d/requirement.log" 2>&1; then
    echo "::error::$label Apple anchor/team/identifier requirement failed."
    return 1
  fi
  codesign -dvvv "$signed" > "$d/identity.log" 2>&1
  grep -Fqx "TeamIdentifier=$team" "$d/identity.log"
  grep -q '^Authority=Apple Distribution:' "$d/identity.log"
  codesign -d --entitlements "$d/entitlements.plist" "$signed" > "$d/entitlements.log" 2>&1
  codesign -d --extract-certificates="$d/cert" "$signed" > "$d/certs.log" 2>&1
  # Validate every nested code bundle and standalone dynamic library.
  count=0
  while IFS= read -r -d '' nested; do
    if ! codesign --verify --strict "$nested" >> "$d/nested.log" 2>&1; then
      echo "::error::$label nested signature check failed."
      return 1
    fi
    count=$((count+1))
  done < <(find "$signed" -mindepth 1 \( -name '*.framework' -o -name '*.appex' -o -name '*.xpc' -o -name '*.app' -o -name '*.dylib' \) -print0)
  /usr/bin/python3 -I - "$signed" "$d" "$work/profile.plist" "$team" "$bundle" "$label" "$count" <<'PY'
import hashlib,pathlib,plistlib,sys
app,check,profile,team,bundle,label,count=sys.argv[1:]
app=pathlib.Path(app); check=pathlib.Path(check)
def fail(message):
    raise SystemExit(f"{label}: {message}")
info=plistlib.loads((app/"Info.plist").read_bytes())
ent=plistlib.loads((check/"entitlements.plist").read_bytes())
pro=plistlib.loads(pathlib.Path(profile).read_bytes())
if info.get("CFBundleIdentifier")!=bundle or info.get("CFBundleShortVersionString")!="0.6.0" or info.get("CFBundleVersion")!="13.1":
    fail("wrong bundle/version/build")
if info.get("ITSAppUsesNonExemptEncryption") is not False:
    fail("unexpected encryption declaration")
if any(k.endswith("UsageDescription") for k in info):
    fail("unexpected sensitive permission usage descriptions")
if ent.get("application-identifier")!=f"{team}.{bundle}" or ent.get("com.apple.developer.team-identifier")!=team:
    fail("wrong signing application/team entitlement")
if ent.get("get-task-allow",False) is not False:
    fail("debugging entitlement enabled")
allowed={"application-identifier","com.apple.developer.team-identifier","get-task-allow","beta-reports-active","keychain-access-groups","com.apple.developer.default-data-protection"}
if set(ent)-allowed:
    fail("unexpected entitlement keys: "+", ".join(sorted(set(ent)-allowed)))
if any(not isinstance(group,str) or not group.startswith(team+".") for group in ent.get("keychain-access-groups",[])):
    fail("unexpected keychain access group")
if (check/"cert0").read_bytes() not in pro.get("DeveloperCertificates",[]):
    fail("signer not authorized by supplied provisioning profile")
privacy=plistlib.loads((app/"PrivacyInfo.xcprivacy").read_bytes())
if privacy.get("NSPrivacyTracking") is not False or privacy.get("NSPrivacyTrackingDomains")!=[] or privacy.get("NSPrivacyCollectedDataTypes")!=[]:
    fail("unexpected privacy manifest declarations")
exe=app/info["CFBundleExecutable"]
if not exe.is_file():
    fail("missing executable")
with exe.open("rb") as f:
    digest=hashlib.file_digest(f,"sha256").hexdigest() if hasattr(hashlib,"file_digest") else hashlib.sha256(f.read()).hexdigest()
print(f"{label}: signed bundle {bundle} version 0.6.0 build 13.1")
print(f"{label}: strict/deep signature, Apple Distribution anchor, team, provisioning certificate, debugger restriction, privacy manifest passed; nested code objects checked={count}")
print(f"{label}: entitlement keys={','.join(sorted(ent))}")
print(f"{label}: executable SHA-256={digest}")
PY
}
shopt -s nullglob
archives=("$work/Game.xcarchive"/Products/Applications/*.app)
[[ ${#archives[@]} == 1 ]]
verify_app "${archives[0]}" archive
cat > "$work/export.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>method</key><string>app-store-connect</string>
<key>destination</key><string>export</string>
<key>teamID</key><string>$team</string>
<key>signingStyle</key><string>manual</string>
<key>signingCertificate</key><string>Apple Distribution</string>
<key>provisioningProfiles</key><dict><key>$bundle</key><string>$uuid</string></dict>
<key>manageAppVersionAndBuildNumber</key><false/>
<key>uploadSymbols</key><false/>
</dict></plist>
PLIST
# Intentionally no ASC authentication, no -allowProvisioningUpdates and no upload step.
if ! xcodebuild -exportArchive -archivePath "$work/Game.xcarchive" -exportPath "$work/export" \
    -exportOptionsPlist "$work/export.plist" > "$work/distribute.log" 2>&1; then
    echo "::error::Local IPA export failed. The signed archive was checked above; no upload attempted."
    exit 1
fi
ipas=("$work/export"/*.ipa)
[[ ${#ipas[@]} == 1 ]]
ditto -x -k "${ipas[0]}" "$work/unpacked"
apps=("$work/unpacked"/Payload/*.app)
[[ ${#apps[@]} == 1 ]]
verify_app "${apps[0]}" ipa
# Hash the exact archive checked; never upload binary or private logs.
printf "Verified locally exported IPA SHA-256: "
shasum -a 256 "${ipas[0]}" | awk '{print $1}'
echo "LOCAL SIGNED BINARY VERIFICATION PASSED; no App Store Connect upload; binary removed at cleanup."
