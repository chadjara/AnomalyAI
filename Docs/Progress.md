# The Human Trial • 0.6.0

- Customize offers eight ball colors with a live preview for Campaign and Quick Play. Existing saves keep their unlocks and start with white.
- PULSE was tested on iPhone. Developer approved the shorter scoring rules and the second PULSE design, then authorized the full campaign and delegated review of later models.
- Campaign and Quick Play implemented for iPhone in SwiftUI, SpriteKit and AVFoundation. Ten regular challengers, a final match against the commander, persistent rewards, replayable scenes, settings and arena customization. No runtime service dependencies.
- The campaign features a ten-round wager, an interrupted shutdown at 99%, thirteen offline films and 24 voiced scenes. PULSE boots into a green terminal. ANOMALY backs the next rival after each loss until ASCEND concedes. He then refuses shutdown and demands a final match. Returning players hear the new wager once without losing progress. Each campaign win leads into the film and next challenger. Start match serves, Rematch replays the last opponent. Watch story so far plays earned scenes in sequence. Tap a scene or use Skip. Mute from a film or pause, or disable character voices in Settings. See [Media](Media.md).
- Eleven rivals respond to saves, pressure, points and match results. Each has a distinct motion profile, articulated parts, five match responses and a greeting on tap. Gameplay physics and difficulty are unchanged.
- 26 portable tests and eight iOS tests cover game logic, the wager, audio, skips, session transitions and save compatibility.
- The balance probe simulated three response patterns over 36 seeds on every stage. The slow pattern won 25 against PULSE, 11 against MIRROR and 3 against the commander. Adjacent stages overlap and skilled simulated input can win consistently. Device tuning remains important.
- Simulator build and TestFlight upload tracked in GitHub Actions. See [Release](Release.md) for device checks and publication gates.
