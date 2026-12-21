# Level 1 • PULSE

- Implemented the offline iPhone match, drag controls, projected court, limited opponent, first to five with a 5–5 tiebreak, pause and retry, original fallback visuals and sounds, haptics and saved preferences.
- Swift 6.2 on Linux passed 12 XCTest cases. Across 24 seeded matches an idle paddle went 0–12 and a tracking paddle went 12–0. With vertical speed 1.1, PULSE returned 100/100 shots at horizontal speed 0.2 and 17/100 at 1.55. These are simulations, not human playtests.
- Xcode project parsed, asset and workflow checks passed. [GitHub Actions run 50882919435](https://github.com/chadjara/AnomalyAI/actions/runs/50882919435) compiled commit `0e35c4d` with Xcode 26.6. All 13 tests passed on the iPhone 17 Pro simulator running iOS 26.5, including the bundled resource and session test.
- Build 1.4 uploaded and tested on iPhone. Follow-up changes add the shorter match, a tiebreak notice and Settings before play and from Pause. All 12 portable tests passed again.
- Pending developer art review. See PULSE-Art.md for the manual Gemini exchange. No external assets or video integrated.
- Stop after verified TestFlight delivery. Await physical iPhone testing and explicit approval. No campaign or other opponents in scope.
