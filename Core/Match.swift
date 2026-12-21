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

struct Pulse {
    let interval = 0.185, maxSpeed = 0.83, lookahead = 0.065, error = 0.079
    private(set) var target = 0.5
    private var untilSample = 0.0
    private var seed: UInt64

    init(seed: UInt64) { self.seed = seed }

    mutating func observe(_ ball: Ball, dt: Double) {
        untilSample -= dt
        guard untilSample <= 0 else { return }
        untilSample += interval
        // No wall prediction, future input access or score-dependent handicapping.
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        let noise = (Double(seed >> 32) / Double(UInt32.max) * 2 - 1) * error
        target = ball.vy > 0 ? Court.limit(ball.x + lookahead * ball.vx + noise) : 0.5
    }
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
    private var ai: Pulse
    private var remaining = 0.0, accumulated = 0.0
    private var offset: Int

    init(seed: UInt64 = .random(in: 0...UInt64.max)) {
        ai = Pulse(seed: seed)
        offset = Int(seed % 8)
    }

    mutating func start() {
        guard phase == .ready else { return }
        phase = .serving
        remaining = 0.8
    }

    mutating func pause() {
        guard phase != .ready, score.winner == nil else { return }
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
        ai.observe(phase == .live ? ball : Ball(), dt: dt)
        let hp = max(-Self.playerSpeed, min(Self.playerSpeed, (Court.limit(target) - human) / dt))
        let op = max(-ai.maxSpeed, min(ai.maxSpeed, (ai.target - opponent) / dt))
        if phase == .live { fly(dt, hp, op) }
        human = Court.limit(human + hp * dt)
        opponent = Court.limit(opponent + op * dt)
    }

    // Sweep the ball against a moving capsule in paddle-relative coordinates.
    // Only the incoming half counts. Once behind the paddle the ball is lost.
    static func contact(x: Double, y: Double, vx: Double, vy: Double, within dt: Double) -> Double? {
        guard vy < 0, y >= 0 else { return nil }
        let end = Court.halfWidth - Court.cap, r = Court.radius + Court.cap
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
        var left = dt
        // Resolve in time order, including a rail and a return in the same tick.
        for _ in 0..<4 where left > 0 {
            let bottom = ball.vy < 0
            let direction = bottom ? 1.0 : -1.0
            let paddle = bottom ? human : opponent
            let v = bottom ? hp : op
            let face = bottom ? Court.inset : Court.depth - Court.inset
            let wall = ball.vx < 0 ? Court.radius : 1 - Court.radius
            let tw = ball.vx == 0 ? Double.infinity : max(0, (wall - ball.x) / ball.vx)
            let t = Self.contact(x: ball.x - paddle - v * (dt - left),
                                 y: direction * (ball.y - face), vx: ball.vx - v,
                                 vy: direction * ball.vy, within: left) ?? .infinity
            let travel = min(left, t, tw)
            ball.x += ball.vx * travel
            ball.y += ball.vy * travel
            left -= travel
            if travel == t {
                let impact = (ball.x - paddle - v * (dt - left)) / Court.halfWidth
                let angle = min(1.02, max(-1.02, 0.92 * impact + 0.19 * min(1, max(-1, v / 1.6))))
                let speed = min(Self.speedLimit, hypot(ball.vx, ball.vy) + 0.067)
                ball.vx = speed * sin(angle)
                ball.vy = direction * speed * cos(angle)
                rally += 1
                if bottom { returns += 1 }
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
