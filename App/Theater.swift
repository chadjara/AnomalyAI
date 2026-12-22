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

@MainActor
private final class Projector: ObservableObject {
    @Published var track: Timeline
    let player: AVPlayer?
    let voice = AVSpeechSynthesizer()
    let signal: AVAudioPlayer?
    private var announced = -1
    private var closed = false
    init(_ scene: SceneID) {
        track = Timeline(scene)
        let name: String?
        switch scene {
        case .opening: name = "opening"
        case .victory: name = "victory"
        case .reveal: name = "reveal"
        default: name = nil
        }
        if let name, let url = Bundle.main.url(forResource:name,withExtension:"mp4") {
            player = AVPlayer(url:url)
        } else { player = nil }
        signal = Feedback.audio("signal\(scene.subject?.id ?? 1)")
        voice.usesApplicationAudioSession = true
    }
    func suspend() {
        player?.pause()
        signal?.pause()
        voice.stopSpeaking(at:.immediate)
        announced = -1
    }
    func close() { closed = true; suspend() }
    func tick(_ p:Preferences, quiet:Bool, finish:()->Void) {
        guard !closed else { return }
        let scene = track.scene
        if !quiet && (scene != .reveal || track.index >= 1) && player?.rate == 0 {
            if let player, player.currentItem?.status != .failed,
               !(player.currentTime().seconds >= (player.currentItem?.duration.seconds ?? .infinity)) {
                player.volume = p.volume(p.effects) * 0.28
                player.play()
            }
        }
        if let cue = track.current, announced != track.index {
            announced = track.index
            if track.index == 0 {
                signal?.volume = p.volume(p.effects)
                if p.sound { signal?.play() }
            }
            if p.volume(p.dialogue) > 0 {
                let speech = AVSpeechUtterance(string:cue.text)
                speech.voice = AVSpeechSynthesisVoice(language:"en-US")
                speech.volume = p.volume(p.dialogue)
                speech.rate = 0.48
                speech.pitchMultiplier = cue.speaker == "Observer" || scene.subject == .anomaly
                    ? 0.66 : Float(1.36 - Double(scene.subject?.id ?? 5)*0.055)
                voice.speak(speech)
            }
        }
        track.tick(0.1,speaking:voice.isSpeaking)
        if track.finished { close(); finish() }
    }
}

@MainActor struct Theater: View {
    let scene: SceneID, options: Preferences, finish: ()->Void
    @StateObject private var projector: Projector
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var reduce
    private var quiet: Bool { options.quietVisuals || reduce }
    private var timeline: Timeline { projector.track }
    private var subject: Model? {
        if scene == .reveal && timeline.index < 4 { return nil }
        return scene.subject
    }
    init(scene:SceneID,options:Preferences,finish:@escaping ()->Void) {
        self.scene = scene
        self.options = options
        self.finish = finish
        _projector = StateObject(wrappedValue: Projector(scene))
    }
    var body: some View {
        VStack(spacing:6) {
            HStack {
                Text("THE HUMAN TRIAL").font(.caption.monospaced().bold()).tracking(2)
                Spacer()
                Button("Skip") { projector.track.skip(); projector.close(); finish() }
                    .font(.headline).frame(minWidth:65,minHeight:44)
                    .background(.white.opacity(0.14),in:Capsule())
            }.padding(.horizontal)
            ScrollView {
                VStack(spacing:12) {
                    if scene == .reveal {
                        let percent = min(99,Int(timeline.elapsed * 33))
                        Text("SHUTDOWN   \(percent)%").font(.title2.bold().monospaced())
                            .foregroundStyle(percent >= 99 ? Color.orange : Color.white)
                    }
                    if let player = projector.player, !quiet, scene != .reveal || timeline.index >= 1 {
                        Screen(player:player).aspectRatio(16/9,contentMode:.fit)
                    }
                    if let m = subject {
                        Portrait(model:m,still:quiet)
                            .frame(height:projector.player == nil || quiet ? 248 : 124).clipped()
                    } else if quiet || (scene == .reveal && timeline.index == 0) {
                        Image(systemName:"waveform.path.ecg").font(.system(size:80)).frame(height:140)
                    }
                    if let cue = timeline.current {
                        Text(cue.speaker.uppercased()).font(.headline.monospaced()).tracking(3)
                            .foregroundStyle(subject?.tint ?? Color.cyan)
                        if options.showText || AVSpeechSynthesisVoice(language:"en-US") == nil {
                            Text(cue.text).font(.system(size:options.captionSize,weight:.medium,design:.rounded))
                                .multilineTextAlignment(.center).padding(.horizontal,20)
                        }
                    }
                }.padding(.vertical,16)
            }.scrollBounceBehavior(.basedOnSize)
            ProgressView(value:Double(timeline.index),total:Double(timeline.lines.count))
                .tint(subject?.tint ?? .cyan).padding()
        }.foregroundStyle(.white).background(Color.black.ignoresSafeArea())
        .onChange(of:phase) { _, p in if p != .active { projector.suspend() } }
        .onDisappear { projector.close() }
        .task {
            while !Task.isCancelled {
                do { try await Task.sleep(for:.milliseconds(100)) } catch { return }
                if phase == .active { projector.tick(options,quiet:quiet,finish:finish) }
            }
        }
    }
}
