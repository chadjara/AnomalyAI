# Anomaly.AI • PULSE

An offline iPhone arcade game by CJaraTech. Working title, Model 01 playtest only. No external runtime dependencies. No public distribution license is granted.

Start a match, then drag horizontally anywhere below midfield. The paddle moves relative to your finger. Return near an end or swipe through contact to steer. First to five wins by two. At 5–5 the next point wins. Open Settings before play or from Pause to adjust sound, haptics, effects or drag sensitivity. Retry is unlimited.

## Build and verify

Open **AnomalyAI.xcodeproj** with Xcode 26 or later, select the shared AnomalyAI scheme and an iPhone simulator, then run or test. Deployment target is iOS 17. The project includes its artwork, audio and shared scheme. Swift Package Manager runs just the portable XCTest suite with `swift test` from the root. The package is for testing, the app builds from the Xcode project.

The simulator workflow runs on main code pushes, pull requests and manual dispatches in the public repository. It selects an installed iPhone and checks the test result count. [TestFlight setup](Docs/TestFlight.md) describes the separate manual workflow.

## Design

- **Core/Match.swift** advances the same Swift simulation in the app and tests. SpriteKit drives 240 Hz fixed steps from a 60 FPS render loop. Units are table widths. A swept circle tests moving paddle faces and rounded ends, resolving rail impacts chronologically. Each hit adds 0.067 widths/s up to 2.19. Exit angles are limited to ±1.02 radians from the court axis.
- **Court** projects a 1 × 1.58 court onto a trapezoid 350 points wide at the near edge and 65% as wide at the far edge. Relative drag uses the projected width at the human paddle and clamps the paddle inside the rails. Visual trails have no hitboxes.
- **Pulse** samples every 185 ms, moves at most 0.83 widths/s, estimates 65 ms of travel without predicting rails, and aims with up to 0.079 widths of error. It recenters when the ball moves away. Its seeded decisions use visible ball state only. Score and settings never change its ability.
- **App/Arena.swift** handles touches, SpriteKit presentation and effects. **AnomalyApp.swift** hosts the SwiftUI score, match overlays, interruptions and controls. **Feedback.swift** uses AVFoundation ambient playback and UIKit feedback generators. **Preferences** stores four local settings. Matches are transient.
- **Art/** contains optional offline source generators. The app has no JavaScript dependency. See the [asset manifest and Gemini brief](Docs/PULSE-Art.md).

[Development status](Docs/Progress.md) · [Privacy](Docs/Privacy.md)
