//
//  CalmJanuaryCard.swift
//  Jamaal
//

import SwiftUI
import ThreadsTokens
import JamaalCore

/// The words of the January card (docs/journeys/calm-january.md, #455). Calm, an invitation, never urgent.
enum CalmJanuaryCopy {
    static let eyebrow = "A calm January"
    static let invitation = "One list, one Anchor, one habit. Start with whichever is next."
    static let complete = "All three are in. At the end of the week, look at your grid of days."
    static let openHabits = "Open Habits"

    static func title(_ kind: CalmJanuaryCard.Kind) -> String {
        switch kind {
        case .list: "One list: add a task"
        case .anchor: "One Anchor: add something your day moves around"
        case .habit: "One habit: add one to build"
        }
    }

    static func id(_ kind: CalmJanuaryCard.Kind) -> String {
        switch kind {
        case .list: "calmJanuaryStep-list"
        case .anchor: "calmJanuaryStep-anchor"
        case .habit: "calmJanuaryStep-habit"
        }
    }
}

/// Whether the person has hidden the January card, on this device. A small flag in the app's defaults: no model, nothing synced.
enum CalmJanuaryStore {
    private static let key = "calmJanuaryDismissed"

    private static let defaults: UserDefaults = {
        #if DEBUG
        if DebugLaunch.inMemory, let suite = UserDefaults(suiteName: "JamaalInMemoryCalmJanuary") {
            suite.removePersistentDomain(forName: "JamaalInMemoryCalmJanuary")        // a test run starts with the card not dismissed
            return suite
        }
        #endif
        return AppGroup.defaults
    }()

    static var isDismissed: Bool { defaults.bool(forKey: key) }
    static func dismiss() { defaults.set(true, forKey: key) }
}

/// The January card on Today: a companion card with three steps that tick when they are true, then one line about the grid.
struct CalmJanuaryCardView: View {
    @Environment(\.threads) private var threads
    let card: CalmJanuaryCard
    var onStep: (CalmJanuaryCard.Kind) -> Void
    var onOpenHabits: () -> Void
    var onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: ThreadsSpace.row) {
            CompanionRow {
                VStack(alignment: .leading, spacing: ThreadsSpace.tight) {
                    HStack(alignment: .firstTextBaseline, spacing: ThreadsSpace.tight) {
                        Text(CalmJanuaryCopy.eyebrow).threadsType(.label).foregroundStyle(threads.accent)
                        Spacer(minLength: 0)
                        Button(action: onDismiss) {
                            Image(systemName: "xmark").foregroundStyle(threads.ink2)
                                .frame(width: ThreadsHit.minimum, height: ThreadsHit.minimum).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain).accessibilityLabel("Dismiss").accessibilityIdentifier("calmJanuaryDismiss")
                    }
                    Text(card.isComplete ? CalmJanuaryCopy.complete : CalmJanuaryCopy.invitation).threadsType(.lede).foregroundStyle(threads.ink)
                }
            }
            if card.isComplete {
                Button(action: onOpenHabits) {
                    Text(CalmJanuaryCopy.openHabits).threadsType(.row).foregroundStyle(threads.ink)
                        .frame(maxWidth: .infinity, minHeight: ThreadsHit.minimum).background(Capsule().fill(threads.selected))
                        .overlay(Capsule().strokeBorder(threads.line)).contentShape(Capsule())
                }
                .buttonStyle(.plain).accessibilityIdentifier("calmJanuaryOpenHabits")
            } else {
                ForEach(Array(card.steps.enumerated()), id: \.offset) { _, step in row(step) }
            }
        }
        .padding(ThreadsSpace.row)
        .background(RoundedRectangle(cornerRadius: ThreadsRadius.card).fill(threads.card))
        .overlay(RoundedRectangle(cornerRadius: ThreadsRadius.card).strokeBorder(threads.line2, lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("calmJanuaryCard")
    }

    @ViewBuilder private func row(_ step: CalmJanuaryCard.Step) -> some View {
        let label = HStack(spacing: ThreadsSpace.row) {
            Image(systemName: step.isDone ? "checkmark.circle.fill" : "circle").font(.title3)
                .foregroundStyle(step.isDone ? threads.accent : threads.ink3).frame(width: 28)
            Text(CalmJanuaryCopy.title(step.kind)).threadsType(.body).foregroundStyle(step.isDone ? threads.ink2 : threads.ink)
                .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            if !step.isDone { Image(systemName: "chevron.right").font(.footnote).foregroundStyle(threads.ink3) }
        }
        .frame(minHeight: ThreadsHit.minimum).contentShape(Rectangle())
        if step.isDone {
            label.accessibilityElement(children: .ignore).accessibilityLabel(CalmJanuaryCopy.title(step.kind)).accessibilityValue("Done")
                .accessibilityIdentifier(CalmJanuaryCopy.id(step.kind))
        } else {
            Button { onStep(step.kind) } label: { label }.buttonStyle(.plain)
                .accessibilityLabel(CalmJanuaryCopy.title(step.kind)).accessibilityValue("Not yet")
                .accessibilityIdentifier(CalmJanuaryCopy.id(step.kind))
        }
    }
}
