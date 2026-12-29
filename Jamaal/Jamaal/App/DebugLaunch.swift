//
//  DebugLaunch.swift
//  Jamaal
//

#if DEBUG
import Foundation
import SwiftData
import SwiftUI
import JamaalCore

/// Launch arguments for UI tests and previews, in debug builds only: `-JamaalInMemory` keeps the store out of
/// the app's real data, `-JamaalSampleData` adds a few tasks, Anchors and habits for today, and `-JamaalOpenAdd` opens the add sheet.
enum DebugLaunch {
    static var inMemory: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalInMemory") }
    /// Shows the January card whatever the date (a UI test, or a picture of it), as if it were mid-January 2027.
    static var calmJanuary: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalCalmJanuary") }
    static var openAdd: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalOpenAdd") }
    /// `-JamaalWidthClass compact|regular` forces the horizontal size class the app's own layout reads, and puts a small control in the
    /// left edge (`debugToggleWidthClass`) that switches it while the app runs. That stands in for folding or unfolding an iPhone
    /// Duo, so a test can check that nothing is lost on the way (#329). `-JamaalSizeHUD` shows the size classes and the window size.
    static var forcedWidthClass: UserInterfaceSizeClass? { forcedWidthClass(in: ProcessInfo.processInfo.arguments) }
    /// `-JamaalBeta` makes the storefront behave as in a TestFlight beta, so the beta-only Subscription screen can be driven in a test (#348).
    static var beta: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalBeta") }
    static var sizeHUD: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalSizeHUD") }

    static func forcedWidthClass(in arguments: [String]) -> UserInterfaceSizeClass? {
        guard let i = arguments.firstIndex(of: "-JamaalWidthClass"), i + 1 < arguments.count else { return nil }
        switch arguments[i + 1] {
        case "compact": return .compact
        case "regular": return .regular
        default: return nil
        }
    }

    static func toggled(_ current: UserInterfaceSizeClass?) -> UserInterfaceSizeClass { current == .regular ? .compact : .regular }

    /// Shows the "didn't close properly" card on Today.
    static var exitNotice: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalExitNotice") }
    /// `-JamaalOpenTask` opens the sample clinic task's detail; with `-JamaalOpenDefer` its defer sheet opens too.
    static var openTask: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalOpenTask") }
    static var openDefer: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalOpenDefer") }
    /// `-JamaalBegin` starts a session on the sample "Draft" task, 24 minutes in; `-JamaalOpenFocus` opens its screen.
    static var begin: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalBegin") }
    static var openFocus: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalOpenFocus") }
    /// `-JamaalPickUp` adds a session on the clinic task that the rollover closed this morning (42 minutes).
    static var pickUp: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalPickUp") }
    /// `-JamaalWidgetGallery` shows the widget views in each state, light and dark, to look at them without a Home Screen.
    static var widgetGallery: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalWidgetGallery") }
    /// `-JamaalNoCloudKit` keeps the store local even when the app is signed with iCloud (to rule sync out).
    static var noCloudKit: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalNoCloudKit") }
    /// `-JamaalOpenURL jamaal://plan` opens that link as a widget tap would (the system's own "Open in Jamaal?"
    /// confirmation for links from outside can't be tapped in a test).
    static var openURL: URL? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-JamaalOpenURL"), i + 1 < args.count else { return nil }
        return URL(string: args[i + 1])
    }
    /// `-JamaalPlan N` opens Night Planning and moves on to step N (1 Review … 4 Load), to look at each screen.
    static var planStep: Int? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-JamaalPlan"), i + 1 < args.count else { return nil }
        return Int(args[i + 1])
    }
    /// `-JamaalMorning` / `-JamaalEvening` pretend it is 09:00 / 21:00 for the morning card and the evening row. In
    /// the in-memory test mode they are otherwise off, so UI tests don't change with the time of day.
    static var morning: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalMorning") }
    static var evening: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalEvening") }
    /// `-JamaalTab habits` (or today, wellbeing, settings) opens that tab first.
    static var tab: AppTab? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-JamaalTab"), i + 1 < args.count else { return nil }
        return AppTab(rawValue: args[i + 1])
    }
    /// `-JamaalAnchorRules` adds real rules for the Anchors tab: a school run, bin night, plants (due now), a rule on
    /// a holiday break, one that needs attention (a newer version), and an archived one.
    static var anchorRules: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalAnchorRules") }
    /// `-JamaalNormalDayHistory` gives the last 14 days a record of 2h 45m of work each and a 4h normal day, so
    /// Settings offers its quiet "You usually do about 2h 45m" line.
    static var normalDayHistory: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalNormalDayHistory") }
    /// `-JamaalWellbeing gathering | steady | strained` gives Wellbeing a history: four active days; four weeks of
    /// mostly finished days with two heavy ones; or the same with the last three days over budget.
    static var wellbeingMode: String? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-JamaalWellbeing"), i + 1 < args.count else { return nil }
        return args[i + 1]
    }
    /// `-JamaalOnboarding` shows first-launch onboarding (in-memory runs skip it otherwise, so tests don't change);
    /// `-JamaalOnboardingStep N` starts at the Nth screen (0 Meet … 8 Ready), to look at each one.
    static var onboarding: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalOnboarding") || onboardingStep != nil }
    static var onboardingStep: Int? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-JamaalOnboardingStep"), i + 1 < args.count else { return nil }
        return Int(args[i + 1])
    }
    /// `-JamaalAccess subscribed | readOnly | trial:N` (N days left): the access state without the store, to look at each.
    enum AccessOverride: Equatable { case subscribed, readOnly, trial(daysLeft: Int) }
    static var access: AccessOverride? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-JamaalAccess"), i + 1 < args.count else { return nil }
        switch args[i + 1] {
        case "subscribed": return .subscribed
        case "readOnly": return .readOnly
        case let value where value.hasPrefix("trial:"): return Int(value.dropFirst(6)).map { .trial(daysLeft: $0) }
        default: return nil
        }
    }
    /// `-JamaalFailOpen`: the store won't open until it is reset (the recovery screen).
    static var failOpen: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalFailOpen") }
    /// In-memory runs start with onboarding already done (so tests see Today), once per launch; a reset then really starts over.
    nonisolated(unsafe) private static var autoCompleted = false
    @MainActor
    static func completeOnboardingForTests(in context: ModelContext, now: Date = .now) {
        guard inMemory, !onboarding, !autoCompleted else { return }
        guard let settings = try? context.fetch(FetchDescriptor<UserSettings>()).first else { return }
        autoCompleted = true
        Onboarding.complete(settings, now: now)
    }
    /// `-JamaalStoreShots` is the sample data made presentable for the App Store screenshots (#362): a month of habit history with a few
    /// honest misses, and Anchor rules without the "needs attention" and archived rows the tests use. Add `-JamaalAnchorRules` to see
    /// the Anchors list, and `-JamaalWellbeing steady` for Wellbeing.
    /// `-JamaalOpenHabit` and `-JamaalOpenRule` start with the Water habit and the School run rule selected where a list sits beside a
    /// detail pane (the iPad and the Mac), so a store picture is not an empty pane (#362).
    /// Adds tasks dated later (and so a Coming up list) to the sample data; off otherwise, so Night Planning's tomorrow stays as it was.
    static var comingUp: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalComingUp") }
    /// Adds a few past days (tasks done, deferred and carried, a day record) to the sample data, for Day review.
    static var pastDays: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalPastDays") }
    /// Adds a weekly repeating task for today ("Weekly review"), for the repeat-scope question.
    static var repeating: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalRepeating") }
    /// Adds tasks that were scheduled for today ahead of time (made days ago), for the morning card to name.
    static var scheduled: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalScheduled") }
    /// Keeps Today's folded parts (slider, Anchors, Habits) closed even in an in-memory run, as a real first launch has them.
    static var compactToday: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalCompactToday") }
    /// Pretends it is 09:00 for the next-gap line and adds a fixed Anchor at 11:00 (30 minutes), so a two-hour gap is there whatever the real time.
    static var nextGap: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalNextGap") }
    /// Pretends it is 20:00, after the working day, so the next-gap line has no free time to point at.
    static var nextGapAfterHours: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalNextGapAfterHours") }
    static var openHabit: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalOpenHabit") }
    static var openRule: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalOpenRule") }
    /// `-JamaalMacWindow 1280x760` opens the Mac window at that size, and `-JamaalTheme light|dark` forces the theme, so the store pictures
    /// are the same size and appearance every time (#362).
    static var macWindowSize: CGSize? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-JamaalMacWindow"), i + 1 < args.count else { return nil }
        let parts = args[i + 1].split(separator: "x").compactMap { Double($0) }
        return parts.count == 2 ? CGSize(width: parts[0], height: parts[1]) : nil
    }
    static var themeOverride: ColorScheme? {
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-JamaalTheme"), i + 1 < args.count else { return nil }
        return args[i + 1] == "dark" ? .dark : args[i + 1] == "light" ? .light : nil
    }
    static var storeShots: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalStoreShots") }
    /// Leaves the Salah rule out of the sample data, so a picture or a clip for a general audience shows no prayer times (the Islamic posts are made without this).
    static var noPrayer: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalNoPrayer") }
    static var sampleData: Bool { ProcessInfo.processInfo.arguments.contains("-JamaalSampleData") || storeShots }

    /// `-JamaalDayStartMinute N` (0 to 1439) sets the working day's start for this launch. Between midnight and that time of day Night
    /// Planning plans *this* morning and reviews yesterday, so a test that opens it at 02:00 sees a different flow (no Carry step) from one
    /// at 14:00. A UI test passes 0 so the flow is the same at every hour; CI's clock is UTC, so without it a pull request could fail
    /// its checks for no reason (#296).
    static var dayStartMinute: Int? { dayStartMinute(in: ProcessInfo.processInfo.arguments) }

    static func dayStartMinute(in arguments: [String]) -> Int? {
        guard let i = arguments.firstIndex(of: "-JamaalDayStartMinute"), i + 1 < arguments.count, let minute = Int(arguments[i + 1]) else { return nil }
        return min(1439, max(0, minute))
    }

    /// `-JamaalWeekdayLevel medium` makes every weekday start on that level. Saturday and Sunday default to Low, which hides a task that
    /// isn't urgent and important under "Also today", so a UI test that expects to see its task there fails at the weekend (#324).
    static var weekdayLevel: CapacityLevel? { weekdayLevel(in: ProcessInfo.processInfo.arguments) }

    static func weekdayLevel(in arguments: [String]) -> CapacityLevel? {
        guard let i = arguments.firstIndex(of: "-JamaalWeekdayLevel"), i + 1 < arguments.count else { return nil }
        let level = CapacityLevel(stored: arguments[i + 1])
        return level.isUnknown ? nil : level
    }

    /// Applies the launch arguments that change a setting. Called after the tick has seeded the settings.
    @MainActor
    static func applySettingsOverrides(in context: ModelContext) {
        guard let settings = try? context.fetch(FetchDescriptor<UserSettings>()).first else { return }
        if let minute = dayStartMinute { settings.dayStartMinute = minute }
        if let level = weekdayLevel { for weekday in 1...7 { settings.setDefaultLevel(level, forISOWeekday: weekday) } }
    }

    @MainActor
    static func insertSampleData(into context: ModelContext, now: Date = .now) {
        guard sampleData, ((try? context.fetchCount(FetchDescriptor<TaskItem>())) ?? 0) == 0 else { return }
        let categories = (try? context.fetch(FetchDescriptor<TaskCategory>())) ?? []
        func category(_ key: String) -> TaskCategory? { categories.first { $0.presetKey == key } }
        let today = TodayDay.boundary(in: context).logicalDate(at: now).storedDate
        let rows: [(String, Int, Importance, String, Int)] = [
            ("Draft the architecture review", 60, .high, "work", 0),
            ("Call the clinic back", 15, .medium, "personal", 2),
            ("Book Yusuf's swimming lessons", 30, .medium, "family", 0),
            ("Reply to Sam", 30, .low, "work", 0),
        ]
        insertSampleAnchors(into: context, now: now)
        insertSampleHabits(into: context, now: now)
        for (title, minutes, importance, key, deferrals) in rows {
            let task = TaskItem(title: title, dueDate: today, effortMinutes: minutes)
            task.importanceLevel = importance
            task.category = category(key)
            task.deferralCount = deferrals
            if title == "Call the clinic back" {
                task.notes = "- [ ] Ask about the **referral letter**\n- [x] Find the appointment number\n- [ ] Are *Thursday mornings* still open?"
            }
            context.insert(task)
        }
        if pastDays { insertPastDays(into: context, now: now, category: category) }
        if repeating {
            let weekly = TaskItem(title: "Weekly review", dueDate: TodayDay.boundary(in: context).logicalDate(at: now).storedDate, effortMinutes: 30)
            weekly.repeatKind = "weekly"
            weekly.category = category("work")
            weekly.seriesID = UUID()
            context.insert(weekly)
        }
        if scheduled {
            let boundary = TodayDay.boundary(in: context)
            let today = boundary.logicalDate(at: now)
            for (title, minutes) in [("Dentist forms", 15), ("Order the school shoes", 20)] {
                let task = TaskItem(title: title, dueDate: today.storedDate, effortMinutes: minutes)
                task.createdAt = boundary.instant(of: today.addingDays(-3), atMinute: 9 * 60)
                context.insert(task)
            }
        }
        if nextGap {
            let boundary = TodayDay.boundary(in: context)
            let today = boundary.logicalDate(at: now)
            let dentist = Anchor(title: "Dentist")
            dentist.occurrenceDate = today.storedDate
            dentist.windowStart = boundary.instant(of: today, atMinute: 11 * 60)
            dentist.windowEnd = boundary.instant(of: today, atMinute: 11 * 60 + 30)
            dentist.effortMinutes = 30
            dentist.slotKey = "dentist"
            context.insert(dentist)
        }
        // A few tasks dated later, for Coming up (`-JamaalComingUp`).
        if comingUp { for (title, minutes, key, ahead) in [("Groceries", 45, "family", 1), ("Draft the migration estimate", 90, "work", 3),
                                             ("Renew the car insurance", 30, "personal", 3), ("Return the library books", 15, "family", 6)] {
            let later = TaskItem(title: title, dueDate: TodayDay.boundary(in: context).logicalDate(at: now).addingDays(ahead).storedDate, effortMinutes: minutes)
            later.category = category(key)
            context.insert(later)
        } }
        if pickUp, let clinic = ((try? context.fetch(FetchDescriptor<TaskItem>())) ?? []).first(where: { $0.title == "Call the clinic back" }) {
            let boundary = TodayDay.boundary(in: context)
            let startOfToday = boundary.instant(of: boundary.logicalDate(at: now), atMinute: 0)
            let session = WorkSession()
            session.startedAt = startOfToday.addingTimeInterval(-42 * 60)
            session.endedAt = startOfToday
            session.day = boundary.logicalDate(at: startOfToday.addingTimeInterval(-60)).storedDate
            session.actualSeconds = 42 * 60
            session.outcome = SessionOutcome.autoClosed.rawValue
            context.insert(session)
            session.task = clinic
        }
        if begin, let draft = ((try? context.fetch(FetchDescriptor<TaskItem>())) ?? []).first(where: { $0.title == "Draft the architecture review" }) {
            draft.notes = "- [x] Outline the three options\n- [ ] Cost table for **option B**\n- [ ] Send to Priya for a read"
            if let session = try? FocusSessions.begin(task: draft, now: now.addingTimeInterval(-(24 * 60 + 10)), boundary: TodayDay.boundary(in: context), context: context) {
                _ = session
            }
        }
    }

    @MainActor
    static func insertWellbeingHistory(into context: ModelContext, now: Date = .now) {
        guard let mode = wellbeingMode, ((try? context.fetchCount(FetchDescriptor<DayPlan>())) ?? 0) == 0 else { return }
        let today = TodayDay.boundary(in: context).logicalDate(at: now)
        let span = mode == "gathering" ? 4 : 28
        for offset in 1...span {
            let day = today.addingDays(-offset)
            let plan = DayPlan()
            plan.date = day.storedDate
            plan.completionBasis = 4
            plan.completionRate = mode == "strained" && offset <= 3 ? 0.5 : 0.85
            plan.wasOverloaded = (mode == "strained" && offset <= 3) || (mode == "steady" && (offset == 4 || offset == 9))
            plan.completedEffortMinutes = 150
            context.insert(plan)
            let anchor = Anchor(title: "Asr")
            anchor.occurrenceDate = day.storedDate
            anchor.windowStart = TodayDay.boundary(in: context).instant(of: day, atMinute: 15 * 60)
            anchor.windowEnd = TodayDay.boundary(in: context).instant(of: day, atMinute: 17 * 60)
            anchor.slotKey = "asr"
            anchor.status = offset % 9 == 0 ? .missed : .attended
            context.insert(anchor)
        }
    }

    @MainActor
    static func insertNormalDayHistory(into context: ModelContext, now: Date = .now) {
        guard normalDayHistory, ((try? context.fetchCount(FetchDescriptor<DayPlan>())) ?? 0) == 0 else { return }
        let today = TodayDay.boundary(in: context).logicalDate(at: now)
        for offset in 1...14 {
            let plan = DayPlan()
            plan.date = today.addingDays(-offset).storedDate
            plan.completedEffortMinutes = 165
            context.insert(plan)
        }
        (try? context.fetch(FetchDescriptor<UserSettings>()))?.first?.mediumDayMinutes = 240
    }

    @MainActor
    /// Yesterday: one task done, one deferred by choice, one carried by the rollover, and a day record; the day before: one done.
    /// The first of them was made three days ago, which is the first day Day review can go back to.
    private static func insertPastDays(into context: ModelContext, now: Date, category: (String) -> TaskCategory?) {
        let boundary = TodayDay.boundary(in: context)
        let today = boundary.logicalDate(at: now)
        func at(_ ahead: Int, _ hour: Int, _ minute: Int = 0) -> Date { boundary.instant(of: today.addingDays(ahead), atMinute: hour * 60 + minute) }
        func record(_ task: TaskItem, from: Int, to: Int, _ reason: DeferralReason) {
            let r = DeferralRecord()
            r.day = today.addingDays(from).storedDate
            r.deferredTo = today.addingDays(to).storedDate
            r.reasonKind = reason
            context.insert(r)
            r.task = task
        }
        let done = TaskItem(title: "Send the invoice", dueDate: today.addingDays(-1).storedDate, effortMinutes: 30)
        done.createdAt = at(-3, 9)
        done.isCompleted = true; done.completedAt = at(-1, 9, 12); done.category = category("work")
        let earlier = TaskItem(title: "Book the dentist", dueDate: today.addingDays(-2).storedDate, effortMinutes: 15)
        earlier.createdAt = at(-3, 9)
        earlier.isCompleted = true; earlier.completedAt = at(-2, 10); earlier.category = category("personal")
        let chosen = TaskItem(title: "Plan the weekend", dueDate: today.addingDays(2).storedDate, effortMinutes: 45)
        chosen.createdAt = at(-3, 9); chosen.category = category("family")
        let carried = TaskItem(title: "Renew the library card", dueDate: today.storedDate, effortMinutes: 20)
        carried.createdAt = at(-3, 9); carried.deferralCount = 1; carried.category = category("personal")
        for task in [done, earlier, chosen, carried] { context.insert(task) }
        record(chosen, from: -1, to: 2, .tooMuch)
        record(carried, from: -1, to: 0, .unspecified)
        let plan = DayPlan()
        plan.date = today.addingDays(-1).storedDate
        plan.capacityLevel = .medium
        plan.completedEffortMinutes = 30
        plan.planningCompletedAt = at(-2, 21, 30)
        context.insert(plan)
        let closing = NightPlanningSession()
        closing.forDate = today.storedDate; closing.isComplete = true; closing.completedAt = at(-1, 22, 40)
        context.insert(closing)
    }

    static func insertSampleAnchorRules(into context: ModelContext, now: Date = .now) {
        guard anchorRules || storeShots, ((try? context.fetchCount(FetchDescriptor<AnchorRule>())) ?? 0) == 0 else { return }
        let boundary = TodayDay.boundary(in: context)
        let today = boundary.logicalDate(at: now)
        let earlier = now.addingTimeInterval(-30 * 86_400)

        var school = AnchorRuleDraft.preset(.schoolRun, today: today)
        school.slots.append(AnchorSlotDraft(label: "Pick-up", startMinute: 15 * 60, windowMinutes: 30))
        _ = try? AnchorEditing.create(school, in: context, now: earlier)

        var bins = AnchorRuleDraft.preset(.binNight, today: today)
        bins.repeats = .days([2])
        _ = try? AnchorEditing.create(bins, in: context, now: earlier)

        var plants = AnchorRuleDraft.preset(.plantWatering, today: today)
        plants.markDueNow(today: today)
        _ = try? AnchorEditing.create(plants, in: context, now: earlier)

        var madrasa = AnchorRuleDraft.preset(.custom, today: today)
        madrasa.title = storeShots ? "Swimming lessons" : "Madrasa pick-up"
        madrasa.repeats = storeShots ? .days([6]) : .days([1, 2, 3, 4, 5])
        madrasa.slots = [AnchorSlotDraft(label: storeShots ? "Lesson" : "Pick-up", startMinute: storeShots ? 10 * 60 : 15 * 60 + 30, windowMinutes: 30)]
        if let rule = try? AnchorEditing.create(madrasa, in: context, now: earlier), !storeShots {
            try? AnchorEditing.addException(to: rule, from: today.addingDays(-1), to: today.addingDays(4), reason: .holiday)
        }

        // The store pictures are taken in an Australian time zone, where Leicester's prayer times would be hours off.
        if !noPrayer {
            var salah = PrayerRuleDraft(countryCode: storeShots ? "AU" : "GB")
            salah.location = storeShots ? PrayerConfig.Location(mode: "manual", latitude: -33.87, longitude: 151.21, name: "Sydney")
                                        : PrayerConfig.Location(mode: "manual", latitude: 52.64, longitude: -1.14, name: "Leicester")
            _ = try? PrayerEditing.create(salah, in: context, now: earlier)
        }

        if storeShots { return }                         // a store page has no rule that needs attention and no archived one
        let newer = AnchorRule(title: "Swimming club"); newer.configData = #"{"version":99}"#; newer.createdAt = earlier
        context.insert(newer)

        let archived = AnchorRule(title: "Nursery drop-off"); archived.isArchived = true; archived.createdAt = earlier
        archived.configData = AnchorRuleDraft.preset(.schoolRun, today: today).slots.isEmpty ? "{}" : #"{"version":1,"recurrence":{"kind":"weekly","weekdays":[1]},"slots":[{"id":"a","label":"","start":"08:00","windowMinutes":30}],"exceptions":[]}"#
        context.insert(archived)
    }

    /// A month of the binary habits, mostly done with a few honest misses, so the Habits tab shows what density looks like (#362).
    @MainActor
    private static func insertHabitHistory(into context: ModelContext, today: CalendarDate, now: Date) {
        let misses: [String: (Int) -> Bool] = [
            "Stretch": { $0 % 9 == 0 }, "Vitamins": { $0 % 11 == 0 }, "Journal": { $0 % 4 == 0 || $0 == 6 }, "Floss": { $0 % 7 == 3 || $0 % 7 == 4 },
        ]
        for habit in (try? context.fetch(FetchDescriptor<Habit>())) ?? [] {
            guard let missed = misses[habit.title], let window = habit.windows?.first else { continue }
            for offset in 1...27 where !missed(offset) {
                let entry = HabitEntry(); entry.date = today.addingDays(-offset).storedDate; entry.target = 1; entry.amount = 1
                entry.completedAt = now.addingTimeInterval(-Double(offset) * 86_400)
                context.insert(entry); entry.window = window
            }
        }
    }

    /// A config the generator can't read, so it leaves these hand-made instances alone instead of pruning them.
    private static let unreadable = "sample"

    /// A school run (opens an hour from now, so Attended is not yet possible) and a prayer-like group whose
    /// first window is open, so every row state shows.
    @MainActor
    private static func insertSampleAnchors(into context: ModelContext, now: Date) {
        if storeShots { return }                        // the store data has real rules, which make real instances (insertSampleAnchorRules)
        func anchor(_ title: String, rule: AnchorRule?, start: TimeInterval, end: TimeInterval, minutes: Int? = nil) {
            let a = Anchor(title: title)
            a.occurrenceDate = TodayDay.boundary(in: context).logicalDate(at: now).storedDate
            a.windowStart = now.addingTimeInterval(start); a.windowEnd = now.addingTimeInterval(end)
            a.effortMinutes = minutes
            a.slotKey = title.lowercased()                      // distinct keys, or the dedup merges a rule's instances
            a.rule = rule
            context.insert(a)
        }
        let school = AnchorRule(title: "School run"); school.configData = Self.unreadable; context.insert(school)
        anchor("School run", rule: school, start: 3600, end: 5400, minutes: 30)
        let salah = AnchorRule(title: "Salah"); salah.configData = Self.unreadable; context.insert(salah)
        anchor("Dhuhr", rule: salah, start: -3600, end: 3000)
        anchor("Asr", rule: salah, start: 7200, end: 12600)
    }

    /// Water (counted, 3 of 8), Read (timed, 12 of 20 min), Late-night scrolling (avoid), Floss (binary), and a
    /// Morning group with two of its three habits already done.
    @MainActor
    private static func insertSampleHabits(into context: ModelContext, now: Date) {
        let boundary = TodayDay.boundary(in: context)
        let today = boundary.logicalDate(at: now)
        func habit(_ title: String, _ kind: HabitKind, target: Int, amount: Int = 0, group: HabitGroup? = nil) {
            let h = Habit(title: title)
            h.habitKind = kind
            h.createdAt = now.addingTimeInterval(-30 * 86_400)
            context.insert(h)
            let w = HabitTimeWindow(); w.target = target
            context.insert(w); w.habit = h
            h.group = group
            if amount > 0 {
                let e = HabitEntry(); e.date = today.storedDate; e.target = target; e.amount = amount
                if amount >= target { e.completedAt = now }
                context.insert(e); e.window = w
                if kind == .timed {
                    // Minutes come from sessions, so the entry has one behind it: a finished timer session earlier today.
                    let session = WorkSession()
                    session.startedAt = now.addingTimeInterval(-3 * 3600)
                    session.endedAt = now.addingTimeInterval(-3 * 3600 + Double(amount) * 60)
                    session.day = today.storedDate
                    session.outcome = SessionOutcome.finished.rawValue
                    session.actualSeconds = amount * 60
                    context.insert(session)
                    session.habitWindow = w
                }
            }
        }
        let morning = HabitGroup(); morning.title = "Morning"; context.insert(morning)
        habit("Stretch", .binary, target: 1, amount: 1, group: morning)
        habit("Vitamins", .binary, target: 1, amount: 1, group: morning)
        habit("Journal", .binary, target: 1, group: morning)
        habit("Water", .counted, target: 8, amount: 3)
        habit("Read", .timed, target: 20, amount: 12)
        habit("Late-night scrolling", .avoid, target: 1)
        habit("Floss", .binary, target: 1)

        // A month of Water, so the density grid has something to show: most days reach eight, some stop at four.
        if let water = ((try? context.fetch(FetchDescriptor<Habit>())) ?? []).first(where: { $0.title == "Water" }), let window = water.windows?.first {
            for offset in 1...30 {
                let day = today.addingDays(-offset)
                let e = HabitEntry(); e.date = day.storedDate; e.target = 8
                e.amount = offset % 5 == 0 ? 4 : 8
                if e.amount >= 8 { e.completedAt = now.addingTimeInterval(-Double(offset) * 86_400) }
                context.insert(e); e.window = window
            }
        }

        if storeShots { insertHabitHistory(into: context, today: today, now: now) }

        // Paused and archived, for the Habits tab.
        habit("Reading before bed", .binary, target: 1)
        if let reading = ((try? context.fetch(FetchDescriptor<Habit>())) ?? []).first(where: { $0.title == "Reading before bed" }) {
            try? HabitPauses.pause(reading, from: today.addingDays(-1), until: today.addingDays(3), reason: .travel)
        }
        habit("Cold shower", .binary, target: 1)
        if let cold = ((try? context.fetch(FetchDescriptor<Habit>())) ?? []).first(where: { $0.title == "Cold shower" }) { cold.isArchived = true }
    }
}
#endif
