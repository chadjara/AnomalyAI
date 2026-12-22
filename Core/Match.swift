import Foundation

enum Side: Equatable { case human, pulse }

struct Score: Equatable {
    private(set) var human = 0
    private(set) var pulse = 0

    static let target = 5
    var isTiebreak: Bool { human == Self.target && pulse == Self.target }

    var winner: Side? {
        guard max(human, pulse) == Self.target + 1 ||
              (max(human, pulse) >= Self.target && abs(human - pulse) >= 2) else { return nil }
        return human > pulse ? .human : .pulse
    }

    mutating func award(_ side: Side) {
        guard winner == nil else { return }
        if side == .human { human += 1 } else { pulse += 1 }
    }
}

struct Court {
    // Positions and speeds in table widths and seconds. Sprite coordinates start at bottom left.
    static let depth = 1.58, inset = 0.085, radius = 0.023
    static let halfWidth = 0.134, cap = 0.019
    static let nearWidth = 350.0, farRatio = 0.65
    static let bottom = 84.0, height = 466.0
    static let sceneWidth = 390.0, sceneHeight = 700.0

    static func fraction(_ y: Double) -> Double {
        let z = y / depth
        return z / (farRatio + (1 - farRatio) * z)
    }

    static func width(_ y: Double) -> Double {
        nearWidth * (1 - (1 - farRatio) * fraction(y))
    }

    static func project(_ x: Double, _ y: Double) -> CGPoint {
        CGPoint(x: sceneWidth / 2 + (x - 0.5) * width(y), y: bottom + height * fraction(y))
    }

    static func limit(_ x: Double) -> Double { min(1 - halfWidth, max(halfWidth, x)) }

    static func drag(start: Double, delta: Double, sensitivity: Double) -> Double {
        limit(start + delta * sensitivity / width(inset))
    }
}

struct Ball: Equatable {
    var x = 0.5, y = Court.depth / 2, vx = 0.0, vy = 0.0
}

struct Match {
    enum Phase: Equatable { case ready, serving, live, point(Side), finished(Side) }
    enum Event: Equatable { case serve, wall, hit(Side), point(Side), won(Side) }

    static let tick = 1.0 / 240
    static let speedLimit = 2.19
    static let playerSpeed = 4.8
    private(set) var score = Score()
    private(set) var phase = Phase.ready
    private(set) var paused = false
    private(set) var rally = 0, longest = 0, returns = 0
    private(set) var human = 0.5, opponent = 0.5
    private(set) var events: [Event] = []
    private(set) var elapsed = 0.0
    var ball = Ball()
    var target = 0.5
    private(set) var protocols: Protocols
    var effect: Intrusion? { protocols.active }
    var enemyWidth: Double { effect == .expand ? min(0.182, opponent, 1 - opponent) : Court.halfWidth }
    static let backupWidth = Court.halfWidth * 0.55
    var backup: Double? { effect == .dual ? 1 - opponent : nil }
    private var ai: Opponent
    var model: Model { ai.model }
    private var remaining = 0.0, accumulated = 0.0
    private var offset: Int

    init(seed: UInt64 = .random(in: 0...UInt64.max), model: Model = .pulse) {
        protocols = Protocols(seed: seed)
        ai = Opponent(seed: seed, model: model)
        offset = Int(seed % 8)
    }

    mutating func start() {
        guard phase == .ready else { return }
        phase = .serving
        remaining = 0.8
    }

    mutating func pause() {
        guard phase != .ready, score.winner == nil else { return }
        protocols.resetPoint()
        paused = true
        target = human
    }

    mutating func resume() { paused = false }

    mutating func advance(_ seconds: Double) {
        events.removeAll(keepingCapacity: true)
        guard !paused, phase != .ready, score.winner == nil, seconds > 0 else { return }
        // Never catch up a whole interruption in one rendered frame.
        accumulated += min(seconds, 0.1)
        while accumulated + 1e-12 >= Self.tick && score.winner == nil {
            accumulated -= Self.tick
            elapsed += Self.tick
            step(Self.tick)
        }
    }

    private mutating func step(_ dt: Double) {
        protocols.advance(dt)
        if phase != .live {
            remaining -= dt
            if remaining <= 0 {
                if case .point = phase {
                    ball = Ball()
                    rally = 0
                    phase = .serving
                    remaining = 0.66
                } else {
                    let angles = [0.31, -0.42, -0.26, 0.38, -0.34, 0.28, 0.44, -0.39]
                    let points = score.human + score.pulse
                    let angle = angles[(offset + points) % angles.count]
                    ball.vx = 1.07 * sin(angle)
                    ball.vy = (points.isMultiple(of: 2) ? -1.07 : 1.07) * cos(angle)
                    phase = .live
                    events.append(.serve)
                }
            }
        }
        ai.observe(phase == .live ? ball : Ball(), dt: dt, player: human, rally: rally)
        let hp = max(-Self.playerSpeed, min(Self.playerSpeed, (Court.limit(target) - human) / dt))
        let bound = effect == .expand ? 0.182 : Court.halfWidth
        let aim = min(1 - bound, max(bound, ai.target))
        let op = max(-ai.maxSpeed, min(ai.maxSpeed, (aim - opponent) / dt))
        if phase == .live { fly(dt, hp, op) }
        human = Court.limit(human + hp * dt)
        opponent = Court.limit(opponent + op * dt)
    }

    // Sweep the ball against a moving capsule in paddle-relative coordinates.
    // Only the incoming half counts. Once behind the paddle the ball is lost.
    static func contact(x: Double, y: Double, vx: Double, vy: Double, within dt: Double, halfWidth: Double = Court.halfWidth) -> Double? {
        guard vy < 0, y >= 0 else { return nil }
        let end = halfWidth - Court.cap, r = Court.radius + Court.cap
        let t = max(0, (r - y) / vy)
        guard t <= dt else { return nil }
        if abs(x + vx * t) <= end { return t }
        let dx = x - (x + vx * t < 0 ? -end : end)
        let a = vx * vx + vy * vy, b = dx * vx + y * vy
        let c = dx * dx + y * y - r * r
        let d = b * b - a * c
        guard d >= 0, b < 0 else { return nil }
        let hit = max(0, (-b - sqrt(d)) / a)
        return hit <= dt && y + vy * hit >= 0 ? hit : nil
    }

    private mutating func fly(_ dt: Double, _ hp: Double, _ op: Double) {
        // Integrate using a scaled clock for the ball only. Removing overclock
        // instantly restores the nominal velocity without changing its angle.
        let rate = effect == .overclock ? min(1.18, Self.speedLimit / max(0.01, hypot(ball.vx, ball.vy))) : 1
        var left = dt
        // Resolve in time order, including a rail and a return in the same tick.
        for _ in 0..<4 where left > 0 {
            let bottom = ball.vy < 0
            let direction = bottom ? 1.0 : -1.0
            var paddle = bottom ? human : opponent
            var v = bottom ? hp : op
            var width = bottom ? Court.halfWidth : enemyWidth
            let vx = ball.vx * rate, vy = ball.vy * rate
            let face = bottom ? Court.inset : Court.depth - Court.inset
            let wall = ball.vx < 0 ? Court.radius : 1 - Court.radius
            let tw = vx == 0 ? Double.infinity : max(0, (wall - ball.x) / vx)
            func contactTime(_ center: Double, _ velocity: Double, _ half: Double) -> Double {
                Self.contact(x: ball.x - center - velocity * (dt - left),
                             y: direction * (ball.y - face), vx: vx - velocity,
                             vy: direction * vy, within: left, halfWidth: half) ?? .infinity
            }
            var t = contactTime(paddle, v, width)
            if !bottom, let other = backup {
                let second = contactTime(other, -op, Self.backupWidth)
                if second < t {
                    t = second
                    paddle = other
                    v = -op
                    width = Self.backupWidth
                }
            }
            let travel = min(left, t, tw)
            ball.x += vx * travel
            ball.y += vy * travel
            left -= travel
            if travel == t {
                let impact = (ball.x - paddle - v * (dt - left)) / width
                let angle = min(1.02, max(-1.02, 0.92 * impact + 0.19 * min(1, max(-1, v / 1.6))))
                let gain = 0.067 + Double(model.id - 1) * 0.006
                let speed = min(Self.speedLimit, hypot(ball.vx, ball.vy) + gain)
                ball.vx = speed * sin(angle)
                ball.vy = direction * speed * cos(angle)
                rally += 1
                if bottom { returns += 1; protocols.attempt(model) }
                longest = max(longest, rally)
                events.append(.hit(bottom ? .human : .pulse))
            } else if travel == tw {
                ball.x = wall
                ball.vx = -ball.vx
                events.append(.wall)
            }
        }
        if ball.y < -Court.radius || ball.y > Court.depth + Court.radius {
            let side: Side = ball.y < 0 ? .pulse : .human
            protocols.resetPoint()
            score.award(side)
            ball.vx = 0
            ball.vy = 0
            if let winner = score.winner {
                phase = .finished(winner)
                events.append(.won(winner))
            } else {
                phase = .point(side)
                remaining = 0.75
                events.append(.point(side))
            }
        }
    }
}
