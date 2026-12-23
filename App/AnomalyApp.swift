import SwiftUI
import SpriteKit
import AVFoundation

@main
struct AnomalyApp: App {
    var body: some Scene {
        WindowGroup { Dashboard() }
    }
}

enum Page: Equatable {
    case home, stages, quick, profile(Model, Mode), archive, workshop, honors, settings, match
}

@MainActor
final class Session: ObservableObject {
    @Published var page: Page = .home
    @Published var film: SceneID?
    private let store: UserDefaults
    @Published var progress: Campaign { didSet { progress.save(to: store) } }
    private(set) var model = Model.pulse
    private(set) var mode = Mode.story
    private(set) var reward = false
    struct Victory {
        let opponent: Model
        let score: Score
        let returns, longest: Int
    }
    private(set) var lastVictory: Victory?
    private var startFromPulse = false
    private var replay = false
    private var queue: [SceneID] = []
    private(set) var reelPosition: String?

    func watchStory() {
        queue = progress.storySoFar
        guard !queue.isEmpty else { return }
        reelPosition = "1 / " + String(queue.count)
        watch(queue.removeFirst())
    }

    func stopStory() {
        queue.removeAll()
        replay = false
        reelPosition = nil
        film = nil
    }
    let arena = Arena(size: CGSize(width: Court.sceneWidth, height: Court.sceneHeight))
    @Published var status = Readout(Match())
    @Published var options: Preferences {
        didSet {
            options.save(to: store)
            arena.options = options
        }
    }

    init(store: UserDefaults = .standard) {
        self.store = store
        options = Preferences(store: store)
        progress = Campaign.load(from: store)
        status = Readout(arena.match)
        arena.options = options
        arena.onChange = { [weak self] status in
            guard let self else { return }
            let finished = self.status.score.winner == nil && status.score.winner != nil
            if status.phase == .serving && status.score == Score() {
                self.reward = false
                self.lastVictory = nil
            }
            self.status = status
            if finished {
                self.reward = self.progress.record(self.model, mode: self.mode, score: status.score,
                                                   longest: self.arena.match.longest)
                if self.mode == .story && status.score.winner == .human {
                    if self.model == .anomaly {
                        self.film = .ending
                    } else {
                        self.lastVictory = Victory(opponent: self.model, score: status.score,
                                                   returns: self.arena.match.returns, longest: self.arena.match.longest)
                        self.film = .victory(self.model)
                    }
                }
            }
        }
    }

    func campaign(fromBeginning: Bool = false) {
        startFromPulse = fromBeginning
        if fromBeginning || progress.needsWager { film = .opening }
        else if progress.pendingReveal { film = .reveal }
        else { page = .profile(progress.next, .story) }
    }

    func challenge(_ m: Model, _ kind: Mode) {
        guard progress.permits(m, mode: kind) else { return }
        model = m
        mode = kind
        if kind == .practice { play() }
        else if !progress.started { film = .opening }
        else { film = .intro(m) }
    }

    private func play() {
        reward = false
        arena.configure(model, skin: progress)
        page = .match
        arena.begin()
    }

    func retryPrevious() {
        guard let lastVictory, status.phase == .ready else { return }
        model = lastVictory.opponent
        play()
    }

    func watch(_ scene: SceneID) { replay = true; film = scene }

    func finishFilm() {
        guard let scene = film else { return }
        film = nil
        if replay {
            if queue.isEmpty { stopStory() }
            else {
                let total = progress.storySoFar.count
                reelPosition = String(total - queue.count + 1) + " / " + String(total)
                film = queue.removeFirst()
            }
            return
        }
        switch scene {
        case .opening:
            progress.begin()
            if startFromPulse {
                startFromPulse = false
                page = .profile(.pulse, .story)
            } else if progress.pendingReveal { film = .reveal }
            else { page = .profile(progress.next, .story) }
        case .victory(.ascend):
            film = .reveal
        case .victory(let rival):
            if let next = Model(rawValue: rival.id + 1), progress.permits(next, mode: .story) {
                film = .intro(next)
            }
        case .reveal:
            progress.reveal()
            if page == .match { film = .intro(.anomaly) }
            else { page = .profile(.anomaly, .story) }
        case .intro(let next):
            guard progress.permits(next, mode: .story) else { return }
            model = next
            if lastVictory != nil {
                // A movie can end while the player is away. Wait for a deliberate serve.
                arena.configure(next, skin: progress)
            } else { play() }
        case .ending: break
        }
    }

    func leave(_ destination: Page) {
        arena.stop()
        lastVictory = nil
        page = destination
    }
}

struct MatchView: View {
    @State private var settingsOpen = false
    @ObservedObject var session: Session
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduced

    private var arena: Arena { session.arena }
    private var status: Readout { session.status }
    private var canPause: Bool { status.phase != .ready && status.score.winner == nil && !status.paused }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 1) {
                    Text("ANOMALY.AI").font(.system(size: 15, weight: .black, design: .rounded)).tracking(1)
                    Text("MODEL " + session.model.number).font(.system(size: 11, design: .monospaced)).tracking(1.8).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                score("YOU", status.score.human)
                Text("/").font(.title3).foregroundStyle(.tertiary)
                score(session.model.name, status.score.pulse)
                Spacer(minLength: 0)
                Button {
                    if canPause { arena.pauseGame() } else { settingsOpen = true }
                } label: {
                    Image(systemName: canPause ? "pause.fill" : "gearshape.fill").font(.headline)
                        .frame(width: 44, height: 44).background(.white.opacity(0.1), in: Circle())
                }.accessibilityLabel(canPause ? "Pause match" : "Settings")
            }
            .padding(.horizontal, 16).frame(height: 62)
            .background(Color(white: 0.045))
            ZStack {
                SpriteView(scene: arena, isPaused: status.paused || status.score.winner != nil,
                           preferredFramesPerSecond: 60, options: [.ignoresSiblingOrder])
                if status.paused {
                    Color.black.opacity(0.58)
                    panel {
                        HStack {
                            Text("Paused").font(.title.bold())
                            SoundSwitch(options: $session.options)
                        }
                        Button("Settings") { settingsOpen = true }.frame(minHeight: 44)
                        primary("Resume") { arena.resumeGame() }
                        Button("Restart match") { arena.begin() }.frame(minHeight: 44)
                        Button("Main menu") { session.leave(.home) }.frame(minHeight: 44)
                    }
                } else {
                    overlay
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color.black.ignoresSafeArea())
        .environment(\.colorScheme, .dark)
        .foregroundStyle(.white)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .tint(.white)
        .sheet(isPresented: $settingsOpen) {
            NavigationStack {
                Settings(session: session, inMatch: true)
                    .toolbar { Button("Done") { settingsOpen = false } }
            }
        }
        .onChange(of: reduced, initial: true) { _, value in arena.systemReduced = value }
        .onChange(of: scenePhase) { _, phase in if phase != .active { arena.pauseGame() } }
        .onReceive(NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)
            .receive(on: RunLoop.main)) { note in
                if let type = note.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
                   type == AVAudioSession.InterruptionType.began.rawValue { arena.pauseGame() }
            }
    }

    private func score(_ name: String, _ value: Int) -> some View {
        VStack(spacing: 0) {
            Text(name).font(.system(size: 11, weight: .bold, design: .monospaced)).tracking(1)
            Text(String(value)).font(.system(size: 26, weight: .bold, design: .monospaced))
        }
        .lineLimit(1).minimumScaleFactor(0.65)
        .frame(minWidth: 40)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var overlay: some View {
        switch status.phase {
        case .ready:
            panel {
                if let win = session.lastVictory {
                    Text("You beat \(win.opponent.name)   \(win.score.human)–\(win.score.pulse)")
                        .font(.headline).foregroundStyle(win.opponent.tint)
                    Text("\(win.returns) returns   ·   Longest rally \(win.longest)")
                        .font(.footnote.monospacedDigit()).foregroundStyle(.secondary)
                    if session.reward { Text("Unlocked · " + win.opponent.profile.medal).font(.subheadline.bold()) }
                    Divider()
                }
                Text(session.model.name).font(.system(size: 34, weight: .black, design: .rounded))
                    .tracking(3).foregroundStyle(session.model.tint)
                Text(session.model.profile.weakness).multilineTextAlignment(.center)
                primary("Start match") { arena.begin() }
                if let win = session.lastVictory {
                    Button("Rematch " + win.opponent.name) { session.retryPrevious() }.frame(minHeight: 44)
                }
                Button("Campaign") { session.leave(.stages) }.frame(minHeight: 44)
            }
        case .finished(let winner):
            Color.black.opacity(0.3)
            panel {
                Text(winner == .human ? "You win" : session.model.name + " wins").font(.largeTitle.bold())
                Text(session.model.name + "  ·  " + session.model.response(winner == .human ? .beaten : .triumphant))
                    .font(.subheadline.bold()).foregroundStyle(session.model.tint)
                Text("\(status.score.human)  –  \(status.score.pulse)").font(.title.monospacedDigit())
                Text("Your returns  \(arena.match.returns)\nLongest rally  \(arena.match.longest)")
                    .multilineTextAlignment(.center).foregroundStyle(.secondary)
                if session.mode == .story {
                    if session.reward {
                        Text("Unlocked · " + session.model.profile.medal).font(.headline)
                        Text("Log, arena, paddle and trail saved").font(.footnote)
                    }
                } else { Text("Practice · No campaign changes").font(.footnote) }
                primary("Retry") { arena.begin() }
                Button(session.mode == .story ? "Campaign" : "Quick Play") {
                    session.leave(session.mode == .story ? .stages : .quick)
                }.frame(minHeight: 40)
                Button("Main menu") { session.leave(.home) }.frame(minHeight: 40)
            }
        case .point(let side):
            Text(status.score.isTiebreak ? "TIEBREAK" : (side == .human ? "YOUR POINT" : session.model.name + " SCORES"))
                .font(.headline.monospaced()).tracking(2).padding()
                .background(.black.opacity(0.86), in: Capsule()).allowsHitTesting(false)
        case .serving where status.score.isTiebreak:
            Text("NEXT POINT WINS").font(.headline.monospaced())
                .padding().background(.black.opacity(0.86), in: Capsule()).allowsHitTesting(false)
        case .serving, .live:
            if let effect = status.effect {
                VStack {
                    Text("⚠ UNAUTHORIZED  /  " + effect.rawValue.uppercased())
                        .font(.caption2.bold().monospaced()).foregroundStyle(.orange)
                        .padding(8).background(.black.opacity(0.92), in: Capsule())
                    Spacer()
                }.allowsHitTesting(false)
            }
        }
    }

    private func primary(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.headline).foregroundStyle(.black)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(.white, in: RoundedRectangle(cornerRadius: 12))
        }
    }

    private func panel<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ViewThatFits(in: .vertical) {
            panelBody(content: content)
            ScrollView { panelBody(content: content) }.scrollBounceBehavior(.basedOnSize)
        }
        .frame(maxWidth: 318)
        .background(Color(white: 0.065).opacity(0.97), in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.26)))
        .padding(20)
    }

    private func panelBody<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 14, content: content).padding(22).fixedSize(horizontal: false, vertical: true)
    }
}

extension Score {
    static var rules: String {
        "First to \(target), win by 2.\nAt \(target)–\(target), next point wins."
    }
}
