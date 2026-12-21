import SpriteKit

// SwiftUI observes only score and phase changes, never a frame-by-frame position stream.
struct Readout: Equatable {
    let phase: Match.Phase
    let score: Score
    let paused: Bool

    init(_ match: Match) {
        phase = match.phase
        score = match.score
        paused = match.paused
    }
}

final class Arena: SKScene {
    private(set) var match = Match()
    var onChange: ((Readout) -> Void)?
    var options = Preferences()
    var systemReduced = false
    private var minimal: Bool { options.reduced || systemReduced }
    private let feedback = Feedback()
    private let robot = SKSpriteNode(imageNamed: "pulse-normal")
    private let faces = ["normal","happy","blink","oops"].map { SKTexture(imageNamed: "pulse-" + $0) }
    private let human = SKSpriteNode(imageNamed: "human")
    private let pulse = SKSpriteNode(imageNamed: "pulse")
    private let ball = SKSpriteNode(imageNamed: "orb")
    private let lamps = [SKSpriteNode(imageNamed: "reflection"), SKSpriteNode(imageNamed: "reflection")]
    private let shadows = (0..<3).map { _ in SKSpriteNode(imageNamed: "shadow") }
    private let trail = (0..<8).map { _ in SKSpriteNode(imageNamed: "orb") }
    private let effects = SKNode()
    private var previousTime: TimeInterval?
    private var lastTrail = 0.0
    private var reactionUntil = 0.0
    private var activeTouch: UITouch?
    private var origin = 0.0, anchor = 0.5
    private var aspect = 1.0

    override init(size: CGSize) {
        super.init(size: size)
        scaleMode = .fill
        isUserInteractionEnabled = true
        let room = SKSpriteNode(imageNamed: "court")
        room.size = size
        room.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(room)
        robot.position = CGPoint(x: 195, y: 625)
        robot.zPosition = 1
        addChild(robot)
        for node in shadows + lamps + trail + [human, pulse, ball] {
            addChild(node)
            node.zPosition = 2
        }
        for node in lamps + trail { node.blendMode = .add }
        for node in trail { node.isHidden = true; node.zPosition = 3 }
        effects.zPosition = 4
        addChild(effects)
        human.zPosition = 5
        pulse.zPosition = 5
        ball.zPosition = 6
        drawMatch()
    }

    required init?(coder aDecoder: NSCoder) { fatalError("Programmatic scene only") }

    func begin() {
        feedback.stop()
        match = Match()
        match.start()
        previousTime = nil
        activeTouch = nil
        reactionUntil = 0
        lastTrail = 0
        effects.removeAllChildren()
        isPaused = false
        drawMatch()
        onChange?(Readout(match))
    }

    func pauseGame() {
        match.pause()
        guard match.paused else { return }
        feedback.stop()
        activeTouch = nil
        effects.removeAllChildren()
        isPaused = true
        onChange?(Readout(match))
    }

    func resumeGame() {
        previousTime = nil
        match.resume()
        isPaused = false
        onChange?(Readout(match))
    }

    override func update(_ currentTime: TimeInterval) {
        if let bounds = view?.bounds, bounds.height > 0 {
            aspect = (bounds.width / size.width) / (bounds.height / size.height)
        }
        let before = Readout(match)
        let dt = previousTime.map { currentTime - $0 } ?? 0
        previousTime = currentTime
        match.advance(dt)
        for event in match.events {
            feedback.play(event, options: options)
            switch event {
            case .hit(let side):
                if side == .pulse { reactionUntil = match.elapsed + 0.22 }
                spark(count: 8)
            case .wall: spark(count: 4)
            default: break
            }
        }
        drawMatch()
        let after = Readout(match)
        if after != before { onChange?(after) }
        if match.score.winner != nil { isPaused = true }
    }

    private func spark(count: Int) {
        guard !minimal else { return }
        let position = Court.project(match.ball.x, match.ball.y)
        for index in 0..<count {
            let dot = SKSpriteNode(color: .white, size: CGSize(width: 2, height: 2))
            dot.position = position
            effects.addChild(dot)
            let angle = Double(index) * 2 * .pi / Double(count)
            dot.run(.sequence([.group([
                .moveBy(x: 22 * cos(angle), y: 22 * sin(angle), duration: 0.19),
                .fadeOut(withDuration: 0.19)
            ]), .removeFromParent()]))
        }
    }

    private func drawMatch() {
        let now = match.elapsed
        let face: Int
        switch match.phase {
        case .point(let side), .finished(let side): face = side == .human ? 3 : 1
        default:
            face = now < reactionUntil ? 1 :
                (!minimal && now.truncatingRemainder(dividingBy: 3.7) > 3.55 ? 2 : 0)
        }
        robot.texture = faces[face]
        let h = min(128, 122 * aspect)
        robot.size = CGSize(width: h * 180 / 132 / max(0.85, aspect), height: h)
        robot.position.x = minimal ? 195 : 195 + (match.opponent - 0.5) * 25
        robot.position.y = 625 + (minimal ? 0 : 2 * sin(now * 3))
        robot.zRotation = minimal ? 0 : (0.5 - match.ball.x) * 0.12
        for (i, node) in [human, pulse].enumerated() {
            let y = i == 0 ? Court.inset : Court.depth - Court.inset
            let width = Court.width(y) * 2 * Court.halfWidth
            let height = Court.project(0, y + Court.cap).y - Court.project(0, y - Court.cap).y
            node.size = CGSize(width: width, height: height)
            node.position = Court.project(i == 0 ? match.human : match.opponent, y)
            shadows[i].size = CGSize(width: width * 1.25, height: height * 1.8)
            shadows[i].position = CGPoint(x: node.position.x, y: node.position.y - 5)
            lamps[i].size = CGSize(width: width * 1.45, height: height * 2.5)
            lamps[i].position = CGPoint(x: node.position.x, y: node.position.y - 10)
            lamps[i].alpha = minimal ? 0.16 : 0.32 + 0.08 * sin(now * 4)
        }
        let b = match.ball
        let visible = match.phase == .live || match.phase == .serving || match.phase == .ready
        ball.isHidden = !visible
        shadows[2].isHidden = !visible
        if match.phase != .live || minimal {
            for node in trail { node.isHidden = true }
        } else if now - lastTrail >= 0.014 {
            lastTrail = now
            for i in trail.indices.reversed() {
                let source = i == 0 ? ball : trail[i - 1]
                let node = trail[i]
                node.position = source.position
                node.isHidden = source.isHidden
                node.size = CGSize(width: source.size.width * 0.9, height: source.size.height * 0.9)
                node.alpha = 0.46 - 0.052 * Double(i)
            }
        }
        let diameter = Court.radius * Court.width(b.y) * 2
        ball.position = Court.project(b.x, b.y)
        ball.size = CGSize(width: diameter * 3, height: diameter * 3 * aspect)
        shadows[2].size = CGSize(width: diameter * 2, height: diameter)
        shadows[2].position = CGPoint(x: ball.position.x, y: ball.position.y - diameter * 0.66)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard activeTouch == nil, !match.paused, match.score.winner == nil, match.phase != .ready,
              let touch = touches.first(where: { $0.location(in: self).y <= Court.project(0, Court.depth / 2).y }) else { return }
        activeTouch = touch
        origin = touch.location(in: self).x
        anchor = match.human
        match.target = anchor
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = activeTouch, touches.contains(touch) else { return }
        let x = touch.location(in: self).x
        match.target = Court.drag(start: anchor, delta: x - origin, sensitivity: options.sensitivity)
        if match.target == Court.halfWidth || match.target == 1 - Court.halfWidth {
            origin = x
            anchor = match.target
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        if let touch = activeTouch, touches.contains(touch) { activeTouch = nil }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        touchesEnded(touches, with: event)
    }
}
