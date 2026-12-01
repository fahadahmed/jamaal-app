//
//  StoreShotsUITests.swift
//  JamaalUITests
//

import XCTest

/// Takes the raw App Store pictures on an iPad in landscape (#362): the store dataset, Light appearance, a picture of the whole screen
/// attached to the results under the name `build.py` expects. It only runs when asked (`JAMAAL_STORE_SHOTS=1`, which
/// `assets/appstore/capture-ipad.sh` sets), so a normal run of the UI tests skips it.
final class StoreShotsUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
        try XCTSkipUnless(ProcessInfo.processInfo.environment["JAMAAL_STORE_SHOTS"] == "1", "only when making the store pictures")
    }

    private var isPad: Bool { UIDevice.current.userInterfaceIdiom == .pad }

    override func tearDown() { XCUIDevice.shared.orientation = .portrait }

    /// `-JamaalDayStartMinute 0` pins the flows to the same at every hour, but it also makes Night Planning say the working day starts at
    /// 00:00; the Night Planning pictures leave it out, so capture between 08:00 and midnight (the script says so).
    private func shot(_ name: String, _ extra: [String] = [], pinDay: Bool = true, then act: ((XCUIApplication) -> Void)? = nil) {
        let app = XCUIApplication()
        app.launchArguments = ["-JamaalInMemory", "-JamaalStoreShots", "-JamaalWeekdayLevel", "medium"] + (pinDay ? ["-JamaalDayStartMinute", "0"] : []) + extra
        app.launch()
        sleep(8)
        act?(app)
        let picture = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        picture.name = name
        picture.lifetime = .keepAlways
        add(picture)
        app.terminate()
    }

    @MainActor
    func testTheIPadInLandscape() throws {
        try XCTSkipUnless(isPad, "the iPad pictures")
        XCUIDevice.shared.orientation = .landscapeLeft
        sleep(2)
        shot("1-today", ["-JamaalWellbeing", "steady"])
        shot("1b-today-open", ["-JamaalWellbeing", "steady", "-JamaalOpenTask"])
        shot("2-night-build", ["-JamaalEvening", "-JamaalPlan", "3"], pinDay: false)
        shot("2-night-load", ["-JamaalEvening", "-JamaalPlan", "4"], pinDay: false)
        shot("3-habits-open", ["-JamaalTab", "habits", "-JamaalOpenHabit"])
        shot("4-anchors-open", ["-JamaalTab", "anchors", "-JamaalOpenRule", "-JamaalAnchorRules"])
        shot("5-wellbeing", ["-JamaalTab", "wellbeing", "-JamaalWellbeing", "steady"])
        shot("6-focus", ["-JamaalBegin", "-JamaalOpenFocus"])
    }

    /// The iPhone screens that need a tap or a scroll to reach, so `simctl` alone cannot take them: Today with its tasks in view, Coming up
    /// and Day review (v1 enhancements, #383 to #389). Run by `assets/appstore/capture-iphone-extra.sh`.
    @MainActor
    func testTheIPhoneScreensThatNeedATap() throws {
        try XCTSkipUnless(!isPad, "the iPhone pictures")
        XCUIDevice.shared.orientation = .portrait
        func scroll(_ app: XCUIApplication, until element: XCUIElement) { for _ in 0..<8 where !element.isHittable { app.swipeUp() } }
        shot("1c-today-tasks", ["-JamaalWellbeing", "steady", "-JamaalNextGap", "-JamaalCompactToday"]) { app in
            app.swipeUp(); sleep(1)
        }
        shot("7-coming-up", ["-JamaalComingUp", "-JamaalCompactToday"]) { app in
            let row = app.buttons["comingUpRow"]
            scroll(app, until: row); row.tap(); sleep(2)
        }
        shot("8-day-review", ["-JamaalPastDays", "-JamaalCompactToday"]) { app in
            let row = app.buttons["yesterdayRow"]
            scroll(app, until: row); row.tap(); sleep(2)
        }
    }
}
