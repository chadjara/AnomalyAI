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
        XCTAssertTrue(Preferences(store: store).voices)
        p.sound = true
        p.voices = false
        p.save(to: store)
        let saved = Preferences(store: store)
        XCTAssertTrue(saved.showText)
        XCTAssertEqual(saved.voiceLevel, 0)
        XCTAssertGreaterThan(saved.volume(saved.music), 0)
        XCTAssertFalse(saved.voices)
    }

    func testRoundsFollowChapterOrder() {
        XCTAssertEqual(SceneID.opening.roundsWon, 0)
        for m in Model.standard {
            XCTAssertEqual(SceneID.intro(m).roundsWon, m.id - 1)
            XCTAssertEqual(SceneID.victory(m).roundsWon, m.id)
            XCTAssertNotNil(SceneID.victory(m).movie)
        }
        XCTAssertEqual(SceneID.reveal.roundsWon, 10)
        XCTAssertEqual(SceneID.intro(.anomaly).roundsWon, 10)
        XCTAssertEqual(SceneID.ending.roundsWon, 11)
    }

    func testWagerAndRivalIntroductions() throws {
        let opening = SceneID.opening.script
        XCTAssertEqual(opening.first?.speaker, "ANOMALY")
        XCTAssertEqual(opening.last?.speaker, "Human")
        XCTAssertTrue(opening.contains { $0.speaker == "ANOMALY" && $0.text.contains("shut myself off") })
        XCTAssertTrue(opening.last?.text.contains("accept") == true)
        for m in Model.standard {
            let next = try XCTUnwrap(Model(rawValue: m.id + 1))
            let victory = SceneID.victory(m).script
            XCTAssertTrue(victory.contains { $0.speaker == m.name })
            if m != .ascend {
                XCTAssertTrue(victory.contains { $0.speaker == "ANOMALY" }, m.name)
            }
            XCTAssertEqual(SceneID.intro(next).script.first?.speaker, next.name)
        }
        let ending = SceneID.ending.script
        XCTAssertTrue(ending.contains { $0.speaker == "System" && $0.text.contains("offline") })
        XCTAssertEqual(ending.suffix(2).map(\.speaker), ["PULSE", "Human"])
    }

    func testRecordingsAndSkip() throws {
        let scenes = [SceneID.opening, .reveal, .ending] + Model.allCases.map(SceneID.intro)
            + Model.standard.map(SceneID.victory)
        XCTAssertEqual(Set(scenes.map(\.key)), Set(Recordings.tracks.keys))
        XCTAssertEqual(Set(scenes.compactMap(\.movie)).count, 13)
        for m in Model.allCases {
            XCTAssertEqual(SceneID.intro(m).script.first?.speaker, m.name)
        }
        for scene in scenes {
            var t = Timeline(scene)
            XCTAssertFalse(t.finished)
            if scene.movie != nil { XCTAssertGreaterThanOrEqual(t.duration, 9.5) }
            for line in t.lines {
                XCTAssertEqual(t.current, line)
                XCTAssertFalse(line.text.isEmpty)
                XCTAssertGreaterThan(line.duration, 1)
                t.advance(to: t.elapsed + line.duration)
            }
            XCTAssertTrue(t.finished)
        }
        var reveal = Timeline(.reveal)
        XCTAssertTrue(reveal.showingShutdown)
        XCTAssertEqual(reveal.visibleRivals.count, 10)
        XCTAssertFalse(SceneID.opening.script.contains { $0.text.contains("face me") })
        XCTAssertFalse(reveal.movieReady)
        reveal.advance(to: try XCTUnwrap(reveal.current).duration)
        XCTAssertTrue(reveal.movieReady)
        XCTAssertEqual(reveal.visibleRivals.count, 11)
        XCTAssertTrue(reveal.lines.contains { $0.text.contains("face me") })
        reveal.advance(to: reveal.duration - 0.1)
        XCTAssertEqual(reveal.current?.speaker, "ANOMALY")
        reveal.skip()
        reveal.skip()
        reveal.advance(to: 100)
        XCTAssertNil(reveal.current)
    }

    func testReactionsFollowPlayAndExpire() {
        var reaction = Reaction(), score = Score()
        func send(_ e: Match.Event, _ time: Double, rally: Int = 0, edge: Bool = false) -> Mood? {
            reaction.react(e, score: score, rally: rally, edge: edge, now: time)
        }
        XCTAssertNil(send(.hit(.human), 1))
        XCTAssertEqual(send(.hit(.human), 2, edge: true), .impressed)
        XCTAssertNil(send(.hit(.human), 3, rally: 7))
        XCTAssertNil(reaction.active(at: 4))
        XCTAssertEqual(send(.hit(.human), 10, rally: 7), .impressed)
        XCTAssertEqual(send(.point(.human), 11), .surprised)
        XCTAssertEqual(send(.point(.human), 14), .determined)
        XCTAssertEqual(send(.point(.pulse), 17), .pleased)
        for _ in 1...5 { score.award(.pulse); score.award(.human) }
        XCTAssertEqual(send(.point(.human), 20), .tense)
        XCTAssertEqual(send(.won(.human), 23), .beaten)
        XCTAssertEqual(send(.won(.pulse), 23), .triumphant)
        for m in Model.allCases {
            XCTAssertNotEqual(m.response(.surprised), m.response(.pleased))
        }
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

extension GenerationTests {
    func testBallColorPreservesLegacyCampaignAndResets() throws {
        let name = UUID().uuidString
        let store = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { store.removePersistentDomain(forName: name) }
        let legacy = """
        {"cleared":3,"revealed":false,"flawless":true,"started":true,"victories":4,
         "bestRally":12,"paddle":2,"trail":1,"court":3}
        """
        store.set(Data(legacy.utf8), forKey: "campaign.v1")
        var campaign = Campaign.load(from: store)
        XCTAssertEqual(campaign.cleared, 3)
        XCTAssertEqual(campaign.ballColor, .white)
        for shade in BallColor.allCases {
            campaign.ballColor = shade
            campaign.save(to: store)
            let restored = Campaign.load(from: store)
            XCTAssertEqual(restored.ballColor, shade)
            XCTAssertEqual(restored.trail, 1)
            XCTAssertEqual(restored.paddle, 2)
            XCTAssertEqual(restored.court, 3)
            XCTAssertEqual(restored.bestRally, 12)
        }
        campaign.reset(confirmed: true)
        XCTAssertEqual(campaign.ballColor, .white)
    }
}

extension GenerationTests {
    func testArchiveRespectsStoryOrderAndUnlocks() {
        var record = Campaign(), score = Score()
        XCTAssertTrue(record.storySoFar.isEmpty)
        record.begin()
        XCTAssertEqual(record.storySoFar, [.opening])
        for _ in 0..<5 { score.award(.human) }
        for m in Model.standard {
            record.record(m, mode: .story, score: score, longest: 1)
            XCTAssertEqual(Array(record.storySoFar.suffix(2)), [.intro(m), .victory(m)])
            XCTAssertNotNil(SceneID.victory(m).movie)
            XCTAssertFalse(record.storySoFar.contains(.reveal))
        }
        record.reveal()
        XCTAssertEqual(record.storySoFar.last, .reveal)
        XCTAssertFalse(record.storySoFar.contains(.ending))
        record.record(.anomaly, mode: .story, score: score, longest: 2)
        XCTAssertEqual(record.storySoFar.count, 24)
        XCTAssertEqual(Array(record.storySoFar.suffix(3)), [.reveal, .intro(.anomaly), .ending])
    }

    func testIndividualPerformancesAndReducedMotion() {
        func pose(_ m: Model, _ t: Double, still: Bool = false) -> Performance {
            Performance(m, at: t, ball: -0.8, human: 0.72, opponent: 0.1,
                        mood: .impressed, age: 0.5, duration: 1.15, sinceHit: 0.2, rally: 8, still: still)
        }
        var greeting = Reaction()
        XCTAssertTrue(greeting.greet(at: 0))
        XCTAssertEqual(greeting.active(at: 1), .greeting)
        XCTAssertFalse(greeting.greet(at: 1))
        XCTAssertNil(greeting.active(at: 2))
        XCTAssertTrue(greeting.greet(at: 5))
        XCTAssertEqual(greeting.react(.point(.human), score: Score(), rally: 0, edge: false, now: 5.2), .surprised)
        XCTAssertEqual(Set(Model.allCases.map { $0.response(.greeting) }).count, 11)
        var seen: [Performance] = []
        for m in Model.allCases {
            let sample = pose(m, 1.23)
            XCTAssertFalse(seen.contains(sample), m.name)
            seen.append(sample)
            XCTAssertTrue(sample.smile)
            XCTAssertNotEqual(sample, pose(m, 1.71))
            XCTAssertEqual(pose(m, 0, still: true), pose(m, 3.8, still: true))
            for i in 0..<60 {
                let result = pose(m, Double(i) / 6)
                XCTAssertTrue(abs(result.gaze) <= 1 && abs(result.y) <= 10 && abs(result.x) <= 35)
            }
        }
    }
}
