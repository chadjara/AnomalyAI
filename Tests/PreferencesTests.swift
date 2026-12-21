import XCTest
@testable import AnomalyAI

final class PreferencesTests: XCTestCase {
    func testRestoreSettingsAndClampOutOfBoundsInput() throws {
        let suite = "test-" + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        var preferences = Preferences(store: defaults)
        XCTAssertTrue(preferences.sound)
        preferences.sound = false
        preferences.haptics = false
        preferences.reduced = true
        preferences.sensitivity = 1.6
        preferences.save(to: defaults)
        XCTAssertEqual(Preferences(store: defaults), preferences)
        defaults.set(8.0, forKey: "drag")
        XCTAssertEqual(Preferences(store: defaults).sensitivity, 1.8)
    }
}
