import SwiftUI
import SpriteKit
import AVFoundation

@main
struct AnomalyApp: App {
    var body: some Scene {
        WindowGroup { MatchView().preferredColorScheme(.dark) }
    }
}

@MainActor
final class Session: ObservableObject {
    let arena = Arena(size: CGSize(width: Court.sceneWidth, height: Court.sceneHeight))
    @Published var status = Readout(Match())
    @Published var options = Preferences() {
        didSet {
            options.save()
            arena.options = options
        }
    }

    init() {
        status = Readout(arena.match)
        arena.onChange = { [weak self] status in self?.status = status }
    }
}

struct MatchView: View {
    @StateObject private var session = Session()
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
                    Text("MODEL 01").font(.system(size: 11, design: .monospaced)).tracking(1.8).foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                score("YOU", status.score.human)
                Text("/").font(.title3).foregroundStyle(.tertiary)
                score("PULSE", status.score.pulse)
                Spacer(minLength: 0)
                Button { arena.pauseGame() } label: {
                    Image(systemName: "pause.fill").font(.headline)
                        .frame(width: 44, height: 44).background(.white.opacity(0.1), in: Circle())
                }.accessibilityLabel("Pause match").disabled(!canPause).opacity(canPause ? 1 : 0.3)
            }
            .padding(.horizontal, 16).frame(height: 62)
            .background(Color(white: 0.045))
            ZStack {
                SpriteView(scene: arena, isPaused: status.paused || status.score.winner != nil,
                           preferredFramesPerSecond: 60, options: [.ignoresSiblingOrder])
                if status.paused {
                    Color.black.opacity(0.58)
                    panel {
                        Text("Paused").font(.title.bold())
                        Toggle("Sound effects", isOn: $session.options.sound)
                        Toggle("Haptics", isOn: $session.options.haptics)
                        Toggle("Reduce effects", isOn: $session.options.reduced)
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Paddle sensitivity")
                            Slider(value: $session.options.sensitivity, in: 0.8...1.8, step: 0.1)
                                .accessibilityLabel("Paddle sensitivity")
                        }
                        primary("Resume") { arena.resumeGame() }
                        Button("Restart match") { arena.begin() }.frame(minHeight: 44)
                    }
                } else {
                    overlay
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color.black.ignoresSafeArea())
        .tint(.white)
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
        .frame(minWidth: 42)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var overlay: some View {
        switch status.phase {
        case .ready:
            panel {
                Text("PULSE").font(.system(size: 36, weight: .black, design: .rounded)).tracking(4)
                Text("Drag left or right below midfield. Hit near the paddle ends to aim wider.")
                    .multilineTextAlignment(.center)
                Text("First to 7, win by 2.\nAt 10–10, next point wins.")
                    .foregroundStyle(.secondary).multilineTextAlignment(.center)
                primary("Start match") { arena.begin() }
            }
        case .finished(let winner):
            Color.black.opacity(0.3)
            panel {
                Text(winner == .human ? "You win" : "PULSE wins").font(.largeTitle.bold())
                Text("\(status.score.human)  –  \(status.score.pulse)").font(.title.monospacedDigit())
                Text("Your returns  \(arena.match.returns)\nLongest rally  \(arena.match.longest)")
                    .multilineTextAlignment(.center).foregroundStyle(.secondary)
                primary("Retry") { arena.begin() }
            }
        case .point(let side):
            Text(side == .human ? "YOUR POINT" : "PULSE SCORES")
                .font(.headline.monospaced()).tracking(2).padding()
                .background(.black.opacity(0.86), in: Capsule()).allowsHitTesting(false)
        case .serving, .live:
            EmptyView()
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
