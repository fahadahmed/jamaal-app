//
//  CalmJanuaryUITests.swift
//  JamaalUITests
//

import XCTest

/// The January card on Today (docs/journeys/calm-january.md, #455). `-JamaalCalmJanuary` shows it whatever the date; without it a debug
/// in-memory run never shows it, so the other tests do not change when the real calendar reaches January.
final class CalmJanuaryUITests: XCTestCase {

    override func setUpWithError() throws { continueAfterFailure = false }

    @MainActor
    private func launch(sample: Bool, january: Bool = true) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-JamaalInMemory", "-JamaalDayStartMinute", "0", "-JamaalWeekdayLevel", "medium"]
            + (january ? ["-JamaalCalmJanuary"] : []) + (sample ? ["-JamaalSampleData"] : [])
        app.launch()
        return app
    }

    private func element(_ id: String, in app: XCUIApplication) -> XCUIElement { app.descendants(matching: .any)[id].firstMatch }

    @MainActor
    func testOnAnEmptyStoreItOffersThreeStepsNotYetDone() throws {
        let app = launch(sample: false)
        XCTAssertTrue(element("calmJanuaryCard", in: app).waitForExistence(timeout: 10))
        for id in ["calmJanuaryStep-list", "calmJanuaryStep-anchor", "calmJanuaryStep-habit"] {
            let step = element(id, in: app)
            XCTAssertTrue(step.exists, id)
            XCTAssertEqual(step.value as? String, "Not yet", id)
        }
        XCTAssertFalse(element("calmJanuaryOpenHabits", in: app).exists, "the grid line waits until all three are in")
    }

    @MainActor
    func testTheListStepOpensTheAddSheet() throws {
        let app = launch(sample: false)
        let step = element("calmJanuaryStep-list", in: app)
        XCTAssertTrue(step.waitForExistence(timeout: 10))
        step.tap()
        XCTAssertTrue(app.buttons["addTaskButton"].waitForExistence(timeout: 5), "Add opens, as the + button does")
    }

    @MainActor
    func testWithAllThreeInItPointsAtTheHabitsGrid() throws {
        let app = launch(sample: true)
        XCTAssertTrue(element("calmJanuaryCard", in: app).waitForExistence(timeout: 10))
        XCTAssertFalse(element("calmJanuaryStep-list", in: app).exists, "the steps give way to the one line")
        let open = element("calmJanuaryOpenHabits", in: app)
        XCTAssertTrue(open.exists)
        open.tap()
        XCTAssertTrue(app.tabBars.buttons["Habits"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.tabBars.buttons["Habits"].isSelected, "Open Habits goes to the Habits tab")
    }

    @MainActor
    func testDismissingHidesIt() throws {
        let app = launch(sample: false)
        XCTAssertTrue(element("calmJanuaryCard", in: app).waitForExistence(timeout: 10))
        element("calmJanuaryDismiss", in: app).tap()
        let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: element("calmJanuaryCard", in: app))
        XCTAssertEqual(XCTWaiter().wait(for: [gone], timeout: 5), .completed)
    }

    @MainActor
    func testWithoutTheFlagADebugRunNeverShowsIt() throws {
        let app = launch(sample: true, january: false)
        XCTAssertTrue(app.tabBars.buttons["Today"].waitForExistence(timeout: 10))
        XCTAssertFalse(element("calmJanuaryCard", in: app).waitForExistence(timeout: 2))
    }
}
