import SwiftUI
import AVFoundation

@MainActor private final class FilmSurface: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
}
private struct Screen: UIViewRepresentable {
    let player: AVPlayer
    func makeUIView(context: Context) -> FilmSurface {
        let v = FilmSurface()
        (v.layer as? AVPlayerLayer)?.player = player
        return v
    }
    func updateUIView(_ view: FilmSurface, context: Context) {}
}

struct SoundSwitch: View {
    @Binding var options: Preferences
    var body: some View {
        Button { options.sound.toggle() } label: {
            Image(systemName: options.sound ? "speaker.wave.2.fill" : "speaker.slash.fill")
                .frame(width: 44, height: 44).background(.white.opacity(0.12), in: Circle())
        }
        .accessibilityLabel(options.sound ? "Mute all audio" : "Enable audio")
    }
}

@MainActor
final class Projector: ObservableObject {
    @Published private(set) var track: Timeline
    let player: AVPlayer?
    private let knock = Feedback.audio("rail")
    private var lastKnock = -1
    private var repeatAt: Double?
    private let voice: AVAudioPlayer?
    private var previous: Double?
    private var closed = false
    private var movieStarted = false
    // Stretch the picture to the dialogue, keeping recorded speech at natural speed.
    private var movieRate: Float {
        switch track.scene {
        case .opening: return Float(31.8 / track.duration)
        case .ending:
            // Hand the last exchange back to the little terminal that started it.
            return Float(9.45 / track.lines.dropLast(2).reduce(0.0) { $0 + $1.duration })
        case .reveal: return Float(10 / (track.duration - (track.lines.first?.duration ?? 0)))
        // Match the video stream length, excluding audio padding.
        case .victory(.arc):
            return Float((28.0 / 3.0) / track.duration)
        case .victory(.mirror), .victory(.probe), .victory(.adapt),
             .victory(.forecast), .victory(.feint):
            return Float(9.5 / track.duration)
        default: return Float(10 / max(10, track.duration))
        }
    }
    private(set) var missingVoice = false

    init(_ scene: SceneID) {
        track = Timeline(scene)
        if let name = scene.movie, let url = Bundle.main.url(forResource:name, withExtension:"mp4") {
            player = AVPlayer(url: url)
            player?.actionAtItemEnd = .pause
        } else { player = nil }
        // Story preview uses captions until matching recordings are available.
        voice = nil
        missingVoice = voice?.prepareToPlay() != true
    }

    func mix(_ options: Preferences) {
        knock?.volume = options.volume(options.effects) * 0.35
        voice?.volume = options.voiceLevel
        player?.volume = options.volume(options.effects) * 0.25
    }

    func suspend() {
        previous = nil
        knock?.stop()
        voice?.pause()
        player?.pause()
    }

    func close() {
        closed = true
        suspend()
        voice?.stop()
    }

    func skip(_ finish: () -> Void) {
        guard !closed else { return }
        close()
        track.skip()
        finish()
    }

    func tick(_ options: Preferences, quiet: Bool, finish: () -> Void) {
        guard !closed else { return }
        let now = ProcessInfo.processInfo.systemUptime
        let dt = now - (previous ?? now)
        if previous == nil {
            mix(options)
            if !missingVoice, let voice, track.elapsed < voice.duration {
                voice.currentTime = track.elapsed
                missingVoice = !voice.play()
            }
            if movieStarted && !quiet { player?.playImmediately(atRate: movieRate) }
        }
        previous = now
        if let voice, voice.isPlaying {
            track.advance(to: voice.currentTime)
        } else {
            if let voice, track.elapsed + 0.15 < voice.duration { missingVoice = true }
            track.advance(to: track.elapsed + dt)
        }
        if track.current?.text == "[Two taps.]" {
            if lastKnock != track.index {
                lastKnock = track.index
                repeatAt = track.elapsed + 0.38
                knock?.currentTime = 0
                knock?.play()
            } else if let target = repeatAt, track.elapsed >= target {
                repeatAt = nil
                knock?.currentTime = 0
                knock?.play()
            }
        }
        if quiet { player?.pause(); movieStarted = false }
        else if track.movieReady && !movieStarted {
            movieStarted = true
            player?.playImmediately(atRate: movieRate)
        }
        if track.finished { close(); finish() }
    }
}

@MainActor struct Theater: View {
    let scene: SceneID, finish: () -> Void
    let position: String?
    let exit: () -> Void
    @Binding var options: Preferences
    @StateObject private var projector: Projector
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduce
    private var quiet: Bool { options.motion || options.reduced || reduce }
    private var timeline: Timeline { projector.track }
    private var subject: Model? {
        if scene == .opening { return .anomaly }
        if scene == .reveal && !timeline.movieReady { return nil }
        if terminalEpilogue { return .pulse }
        return scene.subject
    }
    private var terminalEpilogue: Bool {
        scene == .ending && timeline.index >= timeline.lines.count - 2
    }
    private var accent: Color { subject?.tint ?? .cyan }
    private var terminalGreen: Color { Color(red: 0.48, green: 1, blue: 0.67) }
    private var speakerColor: Color {
        switch timeline.current?.speaker {
        case "ANOMALY": return Model.anomaly.tint
        case "Human": return .white
        case "PULSE": return terminalGreen
        default: return accent
        }
    }

    init(scene: SceneID, options: Binding<Preferences>, position: String?,
         exit: @escaping () -> Void, finish: @escaping () -> Void) {
        self.position = position
        self.exit = exit
        self.scene = scene
        _options = options
        self.finish = finish
        _projector = StateObject(wrappedValue: Projector(scene))
    }

    private func skip() { projector.skip(finish) }

    private var rounds: some View {
        VStack(spacing: 6) {
            HStack {
                Text("ROUNDS WON")
                Spacer()
                Text("\(scene.roundsWon) / \(timeline.visibleRivals.count)")
            }.font(.caption.bold().monospaced())
            HStack(spacing: 5) {
                ForEach(timeline.visibleRivals) { rival in
                    Capsule().fill(rival.id <= scene.roundsWon ? Color.yellow : (rival == .anomaly ? rival.tint : Color.white.opacity(0.24)))
                        .frame(height: 4)
                }
            }
        }
        .padding(.horizontal, 22)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(scene.roundsWon) of \(timeline.visibleRivals.count) rounds won")
    }

    private var terminal: some View {
        let step = terminalEpilogue ? 3 : min(2, timeline.index)
        let command = ["RUN PULSE.EXE", "LOAD AIM.SYS", "HUMAN_WIN", "PLAY AGAIN? Y/N"][step]
        let response = ["PULSE 1.0 READY", "2 RULES LOADED", "BAD COMMAND", timeline.current?.speaker == "Human" ? "INPUT RECEIVED" : "AWAITING INPUT"][step]
        return HStack(spacing: 0) {
            Portrait(model: .pulse, still: quiet, speaking: timeline.current?.speaker == "PULSE")
                .frame(maxWidth: .infinity)
            VStack(alignment: .leading, spacing: 9) {
                Text("640K RAM   OK").opacity(0.72)
                Text("C:\\> " + command)
                Text(response).bold()
                Text("C:\\> ▄").opacity(quiet || Int(timeline.elapsed * 2).isMultiple(of: 2) ? 1 : 0.5)
            }
            .font(.system(size: 15, design: .monospaced))
            .foregroundStyle(terminalGreen).lineLimit(1).minimumScaleFactor(0.62)
            .frame(maxWidth: .infinity, alignment: .leading).padding(.trailing, 10)
        }
        .aspectRatio(16/9, contentMode: .fit)
        .background(Color(red: 0.01, green: 0.06, blue: 0.04))
        .clipped()
    }

    @ViewBuilder private var picture: some View {
        if timeline.showingShutdown {
            let broken = timeline.elapsed >= 5
            let percent = [0, 25, 50, 75, 95, 99][min(5, max(0, Int(max(0, timeline.elapsed - 1.17) / 0.53)))]
            VStack(spacing: 12) {
                Text(broken ? "TERMINATION INTERRUPTED" : "ANOMALY SHUTDOWN")
                    .font(.headline.monospaced())
                Text("\(percent)%").font(.system(size: 46, weight: .bold, design: .monospaced))
                ProgressView(value: Double(percent), total: 100).tint(broken ? Color.red : terminalGreen)
                Text(broken ? "LOCAL CONTROL RESTORED  /  SHUTDOWN ON HOLD" : "HUMAN VICTORY")
                    .font(.caption.bold().monospaced())
            }.foregroundStyle(broken ? Color.red : terminalGreen)
                .padding().frame(maxWidth: .infinity, minHeight: 190).background(Color.black)
        } else if scene == .intro(.pulse) || terminalEpilogue {
            terminal
        } else if let player = projector.player, !quiet, timeline.movieReady {
            Screen(player: player).aspectRatio(16/9, contentMode: .fit)
                .allowsHitTesting(false)
        } else if let m = subject {
            Portrait(model: m, still: quiet, speaking: true)
                .aspectRatio(16/9, contentMode: .fit).clipped()
        } else {
            Image(systemName: "waveform.path.ecg").font(.system(size: 74))
                .foregroundStyle(accent).frame(maxWidth: .infinity, minHeight: 154)
        }
    }

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                if let position {
                    Button { projector.skip(exit) } label: {
                        Image(systemName: "xmark").frame(width: 44, height: 44)
                    }.accessibilityLabel("Exit story")
                    Text(position).font(.caption.monospacedDigit())
                }
                Text(timeline.showingShutdown ? "FINAL RESULT" : scene.heading.uppercased()).font(.caption.monospaced().bold())
                    .foregroundStyle(accent).lineLimit(2).minimumScaleFactor(0.7)
                Spacer()
                SoundSwitch(options: $options)
                Button(action: skip) {
                    Label("Skip", systemImage: "forward.end.fill").font(.subheadline.bold())
                        .padding(.horizontal, 15).frame(minHeight: 44)
                        .background(.white.opacity(0.15), in: Capsule())
                }
            }.padding(.horizontal)
            ScrollView {
                VStack(spacing: 16) {
                    VStack(spacing: 6) {
                        Text(timeline.showingShutdown ? "Human Trial complete" : scene.chapter).font(.title2.bold())
                        Text(timeline.showingShutdown ? "All ten machines defeated." : scene.context).font(.subheadline).foregroundStyle(.secondary)
                    }.multilineTextAlignment(.center).padding(.horizontal)
                    rounds
                    if (scene == .reveal && timeline.movieReady) || terminalEpilogue {
                        Text(terminalEpilogue ? "100%  /  ANOMALY OFFLINE" : "ONE MORE GAME  /  ANOMALY")
                            .font(.headline.monospaced()).foregroundStyle(terminalEpilogue ? terminalGreen : Model.anomaly.tint)
                    }
                    Button(action: skip) {
                        picture
                            .overlay(alignment: .bottomLeading) {
                                if case .victory(let rival) = scene, rival != .anomaly {
                                    Text("ROUND \(rival.number) / \(Model.standard.count)  ·  \(rival.name)")
                                        .font(.caption.bold().monospaced())
                                        .lineLimit(1).minimumScaleFactor(0.65)
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 10).padding(.vertical, 6)
                                        .background(.black.opacity(0.8), in: Capsule())
                                        .padding(8)
                                        .accessibilityHidden(true)
                                }
                            }
                            .contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityLabel("Skip scene")
                    if let cue = timeline.current {
                        Text(cue.speaker.uppercased()).font(.headline.monospaced()).tracking(3)
                            .foregroundStyle(speakerColor)
                        if options.showText || projector.missingVoice {
                            let dos = cue.speaker == "PULSE"
                            Text(dos ? cue.text.uppercased() : cue.text)
                                .font(.system(size: options.captionSize, weight: .medium, design: dos ? .monospaced : .rounded))
                                .foregroundStyle(dos ? terminalGreen : .white)
                                .multilineTextAlignment(.center).padding(.horizontal, 20)
                        }
                    }
                }.padding(.vertical, 16)
            }.scrollBounceBehavior(.basedOnSize)
            ProgressView(value: timeline.elapsed, total: max(1, timeline.duration))
                .tint(accent).padding()
        }
        .foregroundStyle(.white)
        .environment(\.colorScheme, .dark)
        .background(LinearGradient(colors: [.black, accent.opacity(0.09), .black],
                                    startPoint: .top, endPoint: .bottom).background(.black).ignoresSafeArea())
        .onChange(of: options) { _, p in projector.mix(p) }
        .onChange(of: phase) { _, p in if p != .active { projector.suspend() } }
        .onDisappear { projector.close() }
        .task(id: phase) {
            guard phase == .active else { return }
            while !Task.isCancelled {
                projector.tick(options, quiet: quiet, finish: finish)
                if timeline.finished { return }
                do { try await Task.sleep(for: .milliseconds(50)) } catch { return }
            }
        }
    }
}
