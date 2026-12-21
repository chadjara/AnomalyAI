import Foundation

struct Preferences: Equatable {
    var sound = true
    var haptics = true
    var reduced = false
    var sensitivity = 1.2

    init(store: UserDefaults = .standard) {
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
    }
}
