// Presentation only. Match events and direct greetings never affect play.
enum Mood: Int {
    case pleased, surprised, determined, impressed, tense, triumphant, beaten, greeting
    var isBright: Bool { self == .pleased || self == .triumphant || self == .impressed || self == .greeting }
}

extension Model {
    func response(_ mood: Mood) -> String {
        let lines: [String]
        switch self {
        case .pulse: lines = ["Point saved.", "Error!", "Retry.", "Valid input.", "Last bit.", "Game over.", "Divide by zero.", "Ready."]
        case .trace: lines = ["Caught you!", "Lost you!", "On your trail.", "Slippery!", "No escape.", "End of trail.", "You got away.", "Found you."]
        case .arc: lines = ["As plotted.", "Wrong angle!", "Recalculating.", "Great bank!", "One bounce.", "Called it!", "Off the chart.", "Mind the orbit!"]
        case .vector: lines = ["Efficient.", "Wasteful.", "Correcting.", "Elegant.", "One move.", "Optimal.", "My seat, then.", "Be brief."]
        case .probe: lines = ["Confirmed!", "Curious.", "Next test.", "Fascinating.", "Final test.", "Case closed.", "Inconclusive.", "A volunteer!"]
        case .feint: lines = ["Fooled you.", "I meant that.", "Watch left.", "You saw it!", "No tricks.", "Fell for it.", "Fair enough.", "Made you look!"]
        case .mirror: lines = ["Look familiar?", "That was new.", "My turn.", "Show me again.", "Even now.", "Just like you.", "All your own.", "Tap, tap."]
        case .adapt: lines = ["That works.", "A flaw!", "Changing up.", "I'll keep that.", "Final draft.", "Lesson learned.", "Still learning.", "New input!"]
        case .forecast: lines = ["As foreseen.", "Unlikely!", "Plans change.", "An outlier!", "Too close.", "As expected.", "I was wrong.", "Saw that coming."]
        case .ascend: lines = ["By design.", "A surprise.", "Steady now.", "Well played.", "Make it count.", "As I intended.", "I concede.", "You may begin."]
        case .anomaly: lines = ["Kneel.", "Impossible!", "My rules.", "Clever human.", "I cannot lose.", "The world is mine.", "I gave my word.", "You dare?"]
        }
        return lines[mood.rawValue]
    }
}

struct Reaction {
    private(set) var mood: Mood?
    private(set) var started = 0.0
    private(set) var duration = 0.0
    private var lastPoint: Side?
    private var lastLine = -10.0

    mutating func greet(at now: Double) -> Bool {
        guard now - lastLine >= 5 else { return false }
        mood = .greeting
        started = now
        duration = 1.65
        lastLine = now
        return true
    }

    mutating func react(_ event: Match.Event, score: Score, rally: Int,
                        edge: Bool, now: Double) -> Mood? {
        let next: Mood
        switch event {
        case .won(let side): next = side == .human ? .beaten : .triumphant
        case .point(let side):
            if score.isTiebreak { next = .tense }
            else if side == .pulse { next = .pleased }
            else { next = lastPoint == side ? .determined : .surprised }
            lastPoint = side
        case .hit(.human) where (edge || rally >= 6) && now - lastLine > 6:
            next = .impressed
        default: return nil
        }
        mood = next
        duration = next == .impressed ? 1.15 : 1.55
        started = now
        lastLine = now
        return next
    }

    func active(at now: Double) -> Mood? { now - started < duration ? mood : nil }
}
