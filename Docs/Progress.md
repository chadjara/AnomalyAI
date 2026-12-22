# The Human Trial • 0.2.0

- PULSE was tested on iPhone. Developer approved the shorter scoring rules and the second PULSE design, then authorized the full campaign and delegated review of later models.
- Campaign and Quick Play implemented for iPhone in SwiftUI, SpriteKit and AVFoundation. Ten regular challengers, the hidden encounter, persistent rewards, replayable scenes, settings and arena customization. No runtime service dependencies.
- Gemini supplied the three character sheets for the later generations, the approved PULSE reference and three movie sequences. See [Media](Media.md) for integration details. The shared victory shot accompanies unique character reactions and dialogue.
- All 19 portable tests passed with Swift 6.2. The Xcode project and its media references passed local inspection. All five scores and three clips decoded. Two additional simulator tests check integration.
- The balance probe simulated three response patterns over 36 seeds on every stage. The slow pattern won 25 against PULSE, 11 against MIRROR and 3 against the hidden opponent. Adjacent stages overlap and skilled simulated input can win consistently. Device tuning remains important.
- Simulator build and TestFlight upload tracked in GitHub Actions. See [Release](Release.md) for device checks and publication gates.
