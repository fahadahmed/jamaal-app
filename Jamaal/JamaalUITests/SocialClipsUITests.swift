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
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .phone, "the iPhone clips")
    }

    private func launch(_ extra: [String], pinDay: Bool = true) -> XCUIApplication {
        let theme = ProcessInfo.processInfo.environment["JAMAAL_THEME"] ?? "light"
        let app = XCUIApplication()
        app.launchArguments = ["-JamaalInMemory", "-JamaalStoreShots", "-JamaalWeekdayLevel", "medium", "-JamaalTheme", theme]
            + (pinDay ? ["-JamaalDayStartMinute", "0"] : []) + extra
        XCUIDevice.shared.orientation = .portrait
        app.launch()
        return app
    }

    /// A slow drag, so the scroll reads as calm on a video.
    private func glide(_ app: XCUIApplication, up: Bool) {
        let top = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.30))
        let bottom = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.72))
        (up ? bottom : top).press(forDuration: 0.05, thenDragTo: up ? top : bottom, withVelocity: .slow, thenHoldForDuration: 0.4)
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
