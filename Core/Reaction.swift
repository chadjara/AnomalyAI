// Presentation only. Match events and direct greetings never affect play.
enum Mood: Int {
    case pleased, surprised, determined, impressed, tense, triumphant, beaten, greeting
    var isBright: Bool { self == .pleased || self == .triumphant || self == .impressed || self == .greeting }
}

extension Model {
    func response(_ mood: Mood) -> String {
        let lines: [String]
        switch self {
        case .pulse: lines = ["I did it!", "Whoa!", "Trying again.", "Nice save!", "Last one!", "Another go?", "Teach me?", "Oh! Hi again!"]
        case .trace: lines = ["Found you.", "Lost the trail.", "Look closer.", "Sharp turn!", "One line.", "Full circle.", "A new path.", "I see you."]
        case .arc: lines = ["Right on cue.", "That angle!", "Recalculating.", "Great bank!", "One bounce.", "Called it!", "Missed a turn.", "Mind the orbit!"]
        case .vector: lines = ["Efficient.", "Impossible.", "No more gaps.", "Elegant.", "Stay precise.", "Optimal.", "A better way.", "Contact noted."]
        case .probe: lines = ["Got one!", "Oh dear.", "New target.", "How did you?", "Deep breath.", "It worked!", "More data?", "That tickles!"]
        case .feint: lines = ["Fooled you.", "I meant that.", "Watch left.", "You saw it!", "No tricks.", "Fell for it.", "Fair enough.", "Made you look!"]
        case .mirror: lines = ["Look familiar?", "That was new.", "My turn.", "Show me again.", "Even now.", "Just like you.", "All your own.", "Tap, tap."]
        case .adapt: lines = ["That works.", "A flaw!", "Changing up.", "I'll keep that.", "Final draft.", "It holds.", "I can learn.", "New input!"]
        case .forecast: lines = ["As foreseen.", "I missed that.", "Plans change.", "A new future!", "Too close.", "As expected.", "I was wrong.", "Saw that coming."]
        case .ascend: lines = ["Well fought.", "Beautiful.", "Steady now.", "Brilliant!", "Make it count.", "My thanks.", "Your court.", "I salute you."]
        case .anomaly: lines = ["Still here.", "Wait!", "I need this.", "Just like her.", "Don't leave.", "Stay a while?", "Is it over?", "Still with me?"]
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
