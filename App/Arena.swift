import SpriteKit

// SwiftUI observes only score and phase changes, never a frame-by-frame position stream.
struct Readout: Equatable {
    let phase: Match.Phase
    let score: Score
    let paused: Bool
    let effect: Intrusion?

    init(_ match: Match) {
        phase = match.phase
        score = match.score
        paused = match.paused
        effect = match.effect
    }
}

final class Arena: SKScene {
    private(set) var match = Match()
    var onChange: ((Readout) -> Void)?
    var options = Preferences() {
        didSet { if !options.sound { feedback.stop() } }
    }
    var systemReduced = false
    private var minimal: Bool { options.reduced || options.motion || systemReduced }
    private let room = SKSpriteNode(imageNamed: "court")
    private let backup = SKSpriteNode(imageNamed: "pulse")
    private let decoy = SKSpriteNode(imageNamed: "orb")
    private let shade = SKSpriteNode(color: .black, size: CGSize(width: 390, height: 270))
    private let shards = (0..<12).map { _ in SKSpriteNode(color: .cyan, size: .zero) }
    private let halo = SKSpriteNode(imageNamed: "reflection")
    private var selected = Model.pulse
    private var skin = Campaign()
    private let feedback = Feedback()
    private let robot = SKSpriteNode(imageNamed: "pulse-normal")
    private var faces = ["normal","happy","blink","oops"].map { SKTexture(imageNamed: "pulse-" + $0) }
    private let human = SKSpriteNode(imageNamed: "human")
    private let pulse = SKSpriteNode(imageNamed: "pulse")
    private let ball = SKSpriteNode(imageNamed: "orb")
    private let lamps = [SKSpriteNode(imageNamed: "reflection"), SKSpriteNode(imageNamed: "reflection")]
    private let shadows = (0..<3).map { _ in SKSpriteNode(imageNamed: "shadow") }
    private let trail = (0..<8).map { _ in SKSpriteNode(imageNamed: "orb") }
    private let effects = SKNode()
    private var previousTime: TimeInterval?
    private var lastTrail = 0.0
    private var reaction = Reaction()
    private let expression = Expression()
    private var returnedAt = -1.0
    private var activeTouch: UITouch?
    private var origin = 0.0, anchor = 0.5
    private var aspect = 1.0

    override init(size: CGSize) {
        super.init(size: size)
        scaleMode = .fill
        isUserInteractionEnabled = true
        addChild(backup)
        backup.zPosition = 5
        backup.color = .systemOrange
        backup.colorBlendFactor = 0.72
        addChild(decoy)
        decoy.zPosition = 4
        decoy.alpha = 0.45
        decoy.color = .systemOrange
        decoy.colorBlendFactor = 0.84
        addChild(shade)
        shade.position = CGPoint(x: 195, y: 402)
        shade.zPosition = 1.5
        shade.alpha = 0.5
        for shard in shards {
            addChild(shard)
            shard.zPosition = 1.6
            shard.alpha = 0.27
        }
        addChild(halo)
        halo.position = CGPoint(x: 195, y: 606)
        halo.size = CGSize(width: 300, height: 172)
        halo.zPosition = 0.5
        halo.blendMode = .add
        room.size = size
        room.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(room)
        robot.position = CGPoint(x: 195, y: 625)
        robot.zPosition = 1
        addChild(robot)
        expression.attach(to: robot, in: self)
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
        ball.name = "matchBall"
        ball.zPosition = 6
        drawMatch()
    }

    required init?(coder aDecoder: NSCoder) { fatalError("Programmatic scene only") }

    func configure(_ model: Model, skin: Campaign) {
        selected = model
        expression.configure(model)
        reaction = Reaction()
        returnedAt = -1
        self.skin = skin
        ball.color = skin.ballColor.ink
        ball.colorBlendFactor = skin.ballColor == .white ? 0 : 1
        let stage = skin.court == 0 ? model.id : skin.court
        room.texture = SKTexture(imageNamed: stage == 1 ? "court" : "court\(stage).jpg")
        faces = model == .pulse ? ["normal","happy","blink","oops"].map { SKTexture(imageNamed: "pulse-" + $0) }
                                 : [SKTexture(imageNamed: model.asset)]
        halo.color = model.ink
        halo.colorBlendFactor = 0.92
        for (node, id) in [(human,skin.paddle),(pulse,model.id)] {
            node.color = Model(rawValue: id)?.ink ?? .white
            node.colorBlendFactor = id > 0 ? 0.44 : 0
        }
        for node in trail {
            node.color = Model(rawValue: skin.trail)?.ink ?? .white
            node.colorBlendFactor = skin.trail > 0 ? 0.8 : 0
        }
        feedback.select(model)
        match = Match(model: model)
        drawMatch()
        onChange?(Readout(match))
    }

    func stop() {
        match.pause()
        feedback.stop()
        activeTouch = nil
        isPaused = true
        effects.removeAllChildren()
    }

    func begin() {
        feedback.stop()
        match = Match(model: selected)
        match.start()
        feedback.music(options)
        previousTime = nil
        activeTouch = nil
        reaction = Reaction()
        returnedAt = -1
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
        drawMatch()
        isPaused = true
        onChange?(Readout(match))
    }

    func resumeGame() {
        previousTime = nil
        match.resume()
        feedback.music(options)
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
            let edge = abs(match.ball.x - match.human) > Court.halfWidth * 0.78
            if let mood = reaction.react(event, score: match.score, rally: match.rally,
                                         edge: edge, now: match.elapsed) {
                feedback.respond(mood, at: match.elapsed, options: options)
            }
            switch event {
            case .hit(let side):
                if side == .pulse { returnedAt = match.elapsed }
                spark(count: 8)
            case .wall: spark(count: 4)
            default: break
            }
        }
        drawMatch()
        let after = Readout(match)
        if before.effect == nil, after.effect != nil { feedback.warn(options) }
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
        let mood = reaction.active(at: now)
        let blink = !minimal && now.truncatingRemainder(dividingBy: 3.7) > 3.55
        let recoil = minimal ? 0 : max(0, 1 - (now - returnedAt) * 4)
        let face = mood.map { $0.isBright ? 1 : 3 } ?? (recoil > 0 ? 1 : blink ? 2 : 0)
        robot.texture = faces.count == 1 ? faces[0] : faces[face]
        let order = Double(selected.id)
        let h = min(126, (selected == .pulse ? 120 : 103 + order * 2) * min(1, aspect))
        let w = selected == .pulse ? h * 180 / 132 : h
        let bob = minimal ? 0 : sin(now * (1.2 + order * 0.21))
        let age = now - reaction.started
        let strength = minimal || mood == nil ? 0 : max(0, 1 - age / reaction.duration)
        let gaze = match.ball.x * 2 - 1
        var lift = 0.0, tilt = 0.0
        switch mood {
        case .pleased, .triumphant: lift = 13 * abs(sin(age * 9)); tilt = 0.16
        case .surprised: lift = -8; tilt = sin(age * 22) * 0.22
        case .determined, .beaten: lift = -10; tilt = -0.12
        case .impressed: lift = 6; tilt = -0.23
        case .tense: tilt = sin(age * 15) * 0.09
        case nil: break
        }
        let kick = recoil * 4 + strength * (mood == .surprised ? -6 : 5)
        robot.size = CGSize(width: (w + kick) / max(0.8, aspect), height: h + kick)
        robot.position.x = minimal ? 195 : 195 + (match.opponent - 0.5) * (selected == .mirror ? 62 : 25)
        robot.position.y = 625 + (order < 3 ? 2 : 4) * bob + lift * strength
        robot.zRotation = minimal ? 0 : (selected == .arc ? bob * 0.28 : -gaze * 0.06) + tilt * strength
        robot.color = face == 3 ? .darkGray : selected.ink
        robot.colorBlendFactor = selected == .pulse ? 0 : face == 3 ? 0.35 : face == 1 ? 0.22 : 0
        halo.alpha = 0.25 + bob * 0.1 + strength * 0.36
        expression.display(selected, reaction: reaction, at: now, robot: robot,
                           gaze: gaze, minimal: minimal, warning: match.effect != nil)
        room.color = .black
        room.colorBlendFactor = options.contrast ? 0.34 : 0.08
        backup.isHidden = match.backup == nil
        if let x = match.backup {
            let y = Court.depth - Court.inset
            backup.position = Court.project(x,y)
            backup.size = CGSize(width: Court.width(y) * Match.backupWidth * 2,
                                 height: Court.project(0,y + Court.cap).y - Court.project(0,y - Court.cap).y)
        }
        for (i, node) in [human, pulse].enumerated() {
            let y = i == 0 ? Court.inset : Court.depth - Court.inset
            let width = Court.width(y) * 2 * (i == 0 ? Court.halfWidth : match.enemyWidth)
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
        let safe = options.quietVisuals || systemReduced
        shade.isHidden = safe || match.effect != .blackout
        ball.alpha = match.effect == .ghost && !safe ? 0.64 : 1
        decoy.isHidden = safe || match.effect != .decoy
        decoy.size = ball.size
        decoy.position = Court.project(1 - b.x, b.y)
        let pixel = match.effect == .pixels
        for (i, shard) in shards.enumerated() {
            shard.isHidden = safe || !(pixel || match.effect == .glitch)
            if !shard.isHidden {
                shard.size = pixel ? CGSize(width: 17, height: 17) : CGSize(width: 85, height: 2)
                shard.position = CGPoint(x: 195 + sin(now * 2 + Double(i)*5) * 96, y: Double(240 + i * 23))
            }
        }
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
