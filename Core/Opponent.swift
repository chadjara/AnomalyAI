import Foundation

enum Model: Int, CaseIterable, Codable, Identifiable {
    case pulse = 1, trace, arc, vector, probe, feint, mirror, adapt, forecast, ascend, anomaly
    static let standard = allCases.filter { $0 != .anomaly }
    var id: Int { rawValue }
    var name: String { String(describing: self).uppercased() }
    var asset: String { name.lowercased() + "-normal" }
    var number: String { String(format: "%02d", id) }
    var ratings: Ratings {
        switch self {
        case .pulse:    return Ratings(2,2,1,1,0)
        case .trace:    return Ratings(3,3,2,1,0)
        case .arc:      return Ratings(4,4,4,2,0)
        case .vector:   return Ratings(5,6,5,2,0)
        case .probe:    return Ratings(6,5,6,4,0)
        case .feint:    return Ratings(7,6,5,5,0)
        case .mirror:   return Ratings(7,7,7,7,0)
        case .adapt:    return Ratings(8,8,8,9,0)
        case .forecast: return Ratings(9,8,9,8,4)
        case .ascend:   return Ratings(10,10,10,10,0)
        case .anomaly:  return Ratings(8,8,9,9,10)
        }
    }
}

struct Ratings {
    let reaction, accuracy, prediction, adaptation, cheating: Int
    init(_ r: Int, _ a: Int, _ p: Int, _ l: Int, _ c: Int) {
        reaction = r; accuracy = a; prediction = p; adaptation = l; cheating = c
    }
    var interval: Double { 0.215 - Double(reaction) * 0.015 }
    var speed: Double { 0.69 + Double(reaction) * 0.07 }
    var horizon: Double { 0.065 + Double(prediction - 1) * 0.095 }
    var scatter: Double { 0.095 - Double(accuracy) * 0.008 }
    var risk: Double { Double(cheating) * 0.05 }
}

struct Dice {
    var seed: UInt64
    mutating func unit() -> Double {
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        return Double(seed >> 32) / 4294967296
    }
}

struct Opponent {
    let model: Model
    let stats: Ratings
    var interval: Double { stats.interval }
    var maxSpeed: Double { stats.speed }
    var lookahead: Double { stats.horizon }
    var error: Double { stats.scatter }
    private(set) var target = 0.5
    private(set) var pattern = 0.0
    private var untilSample = 0.0, mistake = 0.0, emphasis = 1.0
    private var incoming = false
    private var random: Dice
    private var samples = 0

    init(seed: UInt64, model: Model = .pulse) {
        self.model = model
        stats = model.ratings
        random = Dice(seed: seed)
    }

    static func reflected(_ x: Double) -> Double {
        let span = 1 - 2 * Court.radius
        let t = abs(x - Court.radius).truncatingRemainder(dividingBy: span * 2)
        return Court.radius + min(t, 2 * span - t)
    }

    mutating func observe(_ ball: Ball, dt: Double, player: Double = 0.5, rally: Int = 0) {
        untilSample -= dt
        guard untilSample <= 0 else { return }
        untilSample += interval
        let noise = (random.unit() * 2 - 1) * error
        if model == .pulse {
            if ball.vy > 0 && !incoming {
                mistake = rally > 3 && random.unit() < 0.18 ? (random.unit() < 0.5 ? 0.16 : -0.16) : 0
            }
            incoming = ball.vy > 0
            target = incoming ? Court.limit(ball.x + lookahead * ball.vx + noise + mistake) : 0.5
            return
        }
        let adapt = Double(stats.adaptation) / 10
        guard ball.vy > 0 else {
            incoming = false
            // Recover toward the player's habitual landing lane during their turn.
            target = Court.limit(0.5 + pattern * adapt * (model == .mirror ? 0.38 : 0.24))
            return
        }
        let distance = max(0, Court.depth - Court.inset - Court.cap - Court.radius - ball.y)
        let eta = distance / ball.vy
        let future = Self.reflected(ball.x + ball.vx * eta)
        if !incoming {
            incoming = true
            samples += 1
            let unexpected = abs(pattern - (future - 0.5) * 2)
            let pressure = min(0.20, Double(max(0, rally - 24)) * 0.007)
            let risk = 0.094 - 0.0078 * Double(stats.accuracy) + pressure
                + max(0, unexpected - 0.55) * 0.06 * adapt + abs(ball.vx) * 0.019
            mistake = random.unit() < risk ? (future > 0.5 ? -0.24 : 0.24) : 0
            let rate = 0.06 + adapt * 0.42
            pattern += ((future - 0.5) * 2 - pattern) * rate
            if samples.isMultiple(of: max(2, 12 - stats.adaptation)) { emphasis *= -1 }
        }
        var aim = ball.x + ball.vx * min(eta, lookahead)
        if stats.prediction >= 4 { aim = Self.reflected(aim) }
        if model == .forecast && eta > 0.27 {
            // Hedge across early, nominal and late intercepts, then commit.
            let spread = ball.vx * 0.09
            aim = (Self.reflected(aim - spread) + 2 * future + Self.reflected(aim + spread)) / 4
        }
        let projected = aim
        if model.id >= Model.probe.id {
            let far = player < 0.5 ? 0.96 : 0.04
            var lane = far
            if model == .feint && eta > 0.19 { lane = 1 - far }
            if stats.adaptation >= 7 && emphasis < 0 {
                // Aim through a rail to disguise the target.
                lane = far > 0.5 ? 1.12 : -0.12
            }
            // Offset the real paddle to aim the same physical rebound a player would get.
            let angle = atan((lane - aim) / (Court.depth - 2 * Court.inset))
            aim -= angle * Court.halfWidth / 0.92 * (0.83 + 0.17 * adapt)
        } else {
            let direction = future > 0.5 ? 1.0 : -1.0
            aim += direction * Double(stats.prediction) * 0.008
        }
        target = Court.limit(mistake == 0 ? aim + noise : projected + mistake + noise)
    }
}
