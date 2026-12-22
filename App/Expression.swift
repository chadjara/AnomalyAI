import SpriteKit

// Attach highlights to the original painted eyes. All offsets are in the 180-unit
// portrait reference frame, independent of the scale of the projected court.
@MainActor final class Expression {
    private let eyes = SKNode()
    private let bubble = SKShapeNode(rectOf: CGSize(width: 130, height: 34), cornerRadius: 15)
    private let words = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
    private var lights: [SKSpriteNode] = []
    private var previous: Mood?

    func attach(to robot: SKSpriteNode, in scene: SKScene) {
        robot.addChild(eyes)
        eyes.zPosition = 0.1
        scene.addChild(bubble)
        bubble.fillColor = UIColor(white: 0.03, alpha: 0.95)
        bubble.zPosition = 7
        bubble.position = CGPoint(x: 312, y: 617)
        words.verticalAlignmentMode = .center
        words.fontSize = 15
        words.zPosition = 1
        bubble.addChild(words)
        bubble.isHidden = true
    }

    func configure(_ model: Model) {
        eyes.removeAllChildren()
        lights = []
        previous = nil
        bubble.isHidden = true
        bubble.strokeColor = model.ink
        let gap, drop: Double
        switch model {
        case .pulse: return // CRT has four hand-registered expressions.
        case .trace: (gap, drop) = (26, 1)
        case .arc, .probe, .anomaly: (gap, drop) = (0, 0)
        case .vector: (gap, drop) = (25, 5)
        case .feint: (gap, drop) = (23, 9)
        case .mirror: (gap, drop) = (26, 1)
        case .adapt: (gap, drop) = (25, 4)
        case .forecast: (gap, drop) = (25, 5)
        case .ascend: (gap, drop) = (23, 11)
        }
        for offset in gap == 0 ? [0.0] : [-gap, gap] {
            let light = SKSpriteNode(imageNamed: "orb")
            light.position = CGPoint(x: offset, y: -drop)
            light.size = gap == 0 ? CGSize(width: 46, height: 46) : CGSize(width: 30, height: 25)
            light.color = model.ink
            light.colorBlendFactor = 0.67
            light.blendMode = .add
            lights.append(light)
            eyes.addChild(light)
        }
    }

    func display(_ model: Model, reaction: Reaction, at now: Double,
                 robot: SKSpriteNode, gaze: Double, minimal: Bool, warning: Bool) {
        let mood = reaction.active(at: now)
        if previous != mood {
            previous = mood
            if let mood {
                words.text = model.response(mood)
                words.xScale = 1
                words.xScale = min(1, 116 / max(1, words.frame.width))
            }
        }
        bubble.isHidden = mood == nil || warning
        let age = now - reaction.started
        bubble.alpha = minimal ? 1 : min(1, max(0, (reaction.duration - age) * 5))
        let scale = robot.size.width / 180
        eyes.xScale = scale
        eyes.yScale = robot.size.height / 180
        eyes.position.x = minimal ? 0 : gaze * 3 * scale
        let blink = !minimal && now.truncatingRemainder(dividingBy: 3.7) > 3.55
        for light in lights {
            let narrow = mood == .determined || mood == .tense
            light.yScale = blink ? 0.09 : narrow ? 0.32 : mood == .surprised ? 1.6 : 1
            light.xScale = mood == .impressed ? 1.4 : 1
            light.zRotation = (light.position.x < 0 ? -1.0 : 1.0) * (narrow ? 0.36 : 0)
            light.alpha = mood == nil ? 0.38 : mood == .beaten ? 0.1 : 0.91
        }
    }
}
