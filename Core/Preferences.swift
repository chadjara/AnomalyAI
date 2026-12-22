import Foundation

enum Appearance: String, CaseIterable, Codable { case device, light, dark }

struct Preferences: Equatable, Codable {
    var sound = true, haptics = true, reduced = false
    var sensitivity = 1.2
    var appearance = Appearance.device
    var master = 0.85, music = 0.36, effects = 0.8, dialogue = 0.92
    var subtitles = true, contrast = false, motion = false, glitches = false
    var captionSize = 20.0
    var quietVisuals: Bool { reduced || glitches || motion || contrast }
    func volume(_ channel: Double) -> Float { sound ? Float(min(1, max(0, master * channel))) : 0 }
    // Optional storage keeps the previous mix.v1 saves decodable.
    private var recordedVoices: Bool?
    var voices: Bool {
        get { recordedVoices ?? true }
        set { recordedVoices = newValue }
    }
    var voiceLevel: Float { voices ? volume(dialogue) : 0 }
    var showText: Bool { subtitles || voiceLevel == 0 }
    static let defaults = Self(fresh: ())
    private init(fresh: Void) {}

    init(store: UserDefaults = .standard) {
        if let data = store.data(forKey: "mix.v1"),
           let saved = try? JSONDecoder().decode(Preferences.self, from: data) { self = saved }
        sound = store.object(forKey: "sound") as? Bool ?? true
        haptics = store.object(forKey: "haptics") as? Bool ?? true
        reduced = store.bool(forKey: "reduced")
        if store.object(forKey: "drag") != nil {
            sensitivity = min(1.8, max(0.8, store.double(forKey: "drag")))
        }
    }

    func save(to store: UserDefaults = .standard) {
        store.set(sound, forKey: "sound")
        store.set(haptics, forKey: "haptics")
        store.set(reduced, forKey: "reduced")
        store.set(sensitivity, forKey: "drag")
        if let data = try? JSONEncoder().encode(self) { store.set(data, forKey: "mix.v1") }
    }
}
