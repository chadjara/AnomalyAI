#if canImport(SpriteKit) && os(iOS)
import XCTest
import SpriteKit
import AVFoundation
@testable import AnomalyAI

final class ArenaTests: XCTestCase {
    @MainActor
    func testResourcesAndSession() throws {
        for name in ["pulse-normal", "pulse-blink", "pulse-happy", "pulse-oops",
                     "court", "human", "pulse", "reflection", "shadow", "orb"] {
            XCTAssertNotNil(UIImage(named: name), name)
        }
        for name in ["start", "rail", "return", "reply", "up", "down", "win", "loss"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "wav"))
            let sound = try AVAudioPlayer(contentsOf: url)
            XCTAssertGreaterThan(sound.duration, 0)
        }
        let session = Session()
        XCTAssertEqual(session.status.phase, .ready)
        session.arena.begin()
        XCTAssertEqual(session.status.phase, .serving)
        session.arena.pauseGame()
        XCTAssertTrue(session.status.paused)
        session.arena.resumeGame()
        XCTAssertFalse(session.status.paused)
        session.arena.begin()
        XCTAssertEqual(session.status.score, Score())
        XCTAssertEqual(session.arena.match.longest, 0)
    }
}
#endif
