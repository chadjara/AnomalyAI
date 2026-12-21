# Level 1 • PULSE

- Implemented the offline iPhone match, drag controls, projected court, limited opponent, scoring through 11, pause and retry, original fallback visuals and sounds, haptics and saved preferences.
- Swift 6.2 on Linux passed 12 XCTest cases. Across 24 seeded matches an idle paddle went 0–12 and a tracking paddle went 12–0. With vertical speed 1.1, PULSE returned 100/100 shots at horizontal speed 0.2 and 17/100 at 1.55. These are simulations, not human playtests.
- Xcode project parsed, asset and workflow checks passed. iOS compilation, simulator tests, physical controls, frame rate and TestFlight availability remain unverified. The simulator suite adds one iOS resource and session test.
- Pending developer art review. See PULSE-Art.md for the manual Gemini exchange. No external assets or video integrated.
- Stop after verified TestFlight delivery. Await physical iPhone testing and explicit approval. No campaign or other opponents in scope.
