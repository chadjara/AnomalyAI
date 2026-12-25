#if canImport(SpriteKit) && os(iOS)
import XCTest
import SpriteKit
import SwiftUI
import AVFoundation
@testable import AnomalyAI

final class ArenaTests: XCTestCase {
    @MainActor
    func testResourcesAndSession() throws {
        for name in ["pulse-normal", "pulse-blink", "pulse-happy", "pulse-oops",
                     "court", "human", "pulse", "reflection", "shadow", "orb"] {
            XCTAssertNotNil(UIImage(named: name), name)
        }
        for name in ["start", "rail", "return", "reply", "up", "down", "win", "loss"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: name, withExtension: "wav"))
            let sound = try AVAudioPlayer(contentsOf: url)
            XCTAssertGreaterThan(sound.duration, 0)
        }
        let session = Session()
        XCTAssertEqual(session.status.phase, .ready)
        session.arena.begin()
        XCTAssertEqual(session.status.phase, .serving)
        session.arena.pauseGame()
        XCTAssertTrue(session.status.paused)
        session.arena.resumeGame()
        XCTAssertFalse(session.status.paused)
        session.arena.begin()
        XCTAssertEqual(session.status.score, Score())
        XCTAssertEqual(session.arena.match.longest, 0)
    }
}

extension ArenaTests {
    @MainActor
    func testBundledCampaignAndPractice() throws {
        let name = UUID().uuidString
        let store = try XCTUnwrap(UserDefaults(suiteName:name))
        defer { store.removePersistentDomain(forName:name) }
        let s = Session(store:store)
        for m in Model.allCases {
            XCTAssertNotNil(UIImage(named:m.asset),m.asset)
            XCTAssertNotNil(UIImage(named:m.courtArt),m.courtArt)
            XCTAssertNotNil(Feedback.audio("signal\(m.id)"))
            s.arena.configure(m,skin:s.progress)
            s.arena.begin()
            s.arena.update(1)
            s.arena.update(1.016)
            XCTAssertEqual(s.arena.match.model,m)
            s.arena.stop()
        }
        for i in 1...5 { XCTAssertNotNil(Feedback.audio("score\(i)",ext:"m4a")) }
        for clip in ["opening","victory","reveal","returning","keepsake","memory","tape",
                     "copy","seat","switcheroo","lesson","honor","promise"] {
            XCTAssertNotNil(Bundle.main.url(forResource:clip,withExtension:"mp4"))
        }
        s.challenge(.anomaly,.practice)
        XCTAssertEqual(s.page,.home)
        s.challenge(.ascend,.practice)
        XCTAssertNil(s.film)
        XCTAssertEqual(s.page,.match)
        s.leave(.home)
        XCTAssertEqual(s.progress,Campaign())
        s.options.sound = false
        XCTAssertFalse(Preferences(store: store).sound)
        s.campaign()
        XCTAssertEqual(s.film,.opening)
        s.finishFilm()
        XCTAssertEqual(s.page,.profile(.pulse,.story))
        s.challenge(.pulse,.story)
        XCTAssertEqual(s.film,.intro(.pulse))
        s.finishFilm()
        XCTAssertEqual(s.page,.match)
        XCTAssertEqual(s.arena.match.model,.pulse)
        s.leave(.home)
        XCTAssertTrue(Campaign.load(from:store).started)
    }

    @MainActor
    func testVoiceMastersAndMovieControls() throws {
        for (key, cues) in Recordings.tracks {
            let voice = try XCTUnwrap(Feedback.audio("voice-" + key, ext: "m4a"))
            XCTAssertEqual(voice.duration, cues.reduce(0) { $0 + $1.duration }, accuracy: 0.12, key)
        }
        for model in Model.allCases {
            for id in [0,1,2,3,4,7] {
                let key = "react-" + model.name.lowercased() + "-" + String(id)
                XCTAssertNotNil(Feedback.audio(key, ext: "m4a"), key)
            }
        }
        var p = Preferences.defaults
        let film = Projector(.victory(.pulse))
        XCTAssertNotNil(film.player)
        p.sound = false
        film.mix(p)
        XCTAssertEqual(film.player?.volume, 0)
        var calls = 0
        film.tick(p, quiet: true) { calls += 1 }
        film.suspend()
        film.skip { calls += 1 }
        film.skip { calls += 1 }
        film.tick(p, quiet: false) { calls += 1 }
        XCTAssertTrue(film.track.finished)
        XCTAssertEqual(calls, 1)
    }
}

extension ArenaTests {
    @MainActor
    func testSelectedBallColorInBothModes() throws {
        let name = UUID().uuidString
        let store = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { store.removePersistentDomain(forName: name) }
        let session = Session(store: store)
        session.progress.begin()
        session.progress.ballColor = .violet
        let restored = Session(store: store)
        let ball = try XCTUnwrap(restored.arena.childNode(withName: "matchBall") as? SKSpriteNode)
        // SpriteKit can round RGBA channels when it stores a tint. Compare
        // the displayed color to within a single 8-bit step per channel.
        func assertTint(_ shade: BallColor, line: UInt = #line) {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            var er: CGFloat = 0, eg: CGFloat = 0, eb: CGFloat = 0, ea: CGFloat = 0
            XCTAssertTrue(ball.color.getRed(&r, green: &g, blue: &b, alpha: &a), line: line)
            XCTAssertTrue(shade.ink.getRed(&er, green: &eg, blue: &eb, alpha: &ea), line: line)
            XCTAssertEqual(r, er, accuracy: 1.0 / 255, line: line)
            XCTAssertEqual(g, eg, accuracy: 1.0 / 255, line: line)
            XCTAssertEqual(b, eb, accuracy: 1.0 / 255, line: line)
            XCTAssertEqual(a, ea, accuracy: 1.0 / 255, line: line)
            XCTAssertEqual(ball.colorBlendFactor, 1, line: line)
        }
        restored.challenge(.trace, .practice)
        assertTint(.violet)
        restored.leave(.home)
        restored.progress.ballColor = .cyan
        restored.challenge(.pulse, .story)
        restored.finishFilm()
        assertTint(.cyan)
        restored.arena.begin()
        assertTint(.cyan)
        restored.leave(.home)
        restored.progress.ballColor = .white
        restored.challenge(.pulse, .practice)
        XCTAssertEqual(ball.colorBlendFactor, 0)
        restored.leave(.home)
    }

    @MainActor
    func testCustomizationPreviewDrawsArtAndBallColor() throws {
        let width = 390, height = 178
        var skin = Campaign()
        for scheme in [ColorScheme.light, .dark] { for shade in BallColor.allCases {
            skin.ballColor = shade
            let renderer = ImageRenderer(content: SkinPreview(skin: skin)
                .frame(width: CGFloat(width), height: CGFloat(height))
                .environment(\.colorScheme, scheme))
            renderer.scale = 1
            let image = try XCTUnwrap(renderer.cgImage)
            let space = try XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB))
            var bytes = [UInt8](repeating: 0, count: width * height * 4)
            try bytes.withUnsafeMutableBytes { buffer in
                let context = try XCTUnwrap(CGContext(
                    data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                    bytesPerRow: width * 4, space: space,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
                context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            }
            func pixel(_ x: Int, _ y: Int) -> [CGFloat] {
                (0..<4).map { CGFloat(bytes[(y * width + x) * 4 + $0]) / 255 }
            }
            // The arena fills the card, so a clear corner means its art is missing.
            XCTAssertEqual(pixel(10, 10)[3], 1, accuracy: 0.01, "arena art, \(shade), \(scheme)")
            // The ball's white center sits 35 points right of the middle, 70 down.
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            XCTAssertTrue(shade.ink.getRed(&r, green: &g, blue: &b, alpha: &a))
            for (shown, wanted) in zip(pixel(230, 70), [r, g, b, a]) {
                XCTAssertEqual(shown, wanted, accuracy: 0.04, "ball, \(shade), \(scheme)")
            }
        } }
    }

    @MainActor
    func testSnapshots() async throws {
        let saved = """
        {"cleared":3,"revealed":false,"flawless":true,"started":true,"victories":4,
         "bestRally":12,"paddle":0,"trail":3,"court":2,"ballShade":"coral"}
        """
        for (style, label) in [(UIUserInterfaceStyle.light, "light"), (.dark, "dark")] {
            let name = UUID().uuidString
            let store = try XCTUnwrap(UserDefaults(suiteName: name))
            defer { store.removePersistentDomain(forName: name) }
            store.set(Data(saved.utf8), forKey: "campaign.v1")
            let s = Session(store: store)
            let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.first as? UIWindowScene)
            let window = UIWindow(windowScene: scene)
            window.overrideUserInterfaceStyle = style
            window.rootViewController = UIHostingController(rootView: NavigationStack {
                Workshop(s: s).navigationBarTitleDisplayMode(.inline)
            }.tint(style == .light ? .indigo : .cyan))
            window.makeKeyAndVisible()
            try await Task.sleep(nanoseconds: 2_000_000_000)
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1.5
            let shot = UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { _ in
                _ = window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
            }
            let data = try XCTUnwrap(shot.jpegData(compressionQuality: 0.85))
            try data.write(to: URL(fileURLWithPath: "/tmp/anomaly-\(label).jpg"))
            window.isHidden = true
        }
    }

    private func result(against m: Model, trackBall: Bool = true) -> Readout {
        var match = Match(seed: 18, model: m)
        match.start()
        for frame in 0..<18000 {
            if trackBall && frame % 5 == 0 { match.target = match.ball.x }
            match.advance(1.0 / 60)
            if match.score.winner != nil { break }
        }
        return Readout(match)
    }

    @MainActor
    func testWinPlaysFilmAndNextIntroBeforeServe() throws {
        let name = UUID().uuidString
        let store = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { store.removePersistentDomain(forName: name) }
        let s = Session(store: store)
        s.options.sound = false
        s.progress.begin()
        s.challenge(.pulse, .story)
        s.finishFilm()
        for m in Model.standard {
            XCTAssertEqual(s.arena.match.model, m)
            XCTAssertEqual(s.status.phase, .serving)
            let win = result(against: m)
            s.arena.onChange?(win)
            s.arena.onChange?(win)
            XCTAssertEqual(s.progress.victories, m.id)
            XCTAssertEqual(s.film, .victory(m))
            s.finishFilm()
            if m == .ascend {
                XCTAssertEqual(s.film, .reveal)
                XCTAssertTrue(s.progress.pendingReveal)
                s.finishFilm()
                XCTAssertTrue(s.progress.revealed)
            }
            let next = try XCTUnwrap(Model(rawValue: m.id + 1))
            XCTAssertEqual(s.film, .intro(next))
            s.finishFilm()
            XCTAssertNil(s.film)
            XCTAssertEqual(s.page, .match)
            XCTAssertEqual(s.model, next)
            XCTAssertEqual(s.status.phase, .ready)
            XCTAssertEqual(s.lastVictory?.score, win.score)
            s.arena.begin()
            XCTAssertNil(s.lastVictory)
        }
        s.arena.onChange?(result(against: .anomaly))
        XCTAssertEqual(s.film, .ending)
        s.finishFilm()
        XCTAssertNil(s.film)
        XCTAssertEqual(s.status.score.winner, .human)
        XCTAssertEqual(Campaign.load(from: store).cleared, 11)
    }

    @MainActor
    func testRematchLossAndPracticeDoNotAdvance() throws {
        let name = UUID().uuidString
        let store = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { store.removePersistentDomain(forName: name) }
        let s = Session(store: store)
        s.options.sound = false
        s.progress.begin()
        s.challenge(.pulse, .story)
        s.finishFilm()
        let win = result(against: .pulse)
        s.arena.onChange?(win)
        s.finishFilm()
        s.finishFilm()
        s.retryPrevious()
        XCTAssertEqual(s.arena.match.model, .pulse)
        XCTAssertEqual(s.status.phase, .serving)
        s.arena.onChange?(result(against: .pulse, trackBall: false))
        XCTAssertEqual(s.status.score.winner, .pulse)
        XCTAssertNil(s.film)
        s.leave(.home)
        s.challenge(.pulse, .practice)
        s.arena.onChange?(win)
        XCTAssertNil(s.film)
        XCTAssertEqual(s.progress.victories, 1)
    }

    @MainActor
    func testReturningPlayerHearsWagerOnceWithoutLosingProgress() throws {
        let name = UUID().uuidString
        let store = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { store.removePersistentDomain(forName: name) }
        let legacy = """
        {"cleared":3,"revealed":false,"flawless":true,"started":true,"victories":4,
         "bestRally":12,"paddle":2,"trail":1,"court":3,"ballShade":"mint"}
        """
        store.set(Data(legacy.utf8), forKey: "campaign.v1")
        let s = Session(store: store)
        s.campaign()
        XCTAssertEqual(s.film, .opening)
        s.finishFilm()
        XCTAssertEqual(s.page, .profile(.vector, .story))
        let restored = Session(store: store)
        restored.campaign()
        XCTAssertNil(restored.film)
        XCTAssertEqual(restored.page, .profile(.vector, .story))
        XCTAssertEqual(restored.progress.ballColor, .mint)
        XCTAssertEqual(restored.progress.cleared, 3)
        XCTAssertEqual(restored.progress.bestRally, 12)
        restored.campaign(fromBeginning: true)
        XCTAssertEqual(restored.film, .opening)
        restored.finishFilm()
        XCTAssertEqual(restored.page, .profile(.pulse, .story))
        XCTAssertEqual(restored.progress.cleared, 3)
        XCTAssertEqual(restored.progress.ballColor, .mint)
        restored.progress.reset(confirmed: true)
        restored.campaign()
        XCTAssertEqual(restored.film, .opening)
        restored.finishFilm()
        XCTAssertEqual(restored.page, .profile(.pulse, .story))
    }

    @MainActor
    func testReelSkipsAndExitKeepProgress() throws {
        let name = UUID().uuidString
        let store = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { store.removePersistentDomain(forName: name) }
        let s = Session(store: store)
        var score = Score()
        for _ in 0..<5 { score.award(.human) }
        s.progress.record(.pulse, mode: .story, score: score, longest: 2)
        let before = s.progress
        s.page = .archive
        s.watchStory()
        XCTAssertEqual(s.film, .opening)
        s.finishFilm()
        XCTAssertEqual(s.film, .intro(.pulse))
        s.stopStory()
        XCTAssertNil(s.film)
        s.watchStory()
        for expected in before.storySoFar {
            XCTAssertEqual(s.film, expected)
            s.finishFilm()
        }
        XCTAssertNil(s.film)
        XCTAssertNil(s.reelPosition)
        XCTAssertEqual(s.progress, before)
        XCTAssertEqual(s.page, .archive)
    }
}
#endif
