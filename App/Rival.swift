import SpriteKit
import SwiftUI

// The same joint hierarchy performs on the court and in the dialogue close-ups.
@MainActor final class Rival: SKNode {
    let head = SKSpriteNode(imageNamed: "pulse-normal")
    private let expression = Expression()
    private var faces: [SKTexture] = []
    private var model = Model.pulse
    private var limbs: [Mechanism] = []

    override init() {
        super.init()
        addChild(head)
        head.zPosition = 1
        expression.attach(to: head)
        cast(.pulse)
    }
    required init?(coder: NSCoder) { fatalError("Programmatic rival") }

    func cast(_ next: Model) {
        model = next
        faces = next == .pulse ? ["normal","happy","blink","oops"].map { SKTexture(imageNamed: "pulse-" + $0) }
                               : [SKTexture(imageNamed: next.asset)]
        expression.configure(next)
        for limb in limbs { limb.root.removeFromParent() }
        limbs = [-1.0, 1.0].map { side in
            let limb = Mechanism(next, side: side)
            addChild(limb.root)
            return limb
        }
    }

    func speak(in scene: SKScene) { expression.attachBubble(in: scene) }

    func perform(_ pose: Performance, at time: Double, mood: Mood?, still: Bool,
                 reaction: Reaction? = nil, warning: Bool = false) {
        let face = pose.blink ? 2 : pose.smile ? 1 : pose.frown ? 3 : 0
        head.texture = faces.count == 1 ? faces[0] : faces[face]
        head.size = model == .pulse ? CGSize(width: 136, height: 100) : CGSize(width: 105, height: 105)
        head.position.y = pose.y
        head.zRotation = pose.roll
        head.color = pose.frown ? .darkGray : model.ink
        head.colorBlendFactor = model == .pulse ? 0 : pose.frown ? 0.24 : pose.smile ? 0.14 : 0
        for limb in limbs { limb.move(pose, at: still ? 0 : time) }
        expression.display(model, reaction: reaction, mood: mood, at: time, robot: head,
                           gaze: pose.gaze, minimal: still, blink: pose.blink, warning: warning)
    }
}

// A pair of hinged grippers, sensor arrays or independent orbiting fragments.
// All parts are built on model change. No new shapes are drawn per frame.
@MainActor private final class Mechanism {
    let root = SKNode()
    private let shoulder = SKNode(), elbow = SKNode(), hand = SKNode()
    private let fingers = [SKNode(), SKNode()]
    private let lamp = SKSpriteNode(imageNamed: "orb")
    private let model: Model, side: Double
    private let metal = UIColor(red: 0.14, green: 0.20, blue: 0.28, alpha: 1)
    private var orbital: Bool { model == .arc || model == .anomaly }

    init(_ model: Model, side: Double) {
        self.model = model
        self.side = side
        root.xScale = side
        root.addChild(shoulder)
        shoulder.addChild(elbow)
        elbow.addChild(hand)
        let tint = model.ink
        if orbital {
            for i in 0..<3 {
                let size = CGFloat(9 - i * 2)
                let shard = SKShapeNode(rectOf: CGSize(width: size, height: size), cornerRadius: 1)
                shard.fillColor = metal
                shard.strokeColor = tint
                shard.zRotation = .pi / 4
                shard.position = CGPoint(x: -9 * i, y: i * 11)
                hand.addChild(shard)
            }
        } else {
            rail(shoulder, 27, 7)
            rail(elbow, 22, 9)
            elbow.position.x = 27
            hand.position.x = 22
            for joint in [elbow, hand] {
                let hub = SKShapeNode(circleOfRadius: 5.5)
                hub.fillColor = .black
                hub.strokeColor = tint
                hub.zPosition = 0.1
                joint.addChild(hub)
            }
            for (i, finger) in fingers.enumerated() {
                hand.addChild(finger)
                finger.yScale = i == 0 ? 1 : -1
                switch model {
                case .vector, .adapt, .forecast, .ascend:
                    let blade = CGMutablePath()
                    blade.move(to: CGPoint(x: 1, y: 0))
                    blade.addLine(to: CGPoint(x: 8, y: 6))
                    blade.addLine(to: CGPoint(x: model == .ascend ? 35 : 24, y: 2))
                    blade.addLine(to: CGPoint(x: 10, y: -2))
                    blade.closeSubpath()
                    let fin = SKShapeNode(path: blade)
                    fin.fillColor = tint.withAlphaComponent(model == .vector ? 0.15 : 0.55)
                    fin.strokeColor = tint
                    finger.addChild(fin)
                default:
                    rail(finger, 12, 5)
                    let tip = SKNode()
                    tip.position.x = 12
                    tip.zRotation = -0.86
                    finger.addChild(tip)
                    rail(tip, 8, 4)
                }
            }
        }
        lamp.size = CGSize(width: 16, height: 16)
        lamp.color = tint
        lamp.colorBlendFactor = 0.75
        lamp.blendMode = .add
        lamp.zPosition = 0.2
        hand.addChild(lamp)
    }

    private func rail(_ parent: SKNode, _ width: CGFloat, _ height: CGFloat) {
        let beam = SKShapeNode(rectOf: CGSize(width: width, height: height), cornerRadius: 2)
        beam.position.x = width / 2
        beam.strokeColor = model.ink.withAlphaComponent(0.65)
        beam.fillColor = metal
        beam.zPosition = -0.1
        parent.addChild(beam)
        let strip = SKSpriteNode(color: model.ink, size: CGSize(width: width * 0.52, height: 1.4))
        strip.position.y = 0.75
        strip.zPosition = 0.05
        beam.addChild(strip)
    }

    func move(_ p: Performance, at t: Double) {
        lamp.alpha = 0.42 + p.energy * 0.56
        if orbital {
            let a = p.flourish + (side == 1 ? 0 : .pi)
            let r = 65 + 12 * p.reach
            root.position = CGPoint(x: cos(a) * r, y: sin(a) * 26 + cos(a) * 14 + p.y)
            root.zPosition = sin(a) > 0 ? 0 : 1.2
            hand.zRotation = t * side
            return
        }
        let wave = side * p.flourish
        root.position = CGPoint(x: side * (model == .pulse ? 49 : 30), y: -14 + p.y * 0.45)
        var angle = -0.60 + p.lift * 0.72
        var bend = 0.84 + p.lift * 0.49 - p.reach * 0.36
        var wrist = 0.08, grip = 0.52 + p.energy * 0.22
        switch model {
        case .pulse: bend += wave; wrist += wave * 1.4
        case .trace: angle += wave; wrist = p.gaze * side
        case .vector: angle = p.lift * 0.65; bend = 0.45; grip = 0.36 + p.energy * 0.35
        case .probe: bend += wave; grip += 0.2 * cos(t * 6)
        case .feint: angle += wave; wrist -= wave * 1.7
        case .mirror: angle += wave * 0.6; bend -= wave
        case .adapt: angle += p.reach * 0.7; wrist = wave; grip += p.reach * 0.3
        case .forecast: bend += wave; wrist = 0.6 + wave
        case .ascend: angle = 0.24 + p.lift * 0.4; bend = 0.5; wrist = 0.1; grip = 0.26
        case .arc, .anomaly: break
        }
        shoulder.zRotation = min(0.72, max(-0.88, angle))
        elbow.zRotation = max(0.35, bend)
        hand.zRotation = wrist
        fingers[0].zRotation = grip
        fingers[1].zRotation = -grip
    }
}

// A short entrance, turn to camera and signature gesture for each opponent.
@MainActor private final class CloseUp: SKScene {
    private let actor = Rival()
    private let model: Model
    private var origin: TimeInterval?
    private let speaking: Bool

    init(_ model: Model, speaking: Bool) {
        self.model = model
        self.speaking = speaking
        super.init(size: CGSize(width: 270, height: 144))
        backgroundColor = .clear
        scaleMode = .aspectFit
        actor.cast(model)
        addChild(actor)
        actor.position = CGPoint(x: 135, y: 72)
    }
    required init?(coder: NSCoder) { fatalError("Programmatic portrait") }

    override func update(_ currentTime: TimeInterval) {
        if origin == nil { origin = currentTime }
        let t = currentTime - (origin ?? currentTime)
        let age = (t + 0.12).truncatingRemainder(dividingBy: 5.5)
        let emotion: Mood
        switch model {
        case .pulse, .trace, .probe: emotion = .pleased
        case .mirror, .arc, .feint: emotion = .impressed
        case .forecast, .anomaly: emotion = .tense
        default: emotion = .determined
        }
        let mood = age < 1.7 ? emotion : nil
        let look = sin(t * 1.9) * 0.64
        var pose = Performance(model, at: t, ball: look, human: look, opponent: look,
                               mood: mood, age: age, duration: 1.7, sinceHit: 2, rally: 3, still: false)
        if speaking {
            pose.roll += sin(t * 5) * 0.05
            pose.lift += 0.18 * sin(t * 4.7)
            pose.y += 1.8 * sin(t * 9)
            pose.energy = 0.6 + 0.4 * sin(t * 12)
        }
        actor.position.x = 135 + pose.x * 0.52
        actor.setScale(1 + 0.035 * sin(t * 1.2))
        actor.perform(pose, at: t, mood: mood, still: false)
    }
}

@MainActor private final class Stage: ObservableObject {
    let scene: CloseUp
    init(_ model: Model, _ speaking: Bool) {
        scene = CloseUp(model, speaking: speaking)
    }
}

@MainActor struct AnimatedRival: View {
    @StateObject private var stage: Stage
    init(model: Model, speaking: Bool) {
        _stage = StateObject(wrappedValue: Stage(model, speaking))
    }
    var body: some View {
        SpriteView(scene: stage.scene, preferredFramesPerSecond: 30, options: [.allowsTransparency])
            .allowsHitTesting(false)
    }
}
