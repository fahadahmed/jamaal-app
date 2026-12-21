import Testing
@testable import JamaalCore

/// The January card on Today (docs/journeys/calm-january.md, #455): January 2027 only, three steps that tick when they are true, then one
/// line about the grid; dismissed, it never shows.
struct CalmJanuaryTests {
    private func day(_ y: Int, _ m: Int, _ d: Int) -> CalendarDate { CalendarDate(year: y, month: m, day: d)! }

    @Test(arguments: [(2027, 1, 1), (2027, 1, 15), (2027, 1, 31)])
    func itShowsThroughoutJanuary2027(_ y: Int, _ m: Int, _ d: Int) {
        #expect(CalmJanuary.card(today: day(y, m, d), taskCount: 0, anchorCount: 0, habitCount: 0, dismissed: false) != nil)
    }

    @Test(arguments: [(2026, 12, 31), (2027, 2, 1), (2026, 1, 15), (2028, 1, 15), (2027, 7, 4)])
    func itShowsNothingOutsideThatWindow(_ y: Int, _ m: Int, _ d: Int) {
        #expect(CalmJanuary.card(today: day(y, m, d), taskCount: 0, anchorCount: 0, habitCount: 0, dismissed: false) == nil)
    }

    @Test func aDismissedCardNeverShows() {
        #expect(CalmJanuary.card(today: day(2027, 1, 10), taskCount: 0, anchorCount: 0, habitCount: 0, dismissed: true) == nil)
        #expect(CalmJanuary.card(today: day(2027, 1, 10), taskCount: 9, anchorCount: 9, habitCount: 9, dismissed: true) == nil)
    }

    @Test func onAnEmptyStoreNoStepIsDoneAndTheStepsComeInOrder() throws {
        let card = try #require(CalmJanuary.card(today: day(2027, 1, 2), taskCount: 0, anchorCount: 0, habitCount: 0, dismissed: false))
        #expect(card.steps.map(\.kind) == [.list, .anchor, .habit])
        #expect(card.steps.map(\.isDone) == [false, false, false])
        #expect(!card.isComplete)
    }

    @Test func eachStepTicksWhenItsThingExists() throws {
        func done(_ t: Int, _ a: Int, _ h: Int) throws -> [Bool] {
            try #require(CalmJanuary.card(today: day(2027, 1, 2), taskCount: t, anchorCount: a, habitCount: h, dismissed: false)).steps.map(\.isDone)
        }
        let list = try done(1, 0, 0), anchor = try done(0, 1, 0), habit = try done(0, 0, 1), two = try done(5, 2, 0)
        #expect(list == [true, false, false])
        #expect(anchor == [false, true, false])
        #expect(habit == [false, false, true])
        #expect(two == [true, true, false])
    }

    @Test func whenAllThreeAreDoneTheCardIsCompleteAndSaysSo() throws {
        let card = try #require(CalmJanuary.card(today: day(2027, 1, 20), taskCount: 4, anchorCount: 3, habitCount: 7, dismissed: false))
        #expect(card.isComplete)
        #expect(card.steps.allSatisfy { $0.isDone })
    }

    @Test func aNegativeCountIsTreatedAsNone() throws {
        let card = try #require(CalmJanuary.card(today: day(2027, 1, 2), taskCount: -1, anchorCount: -1, habitCount: -1, dismissed: false))
        #expect(card.steps.map(\.isDone) == [false, false, false])
    }
}
