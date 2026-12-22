import XCTest
@testable import AnomalyAI

final class GenerationTests: XCTestCase {
    func testPredictionAndLearning() {
        let low = Court.radius, high = 1 - low
        XCTAssertEqual(Opponent.reflected(high + 0.2), high - 0.2, accuracy: 0.0001)
        XCTAssertEqual(Opponent.reflected(low - 0.2), low + 0.2, accuracy: 0.0001)
        XCTAssertEqual(Opponent.reflected(0.4 + 4 * (high - low)), 0.4, accuracy: 0.0001)
        var brain = Opponent(seed: 1, model: .mirror)
        for _ in 1...5 {
            brain.observe(Ball(x: 0.85, vy: 1), dt: brain.interval)
            brain.observe(Ball(vy: -1), dt: brain.interval)
        }
        XCTAssertGreaterThan(brain.pattern, 0.5)
        XCTAssertGreaterThan(brain.target, 0.6)
    }

    func testRoster() {
        XCTAssertEqual(Model.standard.count, 10)
        XCTAssertFalse(Model.standard.contains(.anomaly))
        XCTAssertEqual(Set(Model.allCases.map(\.name)).count, 11)
        XCTAssertEqual(Model.allCases.filter { $0.ratings.risk > 0 }, [.forecast, .anomaly])
        XCTAssertEqual(Model.forecast.ratings.risk, 0.2)
        XCTAssertEqual(Model.ascend.ratings.interval, 0.065, accuracy: 1e-6)
    }
}

extension GenerationTests {
    func testProgressIsolationAndRecovery() throws {
        let name = UUID().uuidString
        let store = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { store.removePersistentDomain(forName: name) }
        var record = Campaign(), win = Score(), loss = Score()
        for _ in 1...5 { win.award(.human); loss.award(.pulse) }
        record.reveal()
        XCTAssertFalse(record.revealed)
        for enemy in Model.standard {
            XCTAssertTrue(record.permits(enemy, mode: .practice))
            record.record(enemy, mode: .practice, score: win, longest: 20)
        }
        XCTAssertEqual(record, Campaign())
        XCTAssertFalse(record.record(.arc, mode: .story, score: win, longest: 1))
        for enemy in Model.standard {
            XCTAssertEqual(record.next, enemy)
            XCTAssertTrue(record.record(enemy, mode: .story, score: win, longest: 3))
            XCTAssertFalse(record.record(enemy, mode: .story, score: win, longest: 1))
        }
        XCTAssertTrue(record.pendingReveal)
        XCTAssertFalse(record.permits(.anomaly, mode: .story))
        record.save(to: store)
        record = Campaign.load(from: store)
        XCTAssertTrue(record.pendingReveal)
        record.reveal()
        XCTAssertFalse(record.permits(.anomaly, mode: .practice))
        record.record(.anomaly, mode: .story, score: loss, longest: 5)
        XCTAssertEqual(record.cleared, 10)
        XCTAssertTrue(record.record(.anomaly, mode: .story, score: win, longest: 2))
        record.paddle = 11
        record.save(to: store)
        record.reset(confirmed: false)
        XCTAssertEqual(Campaign.load(from: store), record)
        XCTAssertEqual(record.bestRally, 5)
        XCTAssertTrue(record.flawless)
        record.reset(confirmed: true)
        XCTAssertEqual(record, Campaign())
    }
}

extension GenerationTests {
    func testWarningsAndLimits() {
        var activations = 0, seen = Set<Intrusion>()
        for seed in 0..<1000 {
            var rules = Protocols(seed: UInt64(seed))
            rules.attempt(.ascend)
            XCTAssertNil(rules.active)
            rules.attempt(.forecast)
            if rules.active != nil {
                activations += 1
                XCTAssertEqual(rules.active, .dual)
                rules.advance(3.5)
                XCTAssertNil(rules.active)
                rules.resetPoint()
                rules.attempt(.forecast)
                XCTAssertNil(rules.active)
            }
            var secret = Protocols(seed: UInt64(seed))
            secret.attempt(.anomaly)
            if let first = secret.active {
                seen.insert(first)
                secret.attempt(.anomaly)
                XCTAssertEqual(secret.active, first)
                secret.resetPoint()
                XCTAssertNil(secret.active)
                XCTAssertGreaterThan(secret.cooldown, 0)
            }
        }
        XCTAssertTrue((175...225).contains(activations))
        XCTAssertEqual(seen.count, 8)
    }
}

extension GenerationTests {
    func testPlaybackAndPreferences() {
        let name = UUID().uuidString
        let store = UserDefaults(suiteName: name)!
        defer { store.removePersistentDomain(forName: name) }
        var p = Preferences.defaults
        XCTAssertTrue(p.showText)
        p.appearance = .light
        p.sound = false
        p.subtitles = false
        p.captionSize = 26
        p.save(to: store)
        XCTAssertEqual(Preferences(store: store), p)
        XCTAssertEqual(p.volume(p.effects), 0)
        XCTAssertTrue(p.showText)
        for m in Model.allCases {
            XCTAssertFalse(m.profile.concession.isEmpty)
            var t = Timeline(.intro(m))
            XCTAssertEqual(t.current?.speaker, m.name)
            t.tick(t.current!.duration, speaking: true)
            XCTAssertFalse(t.finished)
            t.tick(0.1)
            XCTAssertTrue(t.finished)
        }
        var reveal = Timeline(.reveal)
        reveal.skip()
        reveal.tick(10)
        XCTAssertNil(reveal.current)
    }
}

extension GenerationTests {
    func testEveryOpponentCanFinishAndLose() {
        for enemy in Model.allCases {
            var match = Match(seed: 18, model: enemy)
            match.start()
            for frame in 0..<18000 {
                if frame % 5 == 0 { match.target = match.ball.x }
                match.advance(1.0/60)
                if match.score.winner != nil { break }
            }
            XCTAssertEqual(match.score.winner, .human, enemy.name)
            XCTAssertNil(match.effect)
        }
    }

    func testPauseCancelsIntrusion() {
        for seed in 1...40 {
            var m = Match(seed: UInt64(seed), model: .anomaly)
            m.start()
            for _ in 0..<50 { m.advance(1.0/60) }
            m.ball = Ball(x: 0.5, y: 0.13, vx: 0, vy: -1)
            m.advance(0.02)
            if m.effect != nil {
                m.pause()
                XCTAssertNil(m.effect)
                XCTAssertNil(m.backup)
                m.resume()
                XCTAssertNil(m.effect)
                return
            }
        }
        XCTFail("No attack observed")
    }
}
