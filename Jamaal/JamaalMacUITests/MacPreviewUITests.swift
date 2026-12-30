//
//  MacPreviewUITests.swift
//  JamaalMacUITests
//

import XCTest
import AppKit

/// The run that is screen-recorded into the Mac's App Store app preview (#462). Slow and steady, like a person showing the app: Today, a task
/// ticked, Night Planning to the load check, Habits with Water counted up, then an Anchor rule. It drives the real desktop, so keep your hands
/// off the mouse and keyboard while it runs. It attaches where the window is (the screen's size and the window's frame, in points) so
/// `assets/appstore/build-mac-preview.py` can crop the screen recording to it. Run it with `assets/appstore/make-mac-preview.sh`.
final class MacPreviewUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
        try XCTSkipUnless(ProcessInfo.processInfo.environment["JAMAAL_MAC_PREVIEW"] == "1", "only when making the Mac app preview")
    }

    @MainActor
    func testMacPreview() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-JamaalInMemory", "-JamaalStoreShots", "-JamaalNoPrayer", "-JamaalWeekdayLevel", "medium", "-JamaalDayStartMinute", "0",
                               "-JamaalTheme", "light", "-JamaalMacWindow", "1280x720", "-ApplePersistenceIgnoreState", "YES",
                               "-JamaalWellbeing", "steady", "-JamaalOpenTask", "-JamaalNextGap", "-JamaalAnchorRules"]
        app.launch()
        app.activate()
        let window = app.windows.firstMatch
        XCTAssertTrue(window.waitForExistence(timeout: 30))
        sleep(3)
        let screen = NSScreen.main?.frame.size ?? .zero
        let note = XCTAttachment(string: "{\"screenWidth\": \(screen.width), \"screenHeight\": \(screen.height), \"x\": \(window.frame.minX), \"y\": \(window.frame.minY), \"width\": \(window.frame.width), \"height\": \(window.frame.height)}")
        note.name = "window"
        note.lifetime = .keepAlways
        add(note)

        sleep(2)                                                     // Today, with a task open beside the list
        let tick = app.buttons["Mark Reply to Sam done"]
        if tick.waitForExistence(timeout: 5) { tick.click() }
        sleep(2)
        app.typeKey("p", modifierFlags: [.command, .shift])          // Night Planning, opened as a person does
        let next = app.buttons["planContinue"]
        XCTAssertTrue(next.waitForExistence(timeout: 15), "Night Planning opens")
        sleep(2)
        for _ in 0..<2 { next.click(); sleep(2) }                    // Review, Carry forward, then Build
        sleep(2)
        next.click(); sleep(3)                                       // the load check
        app.typeKey(.escape, modifierFlags: [])
        sleep(1)

        app.typeKey("2", modifierFlags: .command)                    // Habits
        sleep(2)
        let water = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'Water'")).firstMatch
        if water.waitForExistence(timeout: 8) { water.click() }
        sleep(2)
        let add = app.buttons["Add one to Water"]
        for _ in 0..<2 where add.waitForExistence(timeout: 3) { add.click(); sleep(1) }
        sleep(1)
        app.typeKey("3", modifierFlags: .command)                    // Anchors
        sleep(2)
        let rule = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH 'School run'")).firstMatch
        if rule.waitForExistence(timeout: 8) { rule.click() }
        sleep(3)
        app.terminate()
    }
}
