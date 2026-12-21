import AVFoundation
import UIKit

final class Feedback {
    private var players: [String: AVAudioPlayer] = [:]
    private let contact = UIImpactFeedbackGenerator(style: .light)
    private let result = UINotificationFeedbackGenerator()

    init() {
        // Ambient follows the ringer switch and mixes with background music.
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        for name in ["start", "rail", "return", "reply", "up", "down", "win", "loss"] {
            guard let url = Bundle.main.url(forResource: name, withExtension: "wav"),
                  let player = try? AVAudioPlayer(contentsOf: url) else { continue }
            player.volume = name == "rail" ? 0.22 : 0.58
            player.prepareToPlay()
            players[name] = player
        }
    }

    func stop() {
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
            name = side == .human ? "win" : "loss"
            if options.haptics { result.notificationOccurred(side == .human ? .success : .error) }
        }
        guard options.sound, let player = players[name] else { return }
        player.currentTime = 0
        player.play()
    }
}
