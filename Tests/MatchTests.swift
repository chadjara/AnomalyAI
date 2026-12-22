import XCTest
@testable import AnomalyAI

final class MatchTests: XCTestCase {
    func live(_ seed: UInt64 = 42) -> Match {
        var game = Match(seed: seed)
        game.start()
        for _ in 0..<50 { game.advance(1.0 / 60) }
        return game
    }

    func testEveryReachableScoreAndLockout() {
        for side in [Side.human, .pulse] {
            let other: Side = side == .human ? .pulse : .human
            for n in 0...5 {
                var s = Score()
                for _ in 0..<n { s.award(side); s.award(other) }
                XCTAssertNil(s.winner)
                let pointsNeeded = n == 5 ? 1 : max(5 - n, 2)
                for _ in 0..<pointsNeeded { XCTAssertNil(s.winner); s.award(side) }
                XCTAssertEqual(s.winner, side)
                let end = s
                s.award(other)
                XCTAssertEqual(s, end)
            }
        }
    }

    func testWallAndGoal() {
        var game = live()
        game.ball = Ball(x: 0.024, y: 0.4, vx: -1.2, vy: -0.7)
        game.advance(0.01)
        XCTAssertEqual(game.events, [.wall])
        XCTAssertGreaterThan(game.ball.vx, 0)
        game.ball = Ball(x: 0.1, y: 0.001, vx: 0, vy: -1)
        game.advance(0.05)
        XCTAssertEqual(game.events, [.point(.pulse)])
        game.advance(0.1)
        XCTAssertEqual(game.score.pulse, 1)
        XCTAssertTrue(game.events.isEmpty)
        for _ in 0..<15 { game.advance(0.1) }
        XCTAssertEqual(game.phase, .live)
        XCTAssertGreaterThan(game.ball.vy, 0)
    }

    func testMovingPaddleAndCappedSpeed() {
        for steer in [-1.0, 1.0] {
            var game = live()
            game.target = 0.5 + 0.2 * steer
            game.ball = Ball(x: 0.5, y: 0.128, vx: 0, vy: -2.18)
            game.advance(Match.tick)
            XCTAssertGreaterThan(game.ball.vx * steer, 0)
            XCTAssertGreaterThan(game.ball.vy, 0)
            XCTAssertEqual(hypot(game.ball.vx, game.ball.vy), Match.speedLimit, accuracy: 1e-9)
            XCTAssertEqual(game.events, [.hit(.human)])
        }
    }

    func testSweptContactsAndEdgeMisses() {
        for x in [0.0, 0.115, 0.15, -0.15] {
            XCTAssertNotNil(Match.contact(x: x, y: 0.1, vx: 0, vy: -2.19, within: 0.1))
        }
        XCTAssertNil(Match.contact(x: 0.158, y: 0.1, vx: 0, vy: -2.19, within: 0.1))
        XCTAssertNil(Match.contact(x: 0, y: -0.001, vx: 0, vy: -1, within: 0.1))
        XCTAssertNil(Match.contact(x: 0, y: 0.04, vx: 0, vy: 1, within: 0.1))
        XCTAssertNotNil(Match.contact(x: 0.17, y: 0.038, vx: -4, vy: -1, within: 0.02))
    }

    func testProjectionAndDrag() {
        XCTAssertEqual(Court.project(0,0), CGPoint(x:20, y:84))
        XCTAssertEqual(Court.project(1,Court.depth), CGPoint(x:308.75, y:550))
        let a = Court.project(0.2, Court.inset), b = Court.project(0.65, Court.inset)
        XCTAssertEqual(Court.drag(start: 0.2, delta: b.x - a.x, sensitivity: 1), 0.65, accuracy: 1e-8)
        XCTAssertEqual(Court.drag(start: 0.2, delta: -400, sensitivity: 1.2), Court.halfWidth)
        XCTAssertEqual(Court.drag(start: 0.2, delta: 400, sensitivity: 1), 1 - Court.halfWidth)
    }

    func testPauseAndFrameRates() {
        var a = live(), b = a
        a.pause()
        a.advance(120)
        XCTAssertEqual(a.ball, b.ball)
        a.resume()
        for _ in 0..<20 { a.advance(1.0 / 30) }
        for _ in 0..<80 { b.advance(1.0 / 120) }
        XCTAssertEqual(a.ball, b.ball)
        XCTAssertEqual(a.opponent, b.opponent)
        XCTAssertEqual(a.score, b.score)
    }

    func testLimitedObservation() {
        var ai = Opponent(seed: 0)
        ai.observe(Ball(x: 0.3, vx: 1, vy: 1), dt: Match.tick)
        let first = ai.target
        XCTAssertEqual(first, 0.3 + ai.lookahead, accuracy: ai.error)
        ai.observe(Ball(x: 0.81, vx: 1, vy: 1), dt: 0.16)
        XCTAssertEqual(first, ai.target)
        ai.observe(Ball(x: 0.81, vx: 1, vy: 1), dt: 0.03)
        XCTAssertGreaterThan(ai.target, 0.75)
    }

    func testSharpShotsAreHarderForPulse() {
        func returns(_ vx: Double) -> Int {
            (0..<100).reduce(0) { count, seed in
                var game = live(UInt64(seed))
                game.ball = Ball(x: 0.5, y: 0.13, vx: vx, vy: 1.1)
                for _ in 0..<100 {
                    game.advance(1.0 / 60)
                    if game.phase != .live || game.ball.vy < 0 { break }
                }
                return count + (game.rally > 0 ? 1 : 0)
            }
        }
        XCTAssertGreaterThan(returns(0.2), 90)
        XCTAssertLessThan(returns(1.55), 40)
    }

    func testEdgeSteeringAndAcceleration() {
        for sign in [-1.0, 1.0] {
            var game = live()
            game.ball = Ball(x: 0.5 + sign * 0.11, y: 0.13, vx: 0, vy: -1.2)
            game.advance(1.0 / 60)
            XCTAssertGreaterThan(sign * game.ball.vx, 0.8)
            XCTAssertEqual(hypot(game.ball.vx, game.ball.vy), 1.267, accuracy: 0.0001)
            XCTAssertEqual(game.rally, 1)
            XCTAssertEqual(game.returns, 1)
        }
    }

    func testSuddenDeathThroughActualPointResets() {
        var game = live()
        for n in 0...10 {
            let humanScores = n.isMultiple(of: 2)
            game.ball = Ball(x: 0.5, y: humanScores ? Court.depth : 0, vx: 0, vy: humanScores ? 1 : -1)
            game.advance(0.05)
            XCTAssertEqual(game.score.isTiebreak, n == 9)
            if n < 10 {
                XCTAssertEqual(game.phase, .point(humanScores ? .human : .pulse))
                game.pause()
                game.advance(1)
                game.resume()
                for _ in 0..<15 { game.advance(0.1) }
                XCTAssertEqual(game.phase, .live)
            }
        }
        XCTAssertEqual(game.events, [.won(.human)])
        XCTAssertEqual(game.phase, .finished(.human))
        XCTAssertEqual(game.score.human, 6)
        XCTAssertEqual(game.score.pulse, 5)
    }

    func testFullMatches() {
        var wins = [0, 0]
        for seed in 0..<24 {
            var game = live(UInt64(seed))
            let tracking = seed.isMultiple(of: 2)
            for frame in 0..<24000 {
                if tracking && frame.isMultiple(of: 5) { game.target = game.ball.x }
                let before = game.opponent
                game.advance(1.0 / 60)
                XCTAssertLessThanOrEqual(abs(before - game.opponent), Opponent(seed: 0).maxSpeed / 60 + 1e-10)
                XCTAssertTrue((Court.halfWidth...1-Court.halfWidth).contains(game.human))
                XCTAssertTrue((Court.radius...1-Court.radius).contains(game.ball.x))
                if game.score.winner != nil { break }
            }
            XCTAssertNotNil(game.score.winner)
            if game.score.winner == .human { wins[tracking ? 1 : 0] += 1 }
            let frozen = game.ball
            game.advance(1)
            XCTAssertEqual(frozen, game.ball)
        }
        print("Human wins out of 12 each (idle, tracking)", wins)
        XCTAssertLessThan(wins[0], 3)
        XCTAssertGreaterThan(wins[1], 9)
    }
}
