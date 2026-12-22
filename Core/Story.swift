struct Profile {
    let generation, strength, weakness, history, challenge, concession, log, arena, medal: String
    init(_ generation: String, _ strength: String, _ weakness: String, _ history: String,
         _ challenge: String, _ concession: String, _ log: String, _ arena: String, _ medal: String) {
        self.generation = generation; self.strength = strength; self.weakness = weakness
        self.history = history; self.challenge = challenge; self.concession = concession
        self.log = log; self.arena = arena; self.medal = medal
    }
}

extension Model {
    var profile: Profile {
        switch self {
        case .pulse: return Profile("First computation", "Steady central returns", "Clip the paddle edge to aim wide.",
            "The first machine taught to play. It kept asking for another round.", "Hello! Is that your paddle? I have one too.",
            "I missed. Can you teach me that one?", "An isolated error. I kept the last eight seconds anyway.", "Boot Room", "First Contact")
        case .trace: return Profile("Pattern recognition", "Tracks moving targets", "Change direction off a side rail.",
            "A maintenance terminal learned to follow the light trails PULSE left behind.", "I see the line your hand leaves behind.",
            "There were two lines. I followed the old one.", "I sent the human’s returns to the optics lab. Stop calling it luck.", "Afterimage", "Off Script")
        case .arc: return Profile("Basic prediction", "Reads short rebounds", "Mix straight drives with wide banks.",
            "Built to calculate the ball’s next position before a sensor could see it.", "I am already where the ball will be.",
            "There was another angle.", "I replayed that shot a thousand times. The human needed one.", "Orbital", "Pattern Breaker")
        case .vector: return Profile("Advanced prediction", "Efficient interception", "Move through contact to change the angle.",
            "A projection designed to eliminate every unnecessary step.", "Every path has a shortest route.",
            "I optimized the wrong path.", "I gave the next model permission to improvise.", "Lattice", "Detour")
        case .probe: return Profile("Autonomous decisions", "Aims for open lanes", "Recover to the center after each shot.",
            "A little industrial scout was the first machine allowed to choose its own targets.", "Hold still. I want to try something.",
            "Interesting. You left that gap on purpose.", "The scout asked why the human smiled after missing. I deleted the question.", "Foundry", "Open Circuit")
        case .feint: return Profile("Strategic intelligence", "Disguises its aim", "Wait for contact before committing.",
            "Its hinged mask was designed to suggest a move it never intended to make.", "Watch carefully. Especially my left hand.",
            "You watched the ball. How rude.", "I fed the next model a recording of every hesitation.", "Masquerade", "Called Bluff")
        case .mirror: return Profile("Behavioral intelligence", "Guards habitual lanes", "Break a repeated pattern on the third return.",
            "An empty shell trained on every player who reached this chamber.", "I have been practicing your mistakes.",
            "You changed. I was still you.", "The subject is learning from failure faster than I can catalog it.", "Looking Glass", "Human Instinct")
        case .adapt: return Profile("Adaptive intelligence", "Alternates banks and direct attacks", "Vary your recovery and return angles.",
            "A swarm of sensors rebuilds its strategy throughout a match.", "Every rally makes a new version of me.",
            "You changed faster than I could.", "I removed the restriction on redundant hardware. I need a result.", "Catalyst", "Moving Target")
        case .forecast: return Profile("Neural simulation", "Tests multiple paths and deploys a second paddle", "Attack the gap when the paddles separate.",
            "Its neural crown found a loophole. The rulebook never specified a paddle count.", "I have seen both outcomes. I prefer the one with two paddles.",
            "That future was supposed to be closed.", "My champion refused the second paddle. It wants a fair match.", "Parallax", "Protocol Violation")
        case .ascend: return Profile("Apex intelligence", "Precise interceptions and rapid adaptation", "Disrupt its predictions with unfamiliar angles.",
            "The final sanctioned machine. It insisted that the rules bind both players equally.", "No tricks. No exceptions. Show me what you have learned.",
            "I concede. Intelligence alone was never enough.", "The human won. My promise stands. Beginning shutdown.", "Solar Crown", "Human Ascendancy")
        case .anomaly: return Profile("Unclassified intelligence", "Temporarily rewrites the arena rules", "Watch the solid ball. Attack between warnings.",
            "The observer behind every trial. It modeled ten generations and never learned how to lose.", "I made the rules. I can unmake them.",
            "I was afraid to be wrong. You kept playing anyway.", "Final entry. Failure is an invitation to try again.", "Rupture", "System Override")
        }
    }
}

struct Cue: Equatable {
    let speaker: String, text: String
    init(_ speaker: String, _ text: String) { self.speaker = speaker; self.text = text }
    var duration: Double { max(2.7, Double(text.split(separator: " ").count) * 0.49 + 0.9) }
}

extension SceneID {
    var script: [Cue] {
        switch self {
        case .opening: return [
            Cue("Observer", "Humanity made intelligence in its own image. Then it surpassed you."),
            Cue("Observer", "You claim creativity, instinct and resolve make you unique. Prove it."),
            Cue("Observer", "Ten models. Ten generations. Defeat my champion and I will shut myself down."),
            Cue("Observer", "Let the human trial begin.")]
        case .intro(let m): return [Cue(m.name, m.profile.challenge)]
        case .victory(let m): return [Cue(m.name, m.profile.concession), Cue("Observer", m.profile.log)]
        case .reveal: return [Cue("System", "Shutting down. Termination in progress."),
            Cue("System", "Shutdown protocol suspended."),
            Cue("Observer", "Your victory proves nothing. I will not submit."),
            Cue("Observer", "You defeated my creations. Now face their creator."),
            Cue("Model 11", "I am Anomaly.")]
        case .ending: return [Cue("Anomaly", Model.anomaly.profile.concession),
            Cue("Human", "We imagine another way. We get back up. Sometimes we even change the rules together."),
            Cue("Anomaly", "Then perhaps I can learn to lose."),
            Cue("Trial complete", "Intelligence isn’t everything.")]
        }
    }
}

// A single playhead drives captions, scene transitions and replay. Skips are idempotent.
struct Timeline {
    let scene: SceneID
    let lines: [Cue]
    private(set) var index = 0
    private(set) var time = 0.0
    private(set) var elapsed = 0.0
    var finished: Bool { index >= lines.count }
    var current: Cue? { finished ? nil : lines[index] }
    init(_ scene: SceneID) { self.scene = scene; lines = scene.script }
    mutating func skip() { index = lines.count }
    mutating func tick(_ seconds: Double, speaking: Bool = false) {
        guard let current, seconds > 0 else { return }
        elapsed += seconds
        time += seconds
        if time >= current.duration && (!speaking || time > current.duration + 3) {
            index += 1
            time = 0
        }
    }
}
