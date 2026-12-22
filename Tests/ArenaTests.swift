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

extension ArenaTests {
    @MainActor
    func testBundledCampaignAndPractice() throws {
        let name = UUID().uuidString
        let store = try XCTUnwrap(UserDefaults(suiteName:name))
        defer { store.removePersistentDomain(forName:name) }
        let s = Session(store:store)
        for m in Model.allCases {
            XCTAssertNotNil(UIImage(named:m.asset),m.asset)
            XCTAssertNotNil(UIImage(named:m.courtArt),m.courtArt)
            XCTAssertNotNil(Feedback.audio("signal\(m.id)"))
            s.arena.configure(m,skin:s.progress)
            s.arena.begin()
            s.arena.update(1)
            s.arena.update(1.016)
            XCTAssertEqual(s.arena.match.model,m)
            s.arena.stop()
        }
        for i in 1...5 { XCTAssertNotNil(Feedback.audio("score\(i)",ext:"m4a")) }
        for clip in ["opening","victory","reveal","returning","keepsake","memory","tape"] {
            XCTAssertNotNil(Bundle.main.url(forResource:clip,withExtension:"mp4"))
        }
        s.challenge(.anomaly,.practice)
        XCTAssertEqual(s.page,.home)
        s.challenge(.ascend,.practice)
        XCTAssertNil(s.film)
        XCTAssertEqual(s.page,.match)
        s.leave(.home)
        XCTAssertEqual(s.progress,Campaign())
        s.options.sound = false
        XCTAssertFalse(Preferences(store: store).sound)
        s.campaign()
        XCTAssertEqual(s.film,.opening)
        s.finishFilm()
        XCTAssertEqual(s.page,.profile(.pulse,.story))
        s.challenge(.pulse,.story)
        XCTAssertEqual(s.film,.intro(.pulse))
        s.finishFilm()
        XCTAssertEqual(s.page,.match)
        XCTAssertEqual(s.arena.match.model,.pulse)
        s.leave(.home)
        XCTAssertTrue(Campaign.load(from:store).started)
    }

    @MainActor
    func testVoiceMastersAndMovieControls() throws {
        for (key, cues) in Recordings.tracks {
            let voice = try XCTUnwrap(Feedback.audio("voice-" + key, ext: "m4a"))
            XCTAssertEqual(voice.duration, cues.reduce(0) { $0 + $1.duration }, accuracy: 0.12, key)
        }
        for model in Model.allCases {
            for id in 0...4 {
                let key = "react-" + model.name.lowercased() + "-" + String(id)
                XCTAssertNotNil(Feedback.audio(key, ext: "m4a"), key)
            }
        }
        var p = Preferences.defaults
        let film = Projector(.victory(.pulse))
        XCTAssertNotNil(film.player)
        p.sound = false
        film.mix(p)
        XCTAssertEqual(film.player?.volume, 0)
        var calls = 0
        film.tick(p, quiet: true) { calls += 1 }
        film.suspend()
        film.skip { calls += 1 }
        film.skip { calls += 1 }
        film.tick(p, quiet: false) { calls += 1 }
        XCTAssertTrue(film.track.finished)
        XCTAssertEqual(calls, 1)
    }
}

extension ArenaTests {
    @MainActor
    func testSelectedBallColorInBothModes() throws {
        let name = UUID().uuidString
        let store = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { store.removePersistentDomain(forName: name) }
        let session = Session(store: store)
        session.progress.begin()
        session.progress.ballColor = .violet
        let restored = Session(store: store)
        let ball = try XCTUnwrap(restored.arena.childNode(withName: "matchBall") as? SKSpriteNode)
        restored.challenge(.trace, .practice)
        XCTAssertEqual(ball.color, BallColor.violet.ink)
        XCTAssertEqual(ball.colorBlendFactor, 1)
        restored.leave(.home)
        restored.progress.ballColor = .cyan
        restored.challenge(.pulse, .story)
        restored.finishFilm()
        XCTAssertEqual(ball.color, BallColor.cyan.ink)
        restored.arena.begin()
        XCTAssertEqual(ball.color, BallColor.cyan.ink)
        restored.leave(.home)
        restored.progress.ballColor = .white
        restored.challenge(.pulse, .practice)
        XCTAssertEqual(ball.colorBlendFactor, 0)
        restored.leave(.home)
    }
}
#endif
