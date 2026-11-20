import XCTest

/// Tests the actual installed TV app. Every input uses the Siri Remote API.
final class TallyRemoteTests: XCTestCase {
    private let remote = XCUIRemote.shared
    private let app = XCUIApplication(bundleIdentifier: "com.nathanfennel.RacetoDogMountain")
    override func setUp() { continueAfterFailure = false }
    private func launch(local: Bool = true, size: Int = 4, still: Bool = false, session: String = UUID().uuidString) {
        app.launchArguments = ["-MountainUITests", "-MountainTestSession", session,
            "-tv.local", local ? "YES" : "NO", "-tv.size", String(size), "-tv.difficulty", "0",
            "-animationsEnabled", still ? "NO" : "YES"]
        app.launch()
        XCTAssertTrue(action("play").waitForExistence(timeout: 15))
    }
    private func action(_ id: String) -> XCUIElement { app.buttons["tv.action." + id] }
    private func focus(_ element: XCUIElement, _ direction: XCUIRemote.Button, limit: Int = 40) {
        for _ in 0..<limit {
            if element.exists && element.hasFocus { return }
            remote.press(direction)
        }
        XCTFail("Cannot focus \(element)\n\(app.debugDescription)")
    }
    private func select() { remote.press(.select) }
    private func photo(_ name: String) {
        let a = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        a.name = name; a.lifetime = .keepAlways; add(a)
        let directory = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("TallyRemoteProof", isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try? XCUIScreen.main.screenshot().pngRepresentation.write(to: directory.appendingPathComponent(name + ".png"))
    }
    private var moves: XCUIElementQuery { app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'tv.tile.'")) }
    private func eventually(_ message: String, timeout: Double = 10, _ predicate: @escaping () -> Bool) {
        let end = Date().addingTimeInterval(timeout)
        while Date() < end { if predicate() { return }; Thread.sleep(forTimeInterval: 0.1) }
        XCTFail(message + "\n" + app.debugDescription)
    }
    private func leaveGame() {
        remote.press(.menu)
        XCTAssertTrue(action("stay").waitForExistence(timeout: 5))
        focus(action("leave"), .right); select()
        XCTAssertTrue(action("resume").waitForExistence(timeout: 5))
    }
    func testGuideNextPreviousBackAndReopen() {
        launch()
        focus(action("help"), .right); select()
        let next = app.buttons["tutorial-next"], back = app.buttons["tutorial-back"]
        XCTAssertTrue(next.waitForExistence(timeout: 5))
        photo("Guide-initial")
        XCTAssertTrue(next.hasFocus)
        select()
        eventually("Guide advances") { self.app.staticTexts["tutorial-progress"].label == "Step 2 of 5" }
        photo("Guide-forward")
        focus(back, .left); select()
        eventually("Guide reverses") { self.app.staticTexts["tutorial-progress"].label == "Step 1 of 5" }
        photo("Guide-reversed")
        focus(next, .right)
        for step in 2...5 {
            select()
            eventually("Guide reaches step \(step)") { self.app.staticTexts["tutorial-progress"].label == "Step \(step) of 5" }
        }
        photo("Guide-complete")
        select()
        XCTAssertTrue(action("help").waitForExistence(timeout: 5))
        select()
        XCTAssertTrue(next.waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["tutorial-progress"].label, "Step 1 of 5")
        remote.press(.menu)
        XCTAssertTrue(action("help").waitForExistence(timeout: 5))
    }
    func testPlayerRosterAnd15Preview() {
        launch()
        Thread.sleep(forTimeInterval: 3.2); photo("Home-full-title")
        focus(action("player"), .right); select()
        focus(app.buttons["tv.local"], .left)
        XCTAssertTrue(app.buttons["tv.local"].label.contains("2 players")); photo("Player-two-player")
        focus(app.buttons["tv.roster.bea"], .right)
        XCTAssertTrue(app.buttons["tv.roster.bea"].label.contains("Level 2")); photo("Player-new-rivals")
        select()
        focus(action("size"), .right); select()
        focus(app.buttons["tv.size.6"], .right)
        focus(app.buttons["tv.size.15"], .down)
        XCTAssertEqual(app.staticTexts["tv.size.preview"].label, "15 × 15"); photo("Board-size-15-preview")
        select()
        focus(action("play"), .left); select()
        XCTAssertTrue(moves.firstMatch.waitForExistence(timeout: 5))
        XCTAssertEqual(moves.count, 15)
        XCTAssertEqual(app.otherElements["tv.score.1"].label, "Bea")
        photo("Board-15-ready")
        select()
        eventually("Computer scores", timeout: 15) { (Int(self.app.otherElements["tv.score.1"].value as? String ?? "") ?? 0) > 0 }
        photo("Board-15-after-computer")
        leaveGame()
        focus(action("player"), .right); select()
        XCTAssertTrue(app.buttons["tv.roster.bea"].hasFocus)
    }
    func testLocalRoundResultsAndResume() {
        let session = UUID().uuidString
        launch(session: session)
        select()
        XCTAssertTrue(moves.firstMatch.waitForExistence(timeout: 5))
        select()
        eventually("Local turn changes") { (Int(self.app.otherElements["tv.score.0"].value as? String ?? "") ?? 0) > 0 }
        let score = app.otherElements["tv.score.0"].value as? String
        photo("Local-first-move")
        leaveGame()
        app.terminate(); app.launch()
        focus(action("resume"), .right); select()
        XCTAssertEqual(app.otherElements["tv.score.0"].value as? String, score)
        for _ in 0..<20 {
            if action("newGame").exists { break }
            eventually("A legal tile or New Game receives focus") {
                self.action("newGame").exists || self.moves.allElementsBoundByIndex.contains(where: \.hasFocus)
            }
            if action("newGame").exists { break }
            select()
        }
        eventually("New Game appears") { self.action("newGame").exists && self.action("newGame").hasFocus }
        XCTAssertFalse(app.buttons.matching(NSPredicate(format: "label CONTAINS 'Replay'")).firstMatch.exists)
        photo("Result-owner-and-turn-order")
        XCTAssertTrue(app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS 'turn 1'")).firstMatch.exists)
        select()
        XCTAssertTrue(moves.firstMatch.waitForExistence(timeout: 5))
        XCTAssertEqual(app.otherElements["tv.score.0"].value as? String, "0")
        photo("New-game-after-result")
    }
    func testStillGuide() {
        launch(still: true)
        focus(action("help"), .right); select()
        let next = app.buttons["tutorial-next"]
        XCTAssertTrue(next.waitForExistence(timeout: 5)); select()
        eventually("Still guide advances") { self.app.staticTexts["tutorial-progress"].label == "Step 2 of 5" }
        photo("Guide-motion-disabled")
        focus(app.buttons["tutorial-back"], .left); select()
        XCTAssertEqual(app.staticTexts["tutorial-progress"].label, "Step 1 of 5")
        remote.press(.menu)
        XCTAssertTrue(action("help").exists)
    }

    func testSystemReduceMotion() {
        let settings = XCUIApplication(bundleIdentifier: "com.apple.TVSettings")
        settings.launch()
        for _ in 0..<5 {
            if settings.cells["Accessibility"].exists { break }
            remote.press(.menu)
        }
        focus(settings.cells["Accessibility"], .down, limit: 15); select()
        focus(settings.cells["Motion"], .down, limit: 10); select()
        print("MOTION TREE\n" + settings.debugDescription)
        let reduced = settings.cells["Reduce Motion"]
        XCTAssertTrue(reduced.waitForExistence(timeout: 5))
        focus(reduced, .down, limit: 5)
        let wasOn = reduced.value as? String == "On"
        if !wasOn { select() }
        XCTAssertEqual(reduced.value as? String, "On")
        photo("System-reduce-motion-on")
        launch(still: false)
        focus(action("help"), .right); select()
        XCTAssertTrue(app.buttons["tutorial-next"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["tutorial-next"].hasFocus)
        select()
        eventually("Reduced Motion guide advances") { self.app.staticTexts["tutorial-progress"].label == "Step 2 of 5" }
        photo("Guide-system-reduce-motion")
        focus(app.buttons["tutorial-back"], .left); select()
        XCTAssertEqual(app.staticTexts["tutorial-progress"].label, "Step 1 of 5")
        remote.press(.menu)
        XCTAssertTrue(action("help").exists)
        settings.activate()
        if !wasOn {
            focus(reduced, .down, limit: 5); select()
            XCTAssertEqual(reduced.value as? String, "Off")
        }
    }

    func testComputerPresentation() {
        launch(local: false, size: 4)
        select()
        XCTAssertTrue(moves.firstMatch.waitForExistence(timeout: 5))
        XCTAssertTrue(moves.allElementsBoundByIndex.contains(where: \.hasFocus))
        photo("Computer-round-ready")
        print("COMPUTER RECORDING READY")
        Thread.sleep(forTimeInterval: 2)
        select()
        Thread.sleep(forTimeInterval: 0.38)
        photo("Computer-pick-before-resolution")
        Thread.sleep(forTimeInterval: 0.18)
        photo("Computer-points-flight")
        eventually("Computer completes its first turn") {
            (Int(self.app.otherElements["tv.score.1"].value as? String ?? "") ?? 0) > 0
        }
        Thread.sleep(forTimeInterval: 0.8)
        photo("Computer-round-last-score")
        leaveGame()
    }
    func testTopShelf() {
        let home = XCUIApplication(bundleIdentifier: "com.apple.HeadBoard")
        func openShelf() {
            // Holding Back returns to Home consistently on this tvOS runtime.
            remote.press(.menu, forDuration: 2)
            let icon = home.icons["Tally Tangle"]
            XCTAssertTrue(icon.waitForExistence(timeout: 10))
            if !icon.hasFocus { remote.press(.down) }
            if !icon.hasFocus {
                let current = home.icons.allElementsBoundByIndex.first(where: \.hasFocus)
                let direction: XCUIRemote.Button = (current?.frame.midX ?? 0) > icon.frame.midX ? .left : .right
                focus(icon, direction, limit: 5)
            }
            XCTAssertTrue(home.cells["Choose a tile"].waitForExistence(timeout: 10))
            photo("Top-shelf-and-layered-icon")
            remote.press(.up)
        }
        launch(local: false)
        openShelf()
        focus(home.cells["Choose a tile"], .left, limit: 4)
        photo("Top-shelf-choose-focused")
        select()
        XCTAssertTrue(app.buttons["tutorial-next"].waitForExistence(timeout: 10))
        XCTAssertEqual(app.staticTexts["tutorial-progress"].label, "Step 1 of 5")
        photo("Top-shelf-opened-guide")
        remote.press(.menu)
        openShelf()
        focus(home.cells["Follow the score"], .right, limit: 4)
        photo("Top-shelf-score-focused")
        select()
        XCTAssertTrue(app.buttons["tutorial-next"].waitForExistence(timeout: 10))
        XCTAssertEqual(app.staticTexts["tutorial-progress"].label, "Step 5 of 5")
        remote.press(.menu)
        openShelf()
        focus(home.cells["Pass & Play"], .right, limit: 4)
        photo("Top-shelf-together-focused")
        select()
        XCTAssertTrue(app.buttons["tv.local"].waitForExistence(timeout: 10))
        eventually("Shelf focuses the two-player card after the page mounts") {
            self.app.buttons["tv.local"].hasFocus
        }
        photo("Top-shelf-opened-player")
    }
}
