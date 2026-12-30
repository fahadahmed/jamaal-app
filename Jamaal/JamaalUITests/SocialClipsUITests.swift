//
//  SocialClipsUITests.swift
//  JamaalUITests
//

import XCTest

/// Drives the app through a short, calm run for a social video, while `assets/appstore/make-clip.sh` records the simulator's screen (#440).
/// A real recording of the real app, with no camera. It only runs when asked (`JAMAAL_SOCIAL_CLIPS=1`), so a normal run skips it.
/// `JAMAAL_THEME` is `light` or `dark`.
final class SocialClipsUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
        try XCTSkipUnless(ProcessInfo.processInfo.environment["JAMAAL_SOCIAL_CLIPS"] == "1", "only when making the social clips")
        let wantsIPad = name.contains("IPad")                  // the iPad previews (#462) run on an iPad, the rest on an iPhone
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == (wantsIPad ? .pad : .phone), wantsIPad ? "the iPad previews" : "the iPhone clips")
    }

    private func launch(_ extra: [String], pinDay: Bool = true, landscape: Bool = false) -> XCUIApplication {
        let theme = ProcessInfo.processInfo.environment["JAMAAL_THEME"] ?? "light"
        let app = XCUIApplication()
        // For a general audience: no prayer times in the sample data. The Islamic clips are made with `JAMAAL_PRAYER=1`.
        let general = ProcessInfo.processInfo.environment["JAMAAL_PRAYER"] == "1" ? [] : ["-JamaalNoPrayer"]
        app.launchArguments = ["-JamaalInMemory", "-JamaalStoreShots", "-JamaalWeekdayLevel", "medium", "-JamaalTheme", theme]
            + (pinDay ? ["-JamaalDayStartMinute", "0"] : []) + general + extra
        XCUIDevice.shared.orientation = landscape ? .landscapeLeft : .portrait
        app.launch()
        return app
    }

    /// A slow drag, so the scroll reads as calm on a video.
    private func glide(_ app: XCUIApplication, up: Bool, quickly: Bool = false) {
        let top = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.30))
        let bottom = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.72))
        (up ? bottom : top).press(forDuration: 0.05, thenDragTo: up ? top : bottom, withVelocity: quickly ? .default : .slow, thenHoldForDuration: 0.3)
    }

    /// Night Planning, step 3 (Build tomorrow): tomorrow's shape with its fixed points, a slow look down it, then on to the load check
    /// ("About right"). Opened with `-JamaalEvening -JamaalPlan 3`, and without the day-start pin, so it says 08:00 to 19:00.
    @MainActor
    func testNightPlanning() throws {
        let app = launch(["-JamaalEvening", "-JamaalPlan", "3"], pinDay: false)
        sleep(3)                       // the shape, held
        glide(app, up: true); sleep(2) // down the day's fixed points to the tasks
        glide(app, up: false); sleep(1)
        let next = app.buttons["planContinue"]
        if next.waitForExistence(timeout: 5) { next.tap() }
        sleep(4)                       // the load check, "About right", held
        app.terminate()
    }

    /// Anchors: the fixed points of a day, then one opened to show its coming-up times.
    @MainActor
    func testAnchors() throws {
        let app = launch(["-JamaalTab", "habits", "-JamaalAnchorRules"])
        sleep(4)                       // the list, held
        let rule = app.staticTexts["School run"].firstMatch
        if rule.waitForExistence(timeout: 5) { rule.tap() }
        sleep(3)                       // its coming-up times
        glide(app, up: true); sleep(2)
        app.terminate()
    }

    /// An App Store preview of Today (#462): a real run through the app, with no device frame and no headline. The headline, a slow look
    /// down to the tasks, a task ticked off, then Night Planning for tomorrow as far as the load check.
    @MainActor
    func testPreviewToday() throws {
        let app = launch(["-JamaalWellbeing", "steady", "-JamaalNextGap", "-JamaalCompactToday"])
        sleep(2)
        glide(app, up: true, quickly: true); sleep(1)
        let tick = app.buttons["Mark Reply to Sam done"]
        if tick.waitForExistence(timeout: 5) { tick.tap() }
        sleep(1)
        glide(app, up: false, quickly: true)
        let plan = app.buttons["planTomorrow"]
        if plan.waitForExistence(timeout: 5) { plan.tap() }
        sleep(1)
        for _ in 0..<2 {                                       // Review, then Carry forward, then Build
            let next = app.buttons["planContinue"]
            if next.waitForExistence(timeout: 5) { next.tap() }
            sleep(1)
        }
        glide(app, up: true, quickly: true); sleep(1)
        let load = app.buttons["planContinue"]
        if load.waitForExistence(timeout: 5) { load.tap() }
        sleep(3)                                               // the load check, held
        app.terminate()
    }

    /// An App Store preview of Today on the iPad (#462), landscape: a task open beside the list, one ticked off, then Night Planning's Build step.
    @MainActor
    func testPreviewIPadToday() throws {
        let app = launch(["-JamaalWellbeing", "steady", "-JamaalOpenTask", "-JamaalNextGap"], landscape: true)
        sleep(3)
        let tick = app.buttons["Mark Reply to Sam done"]
        if tick.waitForExistence(timeout: 5) { tick.tap() }
        sleep(2)
        let plan = app.buttons["planTomorrow"]
        if plan.waitForExistence(timeout: 5) { plan.tap() }
        sleep(2)
        for _ in 0..<2 {                                       // Review, then Carry forward, then Build
            let next = app.buttons["planContinue"]
            if next.waitForExistence(timeout: 5) { next.tap() }
            sleep(2)
        }
        sleep(4)                                               // Build, held
        let next = app.buttons["planContinue"]
        if next.waitForExistence(timeout: 5) { next.tap() }
        sleep(3)                                               // the load check
        app.terminate()
    }

    /// An App Store preview of Habits and Anchors on the iPad (#462), landscape: Water open beside the list and counted up, then an Anchor rule.
    @MainActor
    func testPreviewIPadHabits() throws {
        let app = launch(["-JamaalTab", "habits", "-JamaalOpenHabit", "-JamaalAnchorRules"], landscape: true)
        sleep(3)
        let add = app.buttons["Add one to Water"]
        for _ in 0..<3 where add.waitForExistence(timeout: 3) { add.tap(); sleep(2) }
        sleep(2)
        let anchors = app.descendants(matching: .any).matching(NSPredicate(format: "label == 'Anchors'")).firstMatch   // the sidebar, on a wide layout
        if anchors.waitForExistence(timeout: 5) { anchors.tap() }
        sleep(2)
        let rule = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'School run'")).firstMatch
        if rule.waitForExistence(timeout: 5) { rule.tap() }
        sleep(4)
        app.terminate()
    }

    /// Turns the iPad to landscape and leaves it there, before a preview is recorded: a recording keeps the orientation it started in (#462).
    @MainActor
    func testRotateIPadToLandscape() throws {
        XCUIDevice.shared.orientation = .landscapeLeft
        sleep(2)
    }

    /// An App Store preview of Habits and Anchors (#462): the Water habit counted up, its grid, then the Anchors list and one rule.
    @MainActor
    func testPreviewHabits() throws {
        let app = launch(["-JamaalTab", "habits", "-JamaalAnchorRules"])    // opens on the Anchors list: go to Habits first
        let habits = app.buttons["segment-habits"]
        if habits.waitForExistence(timeout: 8) { habits.tap() }
        sleep(1)
        let water = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Water'")).firstMatch
        if water.waitForExistence(timeout: 8) { water.tap() }
        sleep(2)
        let add = app.buttons["Add one to Water"]
        for _ in 0..<2 where add.waitForExistence(timeout: 3) { add.tap(); sleep(1) }
        sleep(1)
        let back = app.buttons["Back"]
        if back.waitForExistence(timeout: 3) { back.tap() }
        sleep(1)
        let anchors = app.buttons["segment-anchors"]
        if anchors.waitForExistence(timeout: 5) { anchors.tap() }
        sleep(2)
        let rule = app.staticTexts["School run"].firstMatch
        if rule.waitForExistence(timeout: 5) { rule.tap() }
        sleep(3)
        app.terminate()
    }

    /// Today: the headline, then the list, and back.
    @MainActor
    func testToday() throws {
        let app = launch(["-JamaalWellbeing", "steady", "-JamaalNextGap", "-JamaalCompactToday"])
        sleep(3)                       // the headline, held
        glide(app, up: true); sleep(2)
        glide(app, up: true); sleep(2) // the task list
        glide(app, up: false); sleep(1)
        glide(app, up: false); sleep(2)
        app.terminate()
    }
}
