import Foundation

/// The temporary January card on Today (docs/journeys/calm-january.md, #455): *one list, one Anchor, one habit*, for the App Store in-app
/// event "A calm January". A pure rule, so the same day and counts always give the same card; it stores nothing, and the dismissal is the
/// app's own small flag. It shows from 1 to 31 January 2027 and never otherwise.
public struct CalmJanuaryCard: Equatable, Sendable {
    public enum Kind: Sendable, Equatable { case list, anchor, habit }

    public struct Step: Equatable, Sendable {
        public var kind: Kind
        public var isDone: Bool
    }

    /// The three steps, always in this order: the list, the Anchor, the habit.
    public var steps: [Step]

    /// All three are in: the card then points at the Habits grid instead.
    public var isComplete: Bool { steps.allSatisfy(\.isDone) }
}

public enum CalmJanuary {
    /// The event's window: January 2027.
    public static func isInWindow(_ day: CalendarDate) -> Bool { day.year == 2027 && day.month == 1 }

    /// The card for `today`, or `nil` outside the window or once dismissed. A step is done when something of its kind exists (counted across
    /// all time, not just today); a count below zero is treated as none.
    public static func card(today: CalendarDate, taskCount: Int, anchorCount: Int, habitCount: Int, dismissed: Bool) -> CalmJanuaryCard? {
        guard isInWindow(today), !dismissed else { return nil }
        return CalmJanuaryCard(steps: [
            .init(kind: .list, isDone: taskCount > 0),
            .init(kind: .anchor, isDone: anchorCount > 0),
            .init(kind: .habit, isDone: habitCount > 0),
        ])
    }
}
