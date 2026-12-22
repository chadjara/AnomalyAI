enum Intrusion: String, CaseIterable {
    case dual = "Dual paddle", expand = "Expansion", overclock = "Overclock"
    case blackout = "Blackout", pixels = "Pixel corruption", decoy = "Decoy"
    case ghost = "Ghost ball", glitch = "Glitch"
}

struct Protocols {
    private(set) var active: Intrusion?
    private(set) var remaining = 0.0, cooldown = 0.0
    private(set) var count = 0
    private var tried = false
    private var dice: Dice
    init(seed: UInt64) { dice = Dice(seed: seed ^ 0xcafef00d) }

    mutating func resetPoint() {
        active = nil
        remaining = 0
        tried = false
    }

    mutating func advance(_ dt: Double) {
        cooldown = max(0, cooldown - dt)
        remaining = max(0, remaining - dt)
        if remaining == 0 { active = nil }
    }

    // One draw per eligible rally, only after the human has returned a serve.
    mutating func attempt(_ model: Model) {
        let chance = model.ratings.risk
        guard chance > 0, !tried, cooldown == 0, active == nil,
              count < (model == .forecast ? 2 : 5) else { return }
        tried = true
        guard dice.unit() < chance else { return }
        let pool = Intrusion.allCases
        active = model == .forecast ? .dual : pool[Int(dice.unit() * Double(pool.count))]
        count += 1
        remaining = 3.4
        cooldown = model == .forecast ? 10 : 7
    }
}
