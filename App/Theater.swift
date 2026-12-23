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
    private let voice: AVAudioPlayer?
    private var previous: Double?
    private var closed = false
    private var movieStarted = false
    // Stretch the picture to the dialogue, keeping recorded speech at natural speed.
    private var movieRate: Float {
        switch track.scene {
        case .opening: return 1
        case .reveal: return Float(10 / (track.duration - (track.lines.first?.duration ?? 0)))
        case .victory(.mirror), .victory(.probe), .victory(.arc), .victory(.adapt),
             .victory(.forecast), .victory(.feint), .ending:
            return Float(9.45 / track.duration)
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
        voice = Feedback.audio("voice-" + scene.key, ext: "m4a")
        missingVoice = voice?.prepareToPlay() != true
    }

    func mix(_ options: Preferences) {
        voice?.volume = options.voiceLevel
        player?.volume = options.volume(options.effects) * 0.25
    }

    func suspend() {
        previous = nil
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
        if scene == .opening && timeline.index >= 3 { return .pulse }
        if scene == .reveal && timeline.index < 3 { return nil }
        return scene.subject
    }
    private var accent: Color { subject?.tint ?? .cyan }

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

    private var districts: some View {
        VStack(spacing: 6) {
            HStack {
                Text("DISTRICTS OPEN")
                Spacer()
                Text("\(scene.districtsOpen) / 10")
            }.font(.caption.bold().monospaced())
            HStack(spacing: 5) {
                ForEach(0..<10, id: \.self) { index in
                    Capsule().fill(index < scene.districtsOpen ? Color.yellow : Color.white.opacity(0.24))
                        .frame(height: 4)
                }
            }
        }
        .padding(.horizontal, 22)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(scene.districtsOpen) of 10 districts open")
    }

    @ViewBuilder private var picture: some View {
        if let player = projector.player, !quiet, timeline.movieReady {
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
                Text(scene.heading.uppercased()).font(.caption.monospaced().bold())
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
                        Text(scene.chapter).font(.title2.bold())
                        Text(scene.context).font(.subheadline).foregroundStyle(.secondary)
                    }.multilineTextAlignment(.center).padding(.horizontal)
                    districts
                    if scene == .reveal {
                        Text(timeline.movieReady ? "OVERRIDE   /   99%" : "SHUTDOWN   \(min(99, Int(timeline.elapsed * 33)))%")
                            .font(.title2.bold().monospaced()).foregroundStyle(Color.orange)
                    }
                    Button(action: skip) {
                        picture.contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityLabel("Skip scene")
                    if let cue = timeline.current {
                        Text(cue.speaker.uppercased()).font(.headline.monospaced()).tracking(3)
                            .foregroundStyle(accent)
                        if options.showText || projector.missingVoice {
                            Text(cue.text).font(.system(size: options.captionSize, weight: .medium, design: .rounded))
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
