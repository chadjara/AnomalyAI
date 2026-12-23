import AVFoundation
import UIKit

@MainActor final class Feedback {
    private var players: [String: AVAudioPlayer] = [:]
    private var bed: AVAudioPlayer?
    private var signal: AVAudioPlayer?
    private var replies: [Mood: AVAudioPlayer] = [:]
    private var lastReply = -10.0
    private var lastMood: Mood?
    private let contact = UIImpactFeedbackGenerator(style: .light)
    private let result = UINotificationFeedbackGenerator()

    init() {
        // Ambient follows the ringer switch and mixes with background music.
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        for name in ["start", "rail", "return", "reply", "up", "down", "win", "loss", "alarm"] {
            guard let url = Bundle.main.url(forResource: name, withExtension: "wav"),
                  let player = try? AVAudioPlayer(contentsOf: url) else { continue }
            player.volume = name == "rail" ? 0.22 : 0.58
            player.prepareToPlay()
            players[name] = player
        }
    }

    func stop() {
        bed?.pause()
        signal?.stop()
        for clip in replies.values { clip.stop() }
        lastReply = -10
        lastMood = nil
        for player in players.values where player.isPlaying { player.stop() }
    }

    func play(_ event: Match.Event, options: Preferences) {
        let name: String
        switch event {
        case .serve: name = "start"
        case .wall: name = "rail"
        case .hit(let side):
            name = side == .human ? "return" : "reply"
            if side == .human && options.haptics { contact.impactOccurred(intensity: 0.65) }
        case .point(let side):
            name = side == .human ? "up" : "down"
            if options.haptics { result.notificationOccurred(side == .human ? .success : .warning) }
        case .won(let side):
            for clip in replies.values { clip.stop() }
            bed?.pause()
            name = side == .human ? "win" : "loss"
            if options.haptics { result.notificationOccurred(side == .human ? .success : .error) }
        }
        guard options.sound, let player = players[name] else { return }
        player.volume = options.volume(options.effects) * (name == "rail" ? 0.25 : 0.75)
        if name == "reply" { signal?.volume = options.volume(options.effects) * 0.5; signal?.currentTime = 0; signal?.play() }
        player.currentTime = 0
        player.play()
    }
}

extension Feedback {
    static func audio(_ name: String, ext: String = "wav") -> AVAudioPlayer? {
        guard let url = Bundle.main.url(forResource: name, withExtension: ext) else { return nil }
        return try? AVAudioPlayer(contentsOf: url)
    }

    func respond(_ mood: Mood, at time: Double, options: Preferences) {
        guard options.voiceLevel > 0, let clip = replies[mood],
              mood == .tense || mood == .greeting || (time - lastReply > 4 && (lastMood != mood || time - lastReply > 12)) else { return }
        for reply in replies.values where reply.isPlaying { reply.stop() }
        lastReply = time
        lastMood = mood
        clip.volume = options.voiceLevel * 0.82
        clip.currentTime = 0
        clip.play()
    }

    func select(_ model: Model) {
        replies.removeAll()
        for mood: Mood in [.pleased, .surprised, .determined, .impressed, .tense, .greeting] {
            let key = "react-" + model.name.lowercased() + "-" + String(mood.rawValue)
            replies[mood] = Self.audio(key, ext: "m4a")
            replies[mood]?.prepareToPlay()
        }
        let tier = model == .anomaly ? 5 : model.id <= 2 ? 1 : model.id <= 4 ? 2 : model.id <= 7 ? 3 : 4
        bed = Self.audio("score\(tier)", ext: "m4a")
        bed?.numberOfLoops = -1
        signal = Self.audio("signal\(model.id)")
    }
    func music(_ options: Preferences) {
        bed?.volume = options.volume(options.music)
        if options.volume(options.music) > 0 { bed?.play() }
    }
    func warn(_ options: Preferences) {
        players["alarm"]?.volume = options.volume(options.effects)
        if options.sound { players["alarm"]?.play() }
    }
}
