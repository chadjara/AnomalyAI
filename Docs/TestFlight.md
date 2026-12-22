# The Human Trial • internal TestFlight

Use only an existing Apple Developer membership and the dedicated public AnomalyAI repository. Standard GitHub-hosted macOS runners only. No cache or artifact uploads. No paid runners, plan changes or trials. The workflows skip private repositories and forks.

1. Verify the public repository, default branch main, and current signing authority. Check that the app record in App Store Connect is for **com.cjaratech.anomalyai** and the existing team. Resolve any name or identifier conflict with the developer before changing it. This build uses version 0.2.0.
2. Create a GitHub environment named **testflight** restricted to deployments from **main** only. Require an authorized reviewer where available. Protect main against unreviewed changes, especially workflows and ci scripts. Review the exact commit before dispatch. Keep all credentials in that environment’s Actions secrets. Never place them in issues, chat, commits or artifacts.
3. Supply the following secrets through GitHub. Base64 is an encoding, so handle encoded files as secrets as well.

| Name | Value |
|---|---|
| ASC_KEY_ID | App Store Connect team API key ID |
| ASC_ISSUER_ID | Team issuer UUID |
| ASC_KEY_BASE64 | Single-line Base64 of the corresponding .p8 file with upload access |
| DIST_P12_BASE64 | Single-line Base64 of the existing Apple Distribution identity with private key |
| DIST_P12_PASSWORD | Export password for that identity |
| PROFILE_BASE64 | Single-line Base64 of the App Store distribution .mobileprovision for this app, team and certificate |

4. Inspect **PULSE simulator** for a successful iPhone simulator run. The manual **Send PULSE to TestFlight** action on main reruns verification on its own commit before exposing any signing credentials to a fresh runner. The build number uses the workflow run number and attempt. Signing data stays on that runner in a temporary keychain and protected files. Public logs omit archive and upload details.
5. Confirm Xcode reports a successful upload. Then verify Apple finished processing, any compliance items are addressed accurately, and the matching build is available to the developer in TestFlight. Do not invite external testers, submit to the App Store or treat an upload as proof of availability.

## iPhone review gate

After deployment, stop development. On the developer’s iPhone, check offline cold launch in airplane mode, portrait safe areas, short thumb drags, rail reversals, corner saves, speed ceiling, PULSE difficulty, 5–4, 6–4 and sudden death at 5–5, pause during a call, restart, retry, mute switch, haptics, reduced motion, legibility and frame pacing. Record phone model, OS, build, observed problems and approval. Test the campaign checklist in Release.md. Do not submit publicly without developer authorization.
