import Foundation

// Pose in court units. Never feeds back into the match or collision geometry.
struct Performance: Equatable {
    var x = 0.0, y = 0.0, roll = 0.0, gaze = 0.0
    var lift = 0.0, reach = 0.0, flourish = 0.0, energy = 0.0
    var blink = false, smile = false, frown = false

    init(_ model: Model, at t: Double, ball: Double, human: Double, opponent: Double,
         mood: Mood?, age: Double, duration: Double, sinceHit: Double, rally: Int, still: Bool) {
        smile = mood?.isBright == true
        frown = mood != nil && !smile
        guard !still else { return }
        let n = Double(model.id)
        let anticipation = min(1, Double(rally) / 10)
        let cycle = t * (1.45 + n * 0.12)
        let pulse = sin(cycle)
        let hit = max(0, 1 - sinceHit / 0.38)
        let spring = hit * sin(sinceHit * 15)
        let phase = min(1, max(0, age / max(0.1, duration)))
        let weight = mood == nil ? 0 : min(1, phase * 9, (1 - phase) * 3)
        let bounce = sin(phase * 4 * .pi)
        gaze = ball
        blink = t.truncatingRemainder(dividingBy: 2.8 + n * 0.13) < 0.105 && t > 0.2
        x = opponent * 12
        y = 2.5 * pulse + 4 * spring
        roll = -ball * 0.09
        energy = min(1, 0.55 * anticipation + hit + weight)
        lift = pulse * 0.12 + spring * 0.4
        reach = 0.15 * anticipation
        switch model {
        case .pulse: // Excitable. Waves a single gripper, then both when delighted.
            y += 3 * abs(sin(2 * cycle))
            flourish = sin(2 * cycle) * 0.48
            roll += 0.07 * sin(cycle * 1.6)
        case .trace: // Follows the previous position a beat behind the eyes.
            x += ball * 11
            flourish = sin(t * 4) * 0.32
            reach += 0.3 * cos(cycle)
        case .arc:
            roll = 0.30 * pulse + 0.48 * spring
            x += 7 * cos(cycle)
            flourish = t * 1.55
        case .vector:
            x += 5 * tanh(4 * ball)
            roll *= 0.3
            lift += 0.25 * tanh(4 * pulse)
        case .probe:
            x += 11 * sin(1.6 * cycle)
            y += 3 * cos(2 * cycle)
            flourish = 0.55 * cos(1.6 * cycle)
            reach += 0.5 * hit
        case .feint: // Look away before snapping back to the ball.
            let fake = pow(max(0, pulse), 4)
            gaze *= 1 - 2 * fake
            roll += fake * 0.21 - 0.25 * spring
            flourish = 0.6 * fake
        case .mirror:
            x = human * 34
            roll = -human * 0.23
            flourish = human * 0.65
        case .adapt:
            reach += 0.55 * anticipation
            flourish = cos(cycle) * (0.15 + anticipation * 0.42)
        case .forecast:
            gaze = min(1, max(-1, ball * 1.3))
            flourish = 0.42 * cos(cycle * 0.5)
            lift += 0.45 * anticipation
        case .ascend:
            y = 4 * sin(t * 1.35) - 3 * spring
            roll *= 0.4
            lift += 0.26 * cos(t * 1.35)
        case .anomaly:
            x += 8 * sin(cycle) * sin(2.6 * cycle)
            roll += 0.16 * sin(t * 2.1)
            flourish = t * 0.8
            reach += 0.45 * abs(sin(cycle))
        }
        switch mood {
        case .greeting:
            roll += weight * (model == .ascend ? 0.05 : 0.23 * bounce)
            y += weight * (model == .ascend ? -10 : 6 * abs(bounce))
            lift += weight * 0.92
            flourish += weight * bounce * 0.55
            gaze *= 1 - weight
        case .pleased, .triumphant:
            lift += weight * (0.92 + bounce * 0.2)
            y += weight * (model == .ascend ? -7 : 7 * abs(bounce))
            roll += weight * 0.15 * bounce
        case .surprised:
            reach += weight * 0.8
            roll += weight * 0.24 * cos(phase * 13)
            y -= weight * 6
        case .determined, .beaten:
            y -= weight * 9
            lift -= weight * 0.6
            roll -= weight * 0.10
        case .impressed:
            roll += weight * 0.26
            lift += weight * 0.45
            reach += weight * 0.3
        case .tense:
            lift += weight * 0.32
            reach -= weight * 0.35
            x += weight * 2 * sin(phase * 28)
        case nil: break
        }
        if hit > 0.25 && mood == nil { smile = true }
        y = min(9, max(-10, y))
    }
}
