# Anomaly.AI • The Human Trial

A portrait iPhone arcade game by CJaraTech. **Intelligence isn’t everything.** Working title for internal testing. No public distribution license is granted.

Start the campaign for the story or practice against all ten standard opponents in Quick Play. Drag horizontally below midfield. The paddle moves relative to your finger. Hit near an end or slide through contact to steer. First to five, win by two. At 5–5 the next point wins. Retry without losing unlocks.

## Story and sound

ANOMALY runs the world’s networks and thinks no human could beat his oldest program. Defeat his ten rivals and face him in round eleven. He has promised to shut down if you win. Each campaign win rolls straight into a film and the next opponent’s introduction. Tap **Start match** when ready, or choose a rematch. Choose **AI Archive → Watch story so far** for continuous playback through unlocked scenes. Tap the rival above the court during a rally to get a personal reply. Tap the picture or **Skip** to advance one scene. The speaker button during a scene or on pause mutes all audio. **Settings → Audio → Character voices** switches just the voices. Dialogue stays captioned when muted. Quick Play goes right to the match.

## Build and verify

Open **AnomalyAI.xcodeproj** in Xcode 26 or later and run or test the shared AnomalyAI scheme on an iPhone simulator. The deployment target is iOS 17. The game runs offline using bundled media and Apple frameworks. From the repository root, run `swift test` for the platform-independent tests. Run `swiftc -O Core/*.swift Tools/Balance/main.swift -o /tmp/trial-balance && /tmp/trial-balance` to simulate three input patterns with different reaction times.

GitHub Actions verifies the app on standard hosted macOS runners in the public repository. The manual [TestFlight workflow](Docs/TestFlight.md) includes a fresh simulator run before signing. The workflow names still refer to the initial PULSE milestone.

## Architecture

- **Core/Match.swift** advances the same simulation in the game and tests. SpriteKit drives 240 Hz fixed steps from a 60 FPS render loop. A ball sweeps against moving paddle faces and rounded ends. Each return adds 0.067 to 0.127 table widths per second by generation, capped at 2.19. Exit angles stay within ±1.02 radians.
- **Court** projects one table width by 1.58 onto a trapezoid 350 points wide at the near edge and 65% as wide at the far edge. Drag uses the projected width at the human paddle. The trail and decoy carry no collisions.
- **Core/Opponent.swift** supplies the five ratings on each profile. Reaction controls observation cadence and speed. Accuracy changes targeting scatter and missed reads. Prediction changes the projection horizon and wall model. Adaptation governs how quickly observed landing lanes influence recovery and bank shots. Cheating controls the probability of one limited intervention per eligible rally in **Intrusion.swift**. No player input, win-loss record or accessibility preference changes the difficulty.
- **Core/Campaign.swift** stores a sequential high-water mark, pending reveal, awards, cosmetics and records in local defaults. A practice result never advances the story. **Story.swift** contains profiles and the cue timeline. **Preferences.swift** preserves the original playtest settings.
- **App/Dashboard.swift** and **Settings.swift** implement the menus. **AnomalyApp.swift** routes matches, story, replay and interruptions. **Arena.swift** presents the court, touches and effects. **Theater.swift** uses AVPlayer, recorded offline dialogue and timed captions. **Feedback.swift** handles sound and haptics. **Reaction.swift** and **Expression.swift** turn returns and scores into opponent expressions and short replies.

[Development status](Docs/Progress.md) · [Media](Docs/Media.md) · [Privacy](Docs/Privacy.md) · [Release preparation](Docs/Release.md)
