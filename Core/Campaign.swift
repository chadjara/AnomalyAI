import Foundation

enum Mode { case story, practice }
enum BallColor: String, CaseIterable {
    case white, cyan, mint, lime, yellow, coral, pink, violet
}

enum SceneID: Equatable {
    case opening, intro(Model), victory(Model), reveal, ending
    var subject: Model? {
        switch self {
        case .opening: return nil
        case .intro(let m), .victory(let m): return m
        case .reveal, .ending: return .anomaly
        }
    }
}

struct Campaign: Codable, Equatable {
    private(set) var cleared = 0
    private(set) var revealed = false
    private(set) var flawless = false
    private(set) var started = false
    // A pre-wager save keeps its roster and sees the new opening once on Continue.
    private var sawTenRoundWager: Bool?
    var needsWager: Bool { !revealed && sawTenRoundWager != true }
    private(set) var victories = 0
    private(set) var bestRally = 0
    var paddle = 0, trail = 0, court = 0
    // Older campaign.v1 saves have no ball color. An unknown shade should
    // fall back to white without invalidating the player's unlocks.
    private var ballShade: String?
    var ballColor: BallColor {
        get { ballShade.flatMap(BallColor.init(rawValue:)) ?? .white }
        set { ballShade = newValue == .white ? nil : newValue.rawValue }
    }
    var pendingReveal: Bool { cleared == 10 && !revealed }
    var next: Model { Model(rawValue: min(cleared + 1, revealed ? 11 : 10)) ?? .pulse }
    var roster: [Model] { revealed ? Model.allCases : Model.standard }
    func permits(_ m: Model, mode: Mode) -> Bool {
        mode == .practice ? m != .anomaly : roster.contains(m) && m.id <= cleared + 1
    }

    mutating func begin() { started = true; sawTenRoundWager = true }
    mutating func reveal() { if cleared >= 10 { revealed = true } }

    @discardableResult
    mutating func record(_ m: Model, mode: Mode, score: Score, longest: Int) -> Bool {
        guard mode == .story, permits(m, mode: mode), let winner = score.winner else { return false }
        started = true
        bestRally = max(bestRally, longest)
        guard winner == .human else { return false }
        victories += 1
        flawless = flawless || score.pulse == 0
        guard m.id > cleared else { return false }
        cleared = m.id
        return true
    }
    mutating func reset(confirmed: Bool) { if confirmed { self = Campaign() } }

    private static let key = "campaign.v1"
    func save(to store: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(self) { store.set(data, forKey: Self.key) }
    }
    static func load(from store: UserDefaults = .standard) -> Self {
        guard let data = store.data(forKey: key),
              let result = try? JSONDecoder().decode(Self.self, from: data),
              (0...11).contains(result.cleared), result.cleared < 11 || result.revealed,
              !result.revealed || result.cleared >= 10,
              [result.paddle, result.trail, result.court].allSatisfy({ (0...result.cleared).contains($0) })
        else { return Self() }
        return result
    }
}
