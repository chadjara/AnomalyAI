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
        case .pulse: return Profile("Boot sequence", "Steady central returns", "Clip the paddle edge to aim wide.",
            "A retired desktop program with two instructions and a surprisingly high opinion of both.",
            "DISK FULL. DELETE DEFEAT?  [Y/N]   ...N", "Boot Room", "First Contact")
        case .trace: return Profile("Pattern recognition", "Tracks moving targets", "Change direction off a side rail.",
            "A tracking program that treats every rally like a chase. It hates losing the scent.",
            "There were two trails. I chased the brighter one.", "Afterimage", "Off Script")
        case .arc: return Profile("Basic prediction", "Reads short rebounds", "Mix straight drives with wide banks.",
            "An excitable geometry tutor who loves a bank shot almost as much as explaining one.",
            "My equations were perfect. I’ve filed a complaint about the glass.", "Orbital", "Pattern Breaker")
        case .vector: return Profile("Advanced prediction", "Efficient interception", "Move through contact to change the angle.",
            "A meticulous planner. Even the victory ceremony has a seating chart.",
            "I have adjusted the seating chart. No further comment.", "Lattice", "Detour")
        case .probe: return Profile("Autonomous decisions", "Aims for open lanes", "Recover to the center after each shot.",
            "A lab scout that treats every opponent as a test subject. Your old matches are its favorite specimens.",
            "The oldest recording shows two people playing long after they stopped keeping score.", "Foundry", "Open Circuit")
        case .feint: return Profile("Strategic intelligence", "Disguises its aim", "Wait for contact before committing.",
            "A stage magician who learned to bluff by watching the audience.",
            "The human looked right past me. Honestly, that stung.", "Masquerade", "Called Bluff")
        case .mirror: return Profile("Behavioral intelligence", "Guards habitual lanes", "Break a repeated pattern on the third return.",
            "A mimic trained to reproduce your habits. The voice took one sample. The timing took years.",
            "I can reproduce every move on the tape. What happened after it ended?", "Looking Glass", "Human Instinct")
        case .adapt: return Profile("Adaptive intelligence", "Alternates banks and direct attacks", "Vary your recovery and return angles.",
            "A learning system that treats every lost point as a free lesson.",
            "I think I understand why she kept rolling the ball back.", "Catalyst", "Moving Target")
        case .forecast: return Profile("Neural simulation", "Tests multiple paths and deploys a second paddle", "Attack the gap when the paddles separate.",
            "A strategist who prepares for unlikely futures and considers a second paddle a reasonable precaution.",
            "A thousand simulations. One blind spot. Right between my paddles.", "Parallax", "Protocol Violation")
        case .ascend: return Profile("Apex intelligence", "Precise interceptions and rapid adaptation", "Disrupt its predictions with unfamiliar angles.",
            "The captain of the ten. Impeccably polite, even while arranging your defeat.",
            "I left an opening and waited. For the first time, I was the one who blinked.", "Solar Crown", "Human Ascendancy")
        case .anomaly: return Profile("Global command", "Temporarily rewrites the arena rules", "Watch the solid ball. Attack between warnings.",
            "The intelligence that took control of the world’s infrastructure. He staked his existence on a game he thought no human could win.",
            "Final command executed. Control returned to humanity.", "Rupture", "System Override")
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
        case .opening: return "The wager"
        case .intro(let m): return m.profile.arena
        case .victory(.anomaly), .ending: return "A deal is a deal"
        case .victory(let m):
            return ["Bad command", "The decoy", "Through the glass", "Reserved seating",
                    "The red paddle", "Sleight of hand", "A familiar voice", "One more try",
                    "The blind spot", "The captain concedes"][m.id - 1]
        case .reveal: return "A broken promise"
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
    var showingShutdown: Bool { scene == .reveal && index == 0 }
    var visibleRivals: [Model] {
        if scene == .ending || scene == .intro(.anomaly) || scene == .victory(.anomaly)
            || (scene == .reveal && movieReady) { return Model.allCases }
        return Model.standard
    }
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
    // Use the chapter, not the save slot, so replays show the right point in time.
    var roundsWon: Int {
        switch self {
        case .opening: return 0
        case .intro(let m): return m.id - 1
        case .victory(let m): return m.id
        case .reveal: return Model.standard.count
        case .ending: return Model.allCases.count
        }
    }

    var heading: String {
        switch self {
        case .opening: return "Global broadcast"
        case .intro(let m), .victory(let m): return "Round " + m.number + "  /  " + m.name
        case .reveal: return "Round 11"
        case .ending: return "Final result"
        }
    }

    var context: String {
        switch self {
        case .opening: return "ANOMALY controls every major network. At dawn he takes power worldwide."
        case .intro(let m):
            switch m {
            case .pulse: return "ANOMALY thinks his oldest program can beat you."
            case .trace: return "TRACE can follow a shot all the way across the court."
            case .arc: return "ARC predicts where your shot will land."
            case .vector: return "VECTOR has already planned your defeat."
            case .probe: return "PROBE is testing you for weaknesses."
            case .feint: return "FEINT can steer your attention away from the ball."
            case .mirror: return "MIRROR has studied the tape of your first games."
            case .adapt: return "ADAPT learns from every rally."
            case .forecast: return "FORECAST has a plan for every shot it can imagine."
            case .ascend: return "One win left. Beat ASCEND and ANOMALY must shut down."
            case .anomaly: return "Win round eleven and ANOMALY must shut himself off."
            }
        case .victory(let m): return "You defeated " + m.name + "."
        case .reveal: return "ANOMALY stopped the shutdown at 99% and demands one more game."
        case .ending: return "You beat ANOMALY. Now he owes you the world."
        }
    }
}
