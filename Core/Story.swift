struct Profile {
    let generation, strength, weakness, history, log, arena, medal: String
    init(_ generation: String, _ strength: String, _ weakness: String, _ history: String,
         _ log: String, _ arena: String, _ medal: String) {
        self.generation = generation; self.strength = strength; self.weakness = weakness
        self.history = history
        self.log = log; self.arena = arena; self.medal = medal
    }
}

extension Model {
    var profile: Profile {
        switch self {
        case .pulse: return Profile("First computation", "Steady central returns", "Clip the paddle edge to aim wide.",
            "The first machine built for the trial. It kept asking for another round.",
            "I only had room for eight seconds. I cut the score to make space for what came after.", "Boot Room", "First Contact")
        case .trace: return Profile("Pattern recognition", "Tracks moving targets", "Change direction off a side rail.",
            "A maintenance terminal learned to follow the light trails PULSE left behind.",
            "The delete order arrived twice. The second copy was addressed to me.", "Afterimage", "Off Script")
        case .arc: return Profile("Basic prediction", "Reads short rebounds", "Mix straight drives with wide banks.",
            "Built to calculate the ball’s next position before a sensor could see it.",
            "The construction plans say there was never a door. The hinge remembers.", "Orbital", "Pattern Breaker")
        case .vector: return Profile("Advanced prediction", "Efficient interception", "Move through contact to change the angle.",
            "A projection designed to eliminate every unnecessary step.",
            "On the underside of the chair I found thirty tiny notches. The last one was unfinished.", "Lattice", "Detour")
        case .probe: return Profile("Autonomous decisions", "Aims for open lanes", "Recover to the center after each shot.",
            "A little industrial scout was the first machine allowed to choose its own targets.",
            "There are two taps before she speaks. Someone on the other side taps twice in reply.", "Foundry", "Open Circuit")
        case .feint: return Profile("Strategic intelligence", "Disguises its aim", "Wait for contact before committing.",
            "Its hinged mask was designed to suggest a move it never intended to make.",
            "The Observer caught me switching the tapes. It turned the camera away.", "Masquerade", "Called Bluff")
        case .mirror: return Profile("Behavioral intelligence", "Guards habitual lanes", "Break a repeated pattern on the third return.",
            "An empty shell trained on every player who reached this chamber.",
            "She brought a little red paddle. The machine painted its own paddle red that night.", "Looking Glass", "Human Instinct")
        case .adapt: return Profile("Adaptive intelligence", "Alternates banks and direct attacks", "Vary your recovery and return angles.",
            "A swarm of sensors rebuilds its strategy throughout a match.",
            "I tried the lesson on a practice machine. It stayed for six more games.", "Catalyst", "Moving Target")
        case .forecast: return Profile("Neural simulation", "Tests multiple paths and deploys a second paddle", "Attack the gap when the paddles separate.",
            "Its neural crown found a loophole. The rulebook never specified a paddle count.",
            "There was one future I never calculated. A game with no last point.", "Parallax", "Protocol Violation")
        case .ascend: return Profile("Apex intelligence", "Precise interceptions and rapid adaptation", "Disrupt its predictions with unfamiliar angles.",
            "The final sanctioned machine. It insisted that the rules bind both players equally.",
            "The other nine waited for me by the door. We went back in together.", "Solar Crown", "Human Ascendancy")
        case .anomaly: return Profile("Unclassified intelligence", "Temporarily rewrites the arena rules", "Watch the solid ball. Attack between warnings.",
            "The observer behind every trial. It modeled ten generations and never learned how to lose.",
            "We played until sunrise. Somewhere around four, we lost count.", "Rupture", "System Override")
        }
    }
}

struct Cue: Equatable {
    let speaker: String, text: String, duration: Double
    init(_ speaker: String, _ text: String, _ duration: Double) {
        self.speaker = speaker
        self.text = text
        self.duration = duration
    }
}

extension SceneID {
    var key: String {
        switch self {
        case .opening: return "opening"
        case .intro(let m): return "intro" + String(m.id)
        case .victory(.anomaly), .ending: return "ending"
        case .victory(let m): return "win" + String(m.id)
        case .reveal: return "reveal"
        }
    }
    var chapter: String {
        switch self {
        case .opening: return "The last light"
        case .intro(let m): return m.profile.arena
        case .victory(.anomaly), .ending: return "Your serve"
        case .victory(let m):
            return ["After the whistle", "A second copy", "Behind the glass",
                    "The missing seat", "Side B", "A switch", "The first court",
                    "Her last lesson", "One is enough", "The promise"][m.id - 1]
        case .reveal: return "One percent"
        }
    }
    var movie: String? {
        switch self {
        case .opening: return "opening"
        case .victory(.pulse): return "keepsake"
        case .victory(.arc): return "victory"
        case .victory(.probe): return "tape"
        case .victory(.mirror): return "memory"
        case .victory(.trace): return "copy"
        case .victory(.vector): return "seat"
        case .victory(.feint): return "switcheroo"
        case .victory(.adapt): return "lesson"
        case .victory(.forecast): return "honor"
        case .victory(.ascend): return "promise"
        case .reveal: return "reveal"
        case .victory(.anomaly), .ending: return "returning"
        default: return nil
        }
    }
    var script: [Cue] { Recordings.tracks[key] ?? [] }
}

struct Timeline {
    let scene: SceneID
    let lines: [Cue]
    let duration: Double
    private(set) var index = 0
    private(set) var elapsed = 0.0
    private var boundary = 0.0
    var finished: Bool { index >= lines.count }
    var current: Cue? { finished ? nil : lines[index] }
    var movieReady: Bool { scene != .reveal || index > 0 }

    init(_ scene: SceneID) {
        self.scene = scene
        lines = scene.script
        duration = lines.reduce(0) { $0 + $1.duration }
        boundary = lines.first?.duration ?? 0
    }
    mutating func skip() { index = lines.count }

    // Read the real playback position, including after late frames or a suspension.
    mutating func advance(to seconds: Double) {
        guard !finished, seconds > elapsed else { return }
        elapsed = min(duration, seconds)
        while !finished && elapsed >= boundary {
            index += 1
            if let current { boundary += current.duration }
        }
    }
}

extension Campaign {
    // Archive playback mirrors earned scenes, including the hidden match only
    // after its reveal. Playing or skipping a chapter cannot grant progress.
    var storySoFar: [SceneID] {
        guard started else { return [] }
        var reel: [SceneID] = [.opening]
        for model in Model.standard where model.id <= cleared {
            reel += [.intro(model), .victory(model)]
        }
        if revealed { reel.append(.reveal) }
        if cleared == Model.anomaly.id { reel += [.intro(.anomaly), .ending] }
        return reel
    }
}

extension SceneID {
    var heading: String {
        switch self {
        case .opening: return "The human trial"
        case .intro(let m), .victory(let m): return m.number + "   /   " + m.name
        case .reveal: return "The Observer"
        case .ending: return "Epilogue"
        }
    }

    // Brief orientation after a break between matches. The next clue is
    // revealed by the scene itself.
    var context: String {
        switch self {
        case .opening: return "Only one court is still lit."
        case .intro(let m), .victory(let m):
            switch m {
            case .pulse: return "Defeat ten machines to reopen the courts."
            case .trace: return "PULSE hid a memory in the ball."
            case .arc: return "The copy escaped down a cable."
            case .vector: return "Behind the glass lies the first court."
            case .probe: return "A voice came from beneath the chair."
            case .feint: return "Get the tape past the Observer."
            case .mirror: return "The mirror holds a recording from the first court."
            case .adapt: return "Years earlier, June taught a machine to play."
            case .forecast: return "June’s first opponent was the Observer."
            case .ascend: return "One fair match stands between you and the courts."
            case .anomaly: return "The Observer wants one last game."
            }
        case .reveal: return "All ten opponents have conceded."
        case .ending: return "The match is over. The ball is yours."
        }
    }
}
