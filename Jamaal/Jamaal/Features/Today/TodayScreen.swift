//
//  TodayScreen.swift
//  Jamaal
//

import SwiftData
import SwiftUI
import ThreadsTokens
import JamaalCore

/// Today (TD-01), first slice: the date, the headline, the capacity meter and slider, and the **Tasks**
/// section with *Also today*. Anchors, Habits, banners, the toolbar and the wellbeing strip follow.
struct TodayScreen: View {
    @Environment(\.threads) private var threads
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @Environment(FocusCoordinator.self) private var focus

    // Observing these re-reads Today whenever a task or a day's plan changes, here or on another device.
    // These are change triggers, not the data (Today reads what it shows through the context), so they look back a window instead of
    // at every row ever made: a sync import marks every observed model dirty, and that is the path a crash went through (#418).
    @Query(filter: QueryWindow.tasks(from: QueryWindow.start())) private var tasks: [TaskItem]
    @Query(filter: QueryWindow.plans(from: QueryWindow.start())) private var plans: [DayPlan]
    @Query private var settings: [UserSettings]
    @Query(filter: QueryWindow.anchors(from: QueryWindow.start())) private var anchors: [AnchorInstance]
    @Query(filter: QueryWindow.habitEntries(from: QueryWindow.start())) private var habitEntries: [HabitEntry]
    @Query private var habits: [Habit]
    @Query(filter: QueryWindow.sessions(from: QueryWindow.start())) private var sessions: [WorkSession]
    /// The list column's usable width, measured outside the scroll view so it follows a rotation. A geometry proxy's size is already the
    /// size inside the safe area (a Duo's side bar takes 84 pt of 466), so the insets are not taken off again (#329).
    @State private var listWidth: CGFloat = 0
    @State private var now: Date = .now
    @State private var alsoTodayOpen = false
    // The parts of Today that fold to a line so the tasks sit near the top (#406); remembered per device.
    @AppStorage(AppPreferences.Keys.todaySliderOpen, store: AppPreferences.defaults) private var sliderOpen = AppPreferences.todayPartsStartOpen
    @AppStorage(AppPreferences.Keys.todayAnchorsOpen, store: AppPreferences.defaults) private var anchorsOpen = AppPreferences.todayPartsStartOpen
    @AppStorage(AppPreferences.Keys.todayHabitsOpen, store: AppPreferences.defaults) private var habitsOpen = AppPreferences.todayPartsStartOpen
    /// The last run ended without the app leaving the screen (docs/architecture/observability.md): a one-time, gentle card.
    @State private var showsExitNotice = false
    @Environment(\.openURL) private var openURL
    /// Where a foldable iPhone's crease is, if there is one (#329); optional so a screen built without it (a preview) still works.
    @Environment(FoldMonitor.self) private var fold: FoldMonitor?
    /// Where the two-column layout starts, in the window's coordinates, to turn the crease's x into a column width.
    @State private var columnsOriginX: CGFloat = 0
    /// This screen's width inside the safe area: two columns need room (`PaneLayout`), so regular width alone does not decide.
    @State private var screenWidth: CGFloat = 0
    @State private var choosing: AnchorInstance?
    @State private var isAdding = false
    /// The half-written task that follows a fold (see `AddTaskSheet.Carry`); cleared when Add closes.
    @State private var addCarry: AddTaskSheet.Carry?
    /// What the two sheets (task detail, Add) show. They mirror `openTask` and `isAdding` while the layout is one column and are empty
    /// while it is two, and are set from `syncSheets()`, never through the binding. A sheet that is bound straight to `openTask` gets a
    /// `nil` written back by SwiftUI whenever it is dismissed, including when the width widens and the panel takes over, and that `nil`
    /// closed the task the panel was about to show (#329). The setter below sees the dismissal of a sheet that is still showing (the person
    /// swiped it away) differently from the dismissal of one that was already emptied.
    @State private var sheetTask: TaskItem?
    @State private var sheetAdding = false
    private func syncSheets() {
        sheetTask = usesPanel ? nil : openTask
        sheetAdding = !usesPanel && isAdding
    }
    @State private var droppingTask: TaskItem?
    #if os(macOS)
    @SwiftUI.FocusState private var listFocused: Bool
    #endif
    @State private var openTask: TaskItem?
    /// The day shown in the detail column (Day review) at a wide layout; on a phone Day review is pushed instead.
    @State private var reviewDay: CalendarDate?
    @State private var planning: PlanningFlow?
    // The category filter is local to this device and this day: it clears at the rollover and on relaunch.
    @Environment(TodayFilterState.self) private var filterState
    private var filterID: UUID? {
        get { filterState.selectedID }
        nonmutating set { filterState.selectedID = newValue }
    }
    @State private var dismissedPickUps: Set<UUID> = []
    @Query(sort: \TaskCategory.sortOrder) private var allCategories: [TaskCategory]
    @Environment(ReminderCenter.self) private var reminders
    @Environment(\.openTab) private var openTab
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(CommandCenter.self) private var commands
    @AppStorage(AppPreferences.Keys.suggestionCards, store: AppPreferences.defaults) private var suggestionCards = true
    @Environment(\.requireAccess) private var requireAccess
    @Environment(Storefront.self) private var store
    @State private var showingPlans = false
    /// The January card (#455): hidden for the rest of January once dismissed.
    @State private var calmJanuaryDismissed = CalmJanuaryStore.isDismissed
    @State private var addingMinutes: MinutesTarget?
    @State private var bannerTick = 0
    @Query(filter: QueryWindow.nudgeLogs(from: QueryWindow.start())) private var wellbeingLogs: [NudgeLog]
    @State private var wellbeing: WellbeingRead?
    /// The pattern whose card Today is showing this time; Today shows a card once a day, so it keeps its own.
    @State private var todayCardKey: String?

    var body: some View {
        // Reading the attributes Today depends on makes SwiftUI re-run this body when any of them changes,
        // including from another device's sync; the overview itself is then re-read from the store.
        let _ = (tasks.map { [$0.isCompleted ? 1 : 0, $0.droppedAt == nil ? 0 : 1, $0.effortMinutes ?? -1, Int($0.dueDate?.timeIntervalSince1970 ?? 0)] },
                 plans.map { $0.capacity },
                 anchors.map { [$0.attendanceStatus, $0.windowStart, $0.windowEnd] as [AnyHashable] },
                 habitEntries.map { [$0.amount, $0.completedAt == nil ? 0 : 1] }, habits.map { [$0.isArchived ? 1 : 0, $0.pausesData.count] as [AnyHashable] },
                 sessions.map { [$0.outcome, $0.actualSeconds] as [AnyHashable] }, settings.map { [$0.mediumDayMinutes, $0.rolloverMinute] })
        let overview = try? TodayDay.overview(in: context, now: now)
        let todayHabits = try? TodayHabits.read(
            in: context, now: now, boundary: TodayDay.boundary(in: context), firstWeekday: Calendar.current.firstWeekday)
        let anchorItems = (try? TodayAnchors.items(in: context, now: now, boundary: TodayDay.boundary(in: context))) ?? []
        let categories = TodayTaskFilter.options(allCategories)
        let filter = categories.first { $0.id == filterID }
        let boundary = TodayDay.boundary(in: context)
        let pickUps = FocusSessions.pickUpRows(tasks: tasks, today: boundary.logicalDate(at: now), boundary: boundary)
            .filter { !dismissedPickUps.contains($0.task.id) }
        let content: TodayContent? = overview.map { overview in
            TodayContent(
                remainingTasks: overview.shown.count, completedTasks: overview.completedToday.count, alsoToday: overview.alsoToday.count,
                anchors: anchorItems.count, pendingAnchors: anchorItems.filter { Self.isPending($0) }.count,
                habits: todayHabits?.total ?? 0, unfinishedHabits: (todayHabits?.total ?? 0) - (todayHabits?.done ?? 0))
        }
        let state = content.map { TodayState.of($0) } ?? .normal
        let (morningNow, eveningNow) = promptClocks(boundary)
        let morningDue = morningNow.flatMap { try? MorningCard.isDue(now: $0, boundary: boundary, context: context) } ?? false
        let eveningDue = eveningNow.flatMap { try? NightPlanning.eveningPromptDue(now: $0, boundary: boundary, context: context) } ?? false
        let list = ScrollView {
            VStack(alignment: .leading, spacing: ThreadsSpace.section) {
                if let overview {
                    header(overview, filter: filter, state: state, unplanned: morningDue)
                    if let banner = topBanner(eveningDue: eveningDue, clock: eveningNow ?? now, boundary: boundary) { bannerView(banner, boundary: boundary) }
                    else if showsExitNotice { exitNoticeCard }
                    HStack(alignment: .center, spacing: ThreadsSpace.tight) {
                        CapacityMeter(
                            plannedMinutes: overview.plannedMinutes, budgetMinutes: overview.budgetMinutes,
                            state: overview.state, loadScore: overview.loadScore, wholeDay: filter != nil, level: overview.level
                        )
                        // The level is named in the row; the slider that changes it unfolds from here.
                        Button { withAnimation(.snappy) { sliderOpen.toggle() } } label: {
                            Image(systemName: sliderOpen ? "chevron.up" : "chevron.down").font(.footnote).foregroundStyle(threads.ink3)
                                .frame(width: ThreadsHit.minimum, height: ThreadsHit.minimum).contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Capacity for today")
                        .accessibilityValue(TodayCopy.levelName(overview.level))
                        .accessibilityHint(sliderOpen ? "Hides the slider" : "Shows the slider")
                        .accessibilityIdentifier("capacityToggle")
                    }
                    if sliderOpen {
                        CapacitySlider(level: overview.level) { level in
                            if requireAccess(.setCapacityLevel) { try? TodayDay.setLevel(level, in: context, now: now) }
                        }
                    }
                    if tonightCard(boundary: boundary) { tonightCardView }
                    if let nudge = todayNudge(boundary: boundary) { todayWellbeingCard(nudge, boundary: boundary) }
                    if morningDue && canShapeThePlan { morningCard }
                    ForEach(pickUps, id: \.task.id) { row in pickUpRow(row) }
                    if let january = calmJanuary(today: overview.today) {
                        CalmJanuaryCardView(card: january, onStep: calmJanuaryStep, onOpenHabits: { openTab(.habits) },
                                            onDismiss: { CalmJanuaryStore.dismiss(); calmJanuaryDismissed = true })
                    }
                    anchorsSection(anchorItems)
                    habitsSection(todayHabits)
                    nextGapRow(overview, filter: filter, anchorItems: anchorItems, boundary: boundary)
                    tasksSection(overview, filter: filter)
                    alsoToday(overview)
                    lookBackAndAhead(today: overview.today, boundary: boundary)
                    if eveningDue && state != .allDone && canShapeThePlan { planTomorrowRow }
                }
            }
            // On a phone the content is pinned to the visible width: at accessibility sizes one long word in a title would
            // otherwise widen the whole column past its margins instead of wrapping. Beside a detail panel (an iPad or a Mac)
            // it is not: there "the container" is the whole window, not the list column, and the content was laid out at
            // window width, centred, and clipped by the pane.
            .modifier(PinnedToViewport(isOn: !usesPanel, width: listWidth))
            .padding(.horizontal, ThreadsSpace.gutter)
            .padding(.top, ThreadsSpace.row)
            .padding(.bottom, 120)                                          // clear of the floating tab bar
        }
        .scrollIndicators(.hidden)
        // In the two-column layout the list is the left column, but the system hands it the window's side-bar inset too (84 pt on an
        // iPhone Duo's inner display, where the controls sit on the right), which left a wide empty band before the divider. Only the
        // details pane, at the right edge, should keep that inset (#329).
        .ignoresSafeArea(.container, edges: usesPanel ? .trailing : [])
        .frame(maxWidth: .infinity)
        #if os(macOS)
        .modifier(MacListKeys(
            focused: $listFocused, navigable: navigableTasks(overview, filter: filter),
            select: { task in isAdding = false; reviewDay = nil; openTask = task },
            selected: openTask, toggle: toggle, drop: { droppingTask = $0 }, edit: { task in isAdding = false; reviewDay = nil; openTask = task; commands.requestEditTitle() }))
        #endif
        .background(threads.app.ignoresSafeArea())          // inside the stack: the stack's own ground is the system's white
        .toolbar { todayToolbar(categories: categories, isFiltering: filter != nil, label: overview.map { TodayCopy.headerLabel($0.today) } ?? "") }
        #if os(macOS)
        .navigationTitle("Today")
        .navigationSubtitle((overview.map { TodayCopy.headerLabel($0.today) } ?? "").capitalized)
        #endif
        .inlineNavigationTitle()
        .clearNavigationBarBackground()
        let listColumn = NavigationStack { list }
            .environment(\.openTaskInPanel, usesPanel ? { task in isAdding = false; reviewDay = nil; openTask = task } : nil)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { listWidth = $0 }
        return Group {
            if usesPanel {
                HStack(spacing: 0) {
                    if let width = creaseListWidth {
                        // Held half open, the list fills its half of the display and the details pane starts at the crease.
                        listColumn.frame(width: width)
                    } else {
                        listColumn.frame(minWidth: 340, idealWidth: 440, maxWidth: 440)
                    }
                    Divider().overlay(threads.line)
                    detailPanel
                }
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minX } action: { columnsOriginX = $0 }
            } else {
                listColumn
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { screenWidth = $0 }
        .onAppear {
            showsExitNotice = RunLifecycle.noticeIsShown()
            #if DEBUG
            if DebugLaunch.openAdd { isAdding = true }
            if let step = DebugLaunch.planStep, let flow = try? PlanningFlow(context: context, mode: .evening) {
                for _ in 1..<max(step, 1) { flow.next() }
                planning = flow
            }
            if DebugLaunch.openTask { openTask = tasks.first { $0.title == "Call the clinic back" } }
            #endif
        }
        .sheetSized(isPresented: $showingPlans) { PaywallScreen() }
        .sheet(item: $addingMinutes) { AddMinutesSheet(habit: $0.habit, window: $0.window, day: TodayDay.boundary(in: context).logicalDate(at: now)) }
        // A binding that hides the sheet at regular width must not write that nil back: it would close the task the panel is showing.
        .sheet(item: Binding(get: { sheetTask }, set: { new in
            if new == nil, sheetTask != nil { openTask = nil }                       // swiped away
            sheetTask = new
        })) { task in
            TaskDetailSheet(task: task)
        }
        .fullScreenCoverOrSheet(item: $planning, macSize: .canvas) { flow in NightPlanningScreen(flow: flow) }
        // At regular width Add is the panel beside the list; at compact width it is a sheet.
        .sheet(isPresented: Binding(get: { sheetAdding }, set: { new in
            if !new, sheetAdding { isAdding = false }                                  // swiped away
            sheetAdding = new
        })) {
            AddTaskSheet(today: TodayDay.boundary(in: context).logicalDate(at: now), carry: $addCarry)
        }
        .onChange(of: isAdding) { _, adding in if adding && usesPanel { openTask = nil; reviewDay = nil } }
        .confirmationDialog(
            droppingTask.map { TodayCopy.dropMenuTitle(repeating: $0.repeatMode != .off) + "?" } ?? "",
            isPresented: Binding(get: { droppingTask != nil }, set: { if !$0 { droppingTask = nil } }), titleVisibility: .visible, presenting: droppingTask
        ) { task in
            Button(TodayCopy.dropMenuTitle(repeating: task.repeatMode != .off), role: .destructive) { drop(task) }
        } message: { task in
            Text(task.repeatMode == .off ? "It leaves Today. Nothing else changes." : "The next one is created as usual.")
        }
        // ⌘N on a Mac (from any section: the request waits until Today is on screen).
        .onChange(of: commands.newTaskRequested, initial: true) { _, requested in
            guard requested else { return }
            commands.newTaskRequested = false
            if requireAccess(.createTask) { isAdding = true }
        }
        .onChange(of: isAdding) { _, adding in if !adding { addCarry = nil }; syncSheets() }
        .onChange(of: openTask?.id) { syncSheets() }
        .onChange(of: usesPanel) { syncSheets() }          // closed (added, cancelled or swiped away): the draft goes
        .background(threads.app)
        .confirmationDialog(
            choosing?.title ?? "", isPresented: Binding(get: { choosing != nil }, set: { if !$0 { choosing = nil } }), titleVisibility: .visible
        ) {
            if let anchor = choosing {
                ForEach(TodayAnchors.actions(for: anchor, now: now, boundary: TodayDay.boundary(in: context)), id: \.self) { action in
                    Button(TodayCopy.title(for: action)) { perform(action, on: anchor) }
                }
            }
        }
        // The window bars and states move with the clock, so look again each minute.
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(60))
                now = .now
            }
        }
        .onChange(of: scenePhase) { _, phase in if phase == .active { now = .now } }
        // The morning card is logged the first time it is shown (once a day).
        .task(id: morningDue) {
            if morningDue { try? MorningCard.markShown(now: promptClocks(boundary).morning ?? now, boundary: boundary, context: context) }
        }
        .task(id: wellbeingFingerprint) { refreshWellbeing() }
        // A tapped planning notification opens Night Planning (always tomorrow's plan, looking back at today); a widget's task link opens that task.
        .task(id: reminders.route) {
            if case .planning = reminders.route { startPlanning() }
            if case .task(let id) = reminders.route, let task = tasks.first(where: { $0.id == id }) { isAdding = false; openTask = task }
            if reminders.route != nil { reminders.route = nil }
        }
        .task { await reminders.refresh() }
        .onChange(of: scenePhase) { _, phase in if phase == .active { Task { await reminders.refresh() } } }
        // A new day starts unfiltered.
        .onChange(of: overview?.today) { _, _ in filterID = nil; dismissedPickUps = [] }
    }

    // MARK: The detail panel (regular width)

    /// The list column's width when a crease divides the display, so the two panes meet at it; nil otherwise.
    private var creaseListWidth: CGFloat? {
        guard let crease = fold?.creaseX else { return nil }
        let width = FoldLayout.listWidth(creaseX: crease, listOriginX: columnsOriginX, fallback: 0)
        return width > 0 ? width : nil
    }

    private var usesPanel: Bool { AppNavigation.showsDetailPanel(sizeClass: sizeClass, availableWidth: screenWidth) }

    /// The task's detail beside the list on iPad and Mac; with nothing selected, a quiet line says what to do.
    @ViewBuilder private var detailPanel: some View {
        NavigationStack {
          Group {
            if isAdding {
                AddTaskSheet(today: TodayDay.boundary(in: context).logicalDate(at: now), embedded: true, onClose: { isAdding = false }, carry: $addCarry).id("add")
            } else if let task = openTask {
                TaskDetailSheet(task: task, embedded: true, onClose: { openTask = nil }).id(task.id)
            } else if let day = reviewDay {
                // Day review is a view of one day, so it takes the detail column; Coming up is a list, so it takes the list column.
                DayReviewScreen(day: day, embedded: true).id(day)
            } else {
                VStack {
                    Spacer()
                    Text("Pick a task to see it here.").threadsType(.lede).foregroundStyle(threads.ink2).accessibilityIdentifier("detailPlaceholder")
                    Spacer()
                }
                .frame(maxWidth: .infinity)
            }
          }
          .background(threads.app.ignoresSafeArea())
          .clearNavigationBarBackground()
        }
        .frame(minWidth: 320, maxWidth: .infinity)
        .background(threads.app)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("detailPanel")
    }

    private static func isPending(_ item: TodayAnchorItem) -> Bool {
        switch item {
        case .plain(let row): row.status == .pending
        case .group(let group): !group.isAllDecided
        }
    }

    private func header(_ overview: TodayOverview, filter: TaskCategory?, state: TodayState, unplanned: Bool) -> some View {
        let headline = unplanned ? TodayCopy.unplanned(date: overview.today) : TodayCopy.headline(remaining: overview.shown.count)
        return VStack(alignment: .leading, spacing: ThreadsSpace.row) {
            switch state {
            case .normal: DisplayHeadline(first: headline.first, second: headline.second)
            case .allDone:
                statement(TodayCopy.allDone)
                planTomorrowRow
            case .blank: statement(TodayCopy.blankDay)
            }
            if let filter {
                Button { filterID = nil } label: {
                    HStack(spacing: ThreadsSpace.tight) {
                        Circle().fill(JamaalPalette.categoryColor(forKey: filter.colorKey)).frame(width: 10, height: 10)
                        Text(filter.name).threadsType(.row).foregroundStyle(threads.ink)
                        Image(systemName: "xmark").font(.footnote.weight(.semibold)).foregroundStyle(threads.ink2)
                    }
                    .padding(ThreadsSpace.chipPadding)
                    .frame(minHeight: ThreadsHit.minimum)
                    .overlay(Capsule().strokeBorder(threads.line2, lineWidth: 1))
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Showing \(filter.name) tasks")
                .accessibilityHint("Shows all tasks")
                .accessibilityIdentifier("filterChip")
            }
        }
    }

    /// The instants the morning card and the evening row are judged at: now, except that debug runs can pretend (and
    /// in-memory test runs switch them off unless asked, so UI tests don't depend on the time of day).
    private func promptClocks(_ boundary: DayBoundary) -> (morning: Date?, evening: Date?) {
        #if DEBUG
        let today = boundary.logicalDate(at: now)
        return (
            DebugLaunch.morning ? boundary.instant(of: today, atMinute: 9 * 60) : (DebugLaunch.inMemory ? nil : now),
            DebugLaunch.evening ? boundary.instant(of: today, atMinute: 21 * 60) : (DebugLaunch.inMemory ? nil : now)
        )
        #else
        return (now, now)
        #endif
    }

    /// "Plan tomorrow ›": once everything is done, and quietly after the planning time if tonight isn't planned.
    private var planTomorrowRow: some View {
        Button(action: startPlanning) {
            HStack {
                Image(systemName: "moon")
                Text("Plan tomorrow").threadsType(.lede)
                Spacer()
                Image(systemName: "chevron.right").foregroundStyle(threads.ink3)
            }
            .foregroundStyle(threads.ink)
            .frame(minHeight: ThreadsHit.minimum)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("planTomorrowRow")
    }

    /// Planning controls that have nothing to explain are hidden once the trial has ended (Plan tomorrow, the morning card).
    private var canShapeThePlan: Bool {
        store.access(settings: settings.first, boundary: TodayDay.boundary(in: context), now: now).canShapeThePlan
    }

    // MARK: Day zero

    /// "Tonight, we'll plan tomorrow.": on the day onboarding finished, until tomorrow is being planned.
    private func tonightCard(boundary: DayBoundary) -> Bool {
        (try? Onboarding.tonightCardVisible(settings: settings.first, now: now, boundary: boundary, context: context)) ?? false
    }

    private var tonightCardView: some View {
        CompanionRow {
            VStack(alignment: .leading, spacing: 2) {
                Text(OnboardingCopy.tonightTitle).threadsType(.lede).foregroundStyle(threads.ink)
                Text(OnboardingCopy.tonightLine(planningMinute: settings.first?.planningMinute ?? 1200)).threadsType(.body).foregroundStyle(threads.ink2)
            }
        }
        .padding(ThreadsSpace.row)
        .background(RoundedRectangle(cornerRadius: ThreadsRadius.card).fill(threads.card))
        .overlay(RoundedRectangle(cornerRadius: ThreadsRadius.card).strokeBorder(threads.line2, lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tonightCard")
    }

    // MARK: Wellbeing (TD-02)

    private var wellbeingFingerprint: Int { Int(now.timeIntervalSince1970 / 60) &+ plans.count &* 7 &+ wellbeingLogs.count &* 13 &+ habitEntries.count &* 17 }

    private func refreshWellbeing() {
        let boundary = TodayDay.boundary(in: context)
        let first = Calendar.current.firstWeekday
        guard let snapshot = try? Wellbeing.snapshot(now: now, boundary: boundary, firstWeekday: first, context: context) else { return }
        let patterns = (try? Wellbeing.patterns(now: now, boundary: boundary, firstWeekday: first, context: context)) ?? []
        let nudge = try? Wellbeing.currentNudge(patterns: patterns, now: now, boundary: boundary, nudgesEnabled: suggestionCards, context: context)
        wellbeing = WellbeingRead(snapshot: snapshot, nudge: nudge ?? nil)
    }

    /// A slim strip near the slider: the score's line, or how far gathering data has got. Tapping opens Wellbeing.
    /// The pattern card, at most once a day on Today (it stays on the Wellbeing tab).
    private func todayNudge(boundary: DayBoundary) -> WellbeingNudge? {
        guard let nudge = wellbeing?.nudge else { return nil }
        let today = boundary.logicalDate(at: now)
        let key = nudge.pattern.subjectKey
        let loggedToday = wellbeingLogs.contains { $0.nudgeKind == .wellbeing && $0.subjectKey == key && boundary.logicalDate(at: $0.sentAt) == today }
        return !loggedToday || todayCardKey == key ? nudge : nil
    }

    private func todayWellbeingCard(_ nudge: WellbeingNudge, boundary: DayBoundary) -> some View {
        WellbeingCard(nudge: nudge, onAction: {
            if nudge.pattern.kind != .habitNeglect && !requireAccess(.setCapacityLevel) { return }
            if case .openHabit = try? Wellbeing.apply(nudge, now: now, boundary: boundary, context: context) { openTab(.habits) }
            refreshWellbeing()
        }, onNotNow: {
            try? Wellbeing.dismiss(nudge, now: now, boundary: boundary, context: context)
            refreshWellbeing()
        })
        .task(id: nudge.pattern.subjectKey) {
            todayCardKey = nudge.pattern.subjectKey
            try? Wellbeing.markShown(nudge, now: now, boundary: boundary, context: context)
        }
    }

    // MARK: The slot at the top (SB-03, TD-05)

    /// One banner at a time, most pressing first: the trial has ended, the trial is ending, reminders are off.
    private func topBanner(eveningDue: Bool, clock: Date, boundary: DayBoundary) -> TodayBanner? {
        _ = bannerTick
        return TodayBanner.pick(
            access: store.access(settings: settings.first, boundary: boundary, now: now),
            trialBannerDismissedOn: store.trialBannerDismissedOn(), today: boundary.logicalDate(at: now),
            notificationsOffBanner: showsRemindersBanner(eveningDue: eveningDue, clock: clock, boundary: boundary))
    }

    @ViewBuilder private func bannerView(_ banner: TodayBanner, boundary: DayBoundary) -> some View {
        switch banner {
        case .readOnly:
            accessCard(symbol: "lock", text: SubscriptionCopy.readOnlyBanner, action: "Subscribe", id: "readOnlyBanner", dismiss: nil)
        case .trialEnding(let daysLeft):
            let start = store.trialStart(settings: settings.first, boundary: boundary)
            accessCard(symbol: "calendar", text: SubscriptionCopy.trialBanner(daysLeft: daysLeft, trialStart: start), action: "See plans", id: "trialBanner") {
                store.dismissTrialBanner(on: boundary.logicalDate(at: now)); bannerTick += 1
            }
        case .notificationsOff:
            remindersBanner(boundary)
        }
    }

    private func accessCard(symbol: String, text: String, action: String, id: String, dismiss: (() -> Void)?) -> some View {
        VStack(alignment: .leading, spacing: ThreadsSpace.row) {
            HStack(alignment: .top, spacing: ThreadsSpace.row) {
                Image(systemName: symbol).font(.title3).foregroundStyle(threads.ink).frame(width: 28)
                Text(text).threadsType(.lede).foregroundStyle(threads.ink)
                Spacer(minLength: 0)
                if let dismiss {
                    Button(action: dismiss) { Image(systemName: "xmark").foregroundStyle(threads.ink2).frame(width: 44, height: 44).contentShape(Rectangle()) }
                        .buttonStyle(.plain).accessibilityLabel("Dismiss").accessibilityIdentifier("\(id)Dismiss")
                }
            }
            Button(action) { showingPlans = true }.threadsType(.row).foregroundStyle(threads.ink).buttonStyle(.plain)
                .frame(minHeight: ThreadsHit.minimum).padding(.leading, 28 + ThreadsSpace.row).accessibilityIdentifier("\(id)Action")
        }
        .padding(ThreadsSpace.row)
        .background(RoundedRectangle(cornerRadius: ThreadsRadius.card).fill(threads.card))
        .overlay(RoundedRectangle(cornerRadius: ThreadsRadius.card).strokeBorder(threads.line2, lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(id)
    }

    /// The January card, or `nil`: only in January 2027, only until dismissed. The counts are only read inside the window, and by whether one
    /// exists (a fetch of one row), so Today does no extra work the rest of the year. In a debug in-memory run (the UI tests) it stays hidden
    /// unless `-JamaalCalmJanuary` asks for it, so those tests do not change when the real calendar reaches January.
    private func calmJanuary(today: CalendarDate) -> CalmJanuaryCard? {
        var day: CalendarDate? = today
        #if DEBUG
        if DebugLaunch.calmJanuary { day = CalendarDate(year: 2027, month: 1, day: 15) } else if DebugLaunch.inMemory { day = nil }
        #endif
        guard let day, CalmJanuary.isInWindow(day), !calmJanuaryDismissed else { return nil }
        func exists<T: PersistentModel>(_ type: T.Type) -> Int {
            var descriptor = FetchDescriptor<T>(); descriptor.fetchLimit = 1
            return ((try? context.fetch(descriptor))?.count) ?? 0
        }
        return CalmJanuary.card(today: day, taskCount: exists(TaskItem.self), anchorCount: exists(AnchorRule.self), habitCount: habits.count, dismissed: false)
    }

    private func calmJanuaryStep(_ kind: CalmJanuaryCard.Kind) {
        switch kind {
        case .list: if requireAccess(.createTask) { isAdding = true }
        case .anchor: openTab(.anchors)
        case .habit: openTab(.habits)
        }
    }

    /// Reminders are wanted on this device but off in the system: said once an evening, after the planning time.
    private func showsRemindersBanner(eveningDue: Bool, clock: Date, boundary: DayBoundary) -> Bool {
        let planning = settings.first?.planningMinute ?? 1200
        return ReminderStatus.showsBanner(
            permission: reminders.permission, remindersOnThisDevice: reminders.remindersOnThisDevice, now: clock, boundary: boundary,
            planningMinute: planning, tonightSettled: !eveningDue, dismissedOn: reminders.bannerDismissedOn, dontRemind: reminders.dontRemind)
    }

    private func remindersBanner(_ boundary: DayBoundary) -> some View {
        VStack(alignment: .leading, spacing: ThreadsSpace.row) {
            Text(ReminderCopy.banner).threadsType(.lede).foregroundStyle(threads.ink)
            AdaptiveButtons {
                Button(action: startPlanning) {
                    Text("Plan tomorrow").threadsType(.row).foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 52).background(Capsule().fill(threads.terra)).contentShape(Capsule())
                }
                .accessibilityIdentifier("bannerPlan")
                PillButton(title: "Not today", fills: true) { reminders.dismissBanner(today: boundary.logicalDate(at: now)) }
                    .accessibilityIdentifier("bannerNotToday")
            }
            .buttonStyle(.plain)
            Button("Don't remind me") { reminders.dontRemind = true }
                .threadsType(.meta).foregroundStyle(threads.ink2).buttonStyle(.plain).frame(minHeight: ThreadsHit.minimum)
                .accessibilityIdentifier("bannerDontRemind")
        }
        .padding(ThreadsSpace.row)
        .background(RoundedRectangle(cornerRadius: ThreadsRadius.card).fill(threads.card))
        .overlay(RoundedRectangle(cornerRadius: ThreadsRadius.card).strokeBorder(threads.line2, lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("remindersBanner")
    }

    /// The last run ended without the app leaving the screen. It never says "crashed" (a force-quit or a flat battery looks the same);
    /// *Send a note* opens a mail to support with the details already in it, and nothing is sent without that tap.
    private var exitNoticeCard: some View {
        VStack(alignment: .leading, spacing: ThreadsSpace.row) {
            CompanionRow {
                Text(ExitNoticeCopy.text).threadsType(.lede).foregroundStyle(threads.ink)
            }
            AdaptiveButtons {
                Button {
                    if let url = SupportMail.url(details: Diag.shared.reportLines().joined(separator: "\n")) { openURL(url) }
                    RunLifecycle.noticeAnswered(); showsExitNotice = false
                } label: {
                    Text(ExitNoticeCopy.send).threadsType(.row).foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 52).background(Capsule().fill(threads.terra)).contentShape(Capsule())
                }
                .accessibilityIdentifier("exitNoticeSend")
                PillButton(title: ExitNoticeCopy.notNow, fills: true) { RunLifecycle.noticeAnswered(); showsExitNotice = false }
                    .accessibilityIdentifier("exitNoticeNotNow")
            }
            .buttonStyle(.plain)
        }
        .padding(ThreadsSpace.row)
        .background(RoundedRectangle(cornerRadius: ThreadsRadius.card).fill(threads.card))
        .overlay(RoundedRectangle(cornerRadius: ThreadsRadius.card).strokeBorder(threads.line2, lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("exitNotice")
    }

    /// How many tasks were scheduled for today ahead of time, for the morning card to name.
    private var scheduledForToday: Int {
        let boundary = TodayDay.boundary(in: context)
        return (try? MorningCard.scheduledTasks(today: boundary.logicalDate(at: now), boundary: boundary, context: context))?.count ?? 0
    }

    /// TD-07: no plan was confirmed for today. Pick for today opens the shortened flow; Not now puts it away.
    private var morningCard: some View {
        VStack(alignment: .leading, spacing: ThreadsSpace.row) {
            CompanionRow {
                Text(TodayCopy.morningCard(scheduled: scheduledForToday)).threadsType(.lede).foregroundStyle(threads.ink)
            }
            AdaptiveButtons {
                Button(action: pickForToday) {
                    Text("Pick for today").threadsType(.row).foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 52).background(Capsule().fill(threads.terra))
                }
                .accessibilityIdentifier("pickForToday")
                PillButton(title: "Not now", fills: true) {
                    try? MorningCard.dismiss(now: now, boundary: TodayDay.boundary(in: context), context: context)
                    now = .now
                }
                .accessibilityIdentifier("morningNotNow")
            }
            .buttonStyle(.plain)
        }
        .padding(ThreadsSpace.row)
        .background(RoundedRectangle(cornerRadius: ThreadsRadius.card).fill(threads.card))
        .overlay(RoundedRectangle(cornerRadius: ThreadsRadius.card).strokeBorder(threads.line2, lineWidth: 1))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("morningCard")
    }

    private func pickForToday() {
        guard requireAccess(.morningCard) else { return }
        try? MorningCard.dismiss(now: now, boundary: TodayDay.boundary(in: context), context: context)
        planning = try? PlanningFlow(context: context, mode: .morning)
    }

    /// Opens (or resumes) tonight's planning: tomorrow's plan, looking back at today.
    private func startPlanning() {
        guard requireAccess(.planTomorrow) else { return }
        planning = try? PlanningFlow(context: context, mode: .evening)
    }

    private func statement(_ text: String) -> some View {
        Text(text).threadsType(.display(.compact)).foregroundStyle(threads.ink2)
            .padding(.vertical, ThreadsSpace.section)
            .accessibilityAddTraits(.isHeader)
    }

    /// The system toolbar, so it stays put while the list scrolls and the system can move it (to the side on a Duo's
    /// outer display): the date on the left, then one glass group with the category filter, Plan tomorrow and Add.
    @ToolbarContentBuilder
    private func todayToolbar(categories: [TaskCategory], isFiltering: Bool, label: String) -> some ToolbarContent {
        #if !os(macOS)
        ToolbarItem(placement: .jamaalLeading) {
            Text(label).threadsType(.label).foregroundStyle(threads.ink2).lineLimit(1).fixedSize()
        }
        .sharedBackgroundVisibility(.hidden)
        #endif
        ToolbarItemGroup(placement: .jamaalTrailing) {
            Menu {
                Picker("Show tasks from", selection: Binding(get: { filterState.selectedID }, set: { filterState.selectedID = $0 })) {
                    Text("All").tag(UUID?.none)
                    ForEach(categories, id: \.id) { category in Text(category.name).tag(Optional(category.id)) }
                }
            } label: {
                Label("Filter", systemImage: isFiltering ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease")
                    .labelStyle(.iconOnly)
            }
            .accessibilityLabel("Filter tasks by category")
            .accessibilityIdentifier("filterButton")
            if canShapeThePlan {
                Button(action: startPlanning) { Label("Plan tomorrow", systemImage: "moon").labelStyle(.iconOnly) }
                    .accessibilityIdentifier("planTomorrow")
            }
            Button { if requireAccess(.createTask) { isAdding = true } } label: { Label("Add", systemImage: "plus").labelStyle(.iconOnly) }
                .accessibilityIdentifier("addButton")
        }
    }

    /// TD-06: a session was closed at the rollover; offer to pick its task back up, or put the offer away.
    private func pickUpRow(_ row: PickUpRow) -> some View {
        let line = TodayCopy.pickUp(
            minutes: row.session.actualSeconds / 60, title: row.task.title,
            closedAt: TodayCopy.closeTime(rolloverMinute: settings.first?.rolloverMinute ?? 0))
        var text = AttributedString(line.before)
        var title = AttributedString(line.title); title.font = .custom("HankenGrotesk-SemiBold", size: 17)
        text.append(title); text.append(AttributedString(line.after))
        return VStack(alignment: .leading, spacing: ThreadsSpace.tight) {
            Divider().overlay(threads.line)
            HStack(alignment: .top, spacing: ThreadsSpace.row) {
                Image(systemName: "clock").font(.title3).foregroundStyle(threads.ink).padding(.top, 2)
                Text(text).threadsType(.body).foregroundStyle(threads.ink)
            }
            HStack(spacing: ThreadsSpace.row) {
                PillButton(title: "Pick it back up") {
                    dismissedPickUps.insert(row.task.id)
                    focus.begin(.task(row.task))
                }
                Button("Dismiss") { dismissedPickUps.insert(row.task.id) }
                    .threadsType(.row).foregroundStyle(threads.ink).buttonStyle(.plain)
                    .frame(minHeight: ThreadsHit.minimum)
            }
            .padding(.leading, 30)
            Divider().overlay(threads.line)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("pickUpRow")
    }

    @ViewBuilder
    private func anchorsSection(_ items: [TodayAnchorItem]) -> some View {
        if !items.isEmpty {
            let summary = TodayAnchors.summary(items)
            let next = summary.next.map { row in
                TodayCopy.NextAnchor(
                    title: row.title, isOpen: row.state == .open || row.state == .closingSoon,
                    start: Self.timeFormat.string(from: row.anchor.windowStart), end: Self.timeFormat.string(from: row.anchor.windowEnd))
            }
            CollapsibleSection(
                title: "Anchors", summary: TodayCopy.anchorsLine(attended: summary.attended, counting: summary.counting, next: next),
                identifier: "todayAnchorsToggle", isOpen: $anchorsOpen
            ) {
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    switch item {
                    case .plain(let row):
                        AnchorRowView(row: row, onTick: { tick(row) }, onOpen: { choosing = row.anchor })
                    case .group(let group):
                        AnchorGroupRowView(group: group, onTick: tick, onOpen: { choosing = $0.anchor })
                    }
                }
            }
        }
    }

    /// "Free until Asr · 1h 40m. Fits: Draft the architecture review.": the next gap before a fixed Anchor, and the first task in Today's order that
    /// fits it (#410). Shown only when there is such a gap and such a task; tapping it opens the task.
    @ViewBuilder
    private func nextGapRow(_ overview: TodayOverview, filter: TaskCategory?, anchorItems: [TodayAnchorItem], boundary: DayBoundary) -> some View {
        if let gap = nextGap(overview, filter: filter, anchorItems: anchorItems, boundary: boundary) {
            Button { isAdding = false; reviewDay = nil; openTask = gap.task; focusList() } label: {
                HStack(alignment: .firstTextBaseline, spacing: ThreadsSpace.tight) {
                    Text(TodayCopy.nextGapLine(
                        before: gap.before, minutes: gap.minutes, startsNow: gap.startsNow,
                        start: Self.timeFormat.string(from: gap.start), task: gap.task.title))
                        .threadsType(.lede).foregroundStyle(threads.ink).multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.footnote).foregroundStyle(threads.ink3)
                }
                .padding(ThreadsSpace.row)
                .background(RoundedRectangle(cornerRadius: ThreadsRadius.card).fill(threads.card))
                .overlay(RoundedRectangle(cornerRadius: ThreadsRadius.card).strokeBorder(threads.line2, lineWidth: 1))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Shows the task")
            .accessibilityIdentifier("nextGap")
        }
    }

    private func nextGap(_ overview: TodayOverview, filter: TaskCategory?, anchorItems: [TodayAnchorItem], boundary: DayBoundary) -> NextGap? {
        let settings = settings.first ?? UserSettings()
        var clock = now
        #if DEBUG
        if DebugLaunch.nextGap { clock = boundary.instant(of: overview.today, atMinute: 9 * 60) }
        if DebugLaunch.nextGapAfterHours { clock = boundary.instant(of: overview.today, atMinute: 20 * 60) }
        #endif
        let anchors = anchorItems.flatMap { item -> [AnchorInstance] in
            switch item {
            case .plain(let row): [row.anchor]
            case .group(let group): group.members.map(\.anchor)
            }
        }
        return NextGap.find(
            now: clock, today: overview.today, boundary: boundary, dayStartMinute: settings.dayStartMinute, dayEndMinute: settings.dayEndMinute,
            anchors: anchors, tasks: TodayTaskFilter.apply(overview.shown, to: filter))
    }

    @ViewBuilder
    private func habitsSection(_ habits: TodayHabits?) -> some View {
        if let habits, habits.total > 0 {
            CollapsibleSection(
                title: "Habits", summary: TodayCopy.habitsSummary(done: habits.done, total: habits.total),
                identifier: "todayHabitsToggle", isOpen: $habitsOpen
            ) {
                ForEach(habits.groups, id: \.group.id) { group in
                    HabitGroupView(group: group, onAction: { row, action in log(action, on: row) }, onBegin: { focus.begin(.habit($0.window)) }, onAddMinutes: { addingMinutes = MinutesTarget(habit: $0.habit, window: $0.window) })
                }
                ForEach(Array(habits.rows.enumerated()), id: \.element.window.id) { index, row in
                    HabitRowView(row: row, onAction: { log($0, on: row) }, onBegin: { focus.begin(.habit(row.window)) }, onAddMinutes: { addingMinutes = MinutesTarget(habit: row.habit, window: row.window) })
                    if index < habits.rows.count - 1 { Divider().overlay(threads.line) }
                }
            }
        }
    }

    private func isTiming(_ task: TaskItem) -> Bool {
        FocusSessions.liveSession(in: context)?.task === task
    }

    private func log(_ action: HabitLogAction, on row: TodayHabitRow) {
        now = .now
        let today = TodayDay.boundary(in: context).logicalDate(at: now)
        try? HabitLogging.apply(action, to: row.window, on: today, now: now, context: context)
    }

    @ViewBuilder
    private func tasksSection(_ overview: TodayOverview, filter: TaskCategory?) -> some View {
        let rows = TodayTaskFilter.apply(overview.shown + overview.completedToday, to: filter)
        if !rows.isEmpty || filter != nil {
            VStack(alignment: .leading, spacing: ThreadsSpace.tight) {
                SectionLabel(title: "Tasks")
                if rows.isEmpty, let filter {
                    HStack {
                        Text(TodayCopy.nothingIn(filter.name)).threadsType(.lede).foregroundStyle(threads.ink2)
                        Spacer()
                        Button("Show all") { filterID = nil }
                            .threadsType(.row).foregroundStyle(threads.ink).buttonStyle(.plain)
                            .frame(minHeight: ThreadsHit.minimum)
                            .accessibilityIdentifier("showAll")
                    }
                }
                ForEach(rows, id: \.id) { task in
                    TaskRow(task: task, doneTime: task.completedAt.map(Self.timeFormat.string(from:)),
                            trackedSeconds: FocusSessions.trackedSeconds(of: task, at: now), isTiming: isTiming(task),
                            onToggle: { toggle(task) }, onOpen: { isAdding = false; reviewDay = nil; openTask = task; focusList() }, isSelected: usesPanel && openTask?.id == task.id,
                            onBegin: rowBegin(task), onDrop: rowDrop(task))
                }
            }
        }
    }

    /// The two rows under *Also today*, past above future: **Yesterday** (Day review) and **Coming up**.
    @ViewBuilder
    private func lookBackAndAhead(today: CalendarDate, boundary: DayBoundary) -> some View {
        if let title = DayReviewCopy.yesterdayRow((try? PastDay.yesterdayRow(today: today, boundary: boundary, context: context)) ?? .hidden) {
            if usesPanel {
                yesterdayPanelRow(title, day: today.addingDays(-1))
            } else {
                linkRow(title, id: "yesterdayRow") { DayReviewScreen(day: today.addingDays(-1)) }
            }
        }
        let count = (try? ComingUp.read(in: context, today: today, boundary: boundary))?.count ?? 0
        linkRow(ComingUpCopy.rowTitle(count: count), id: "comingUpRow") { ComingUpScreen() }
    }

    /// At a wide layout Yesterday shows Day review in the detail column; the row shows the selected style while it is there.
    private func yesterdayPanelRow(_ title: String, day: CalendarDate) -> some View {
        let isSelected = reviewDay != nil
        return VStack(alignment: .leading, spacing: 0) {
            Divider().overlay(threads.line)
            Button { isAdding = false; openTask = nil; reviewDay = day } label: {
                HStack {
                    Text(title).threadsType(.lede).foregroundStyle(threads.ink2)
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(threads.ink3)
                }
                .padding(.horizontal, isSelected ? ThreadsSpace.row : 0)
                .frame(minHeight: ThreadsHit.minimum)
                .background {
                    if isSelected {
                        RoundedRectangle(cornerRadius: ThreadsRadius.card).fill(threads.card)
                            .overlay(RoundedRectangle(cornerRadius: ThreadsRadius.card).strokeBorder(threads.ink, lineWidth: 1.5))
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .accessibilityIdentifier("yesterdayRow")
        }
    }

    /// A quiet row that pushes a screen inside Today's own stack (so on a wide layout it takes the list column).
    private func linkRow<Destination: View>(_ title: String, id: String, @ViewBuilder destination: () -> Destination) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Divider().overlay(threads.line)
            NavigationLink { destination() } label: {
                HStack {
                    Text(title).threadsType(.lede).foregroundStyle(threads.ink2)
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(threads.ink3)
                }
                .frame(minHeight: ThreadsHit.minimum)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier(id)
        }
    }

    @ViewBuilder
    private func alsoToday(_ overview: TodayOverview) -> some View {
        if !overview.alsoToday.isEmpty {
            VStack(alignment: .leading, spacing: ThreadsSpace.tight) {
                Divider().overlay(threads.line)
                Button { withAnimation { alsoTodayOpen.toggle() } } label: {
                    HStack {
                        Text("Also today · \(overview.alsoToday.count)").threadsType(.lede).foregroundStyle(threads.ink2)
                        Spacer()
                        Image(systemName: alsoTodayOpen ? "chevron.up" : "chevron.down").foregroundStyle(threads.ink3)
                    }
                    .frame(minHeight: ThreadsHit.minimum)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(alsoTodayOpen ? "Hides them" : "Shows them")
                if alsoTodayOpen {
                    ForEach(overview.alsoToday, id: \.id) { task in
                        TaskRow(task: task, doneTime: nil, trackedSeconds: FocusSessions.trackedSeconds(of: task, at: now), isTiming: isTiming(task),
                            onToggle: { toggle(task) }, onOpen: { isAdding = false; reviewDay = nil; openTask = task; focusList() }, isSelected: usesPanel && openTask?.id == task.id,
                            onBegin: rowBegin(task), onDrop: rowDrop(task))
                    }
                }
            }
        }
    }

    /// The tick on an Anchor: Attended while the window is open, or undo once attended.
    private func tick(_ row: TodayAnchorRow) {
        perform(row.status == .attended ? .undo : .attended, on: row.anchor)
    }

    private func perform(_ action: AnchorAction, on anchor: AnchorInstance) {
        now = .now
        try? TodayAnchors.perform(action, on: anchor, now: now, boundary: TodayDay.boundary(in: context))
    }

    /// The right-click menu is for regular width (a Mac, or an iPad with a pointer); the phone's rows have none.
    private func rowBegin(_ task: TaskItem) -> (() -> Void)? {
        usesPanel ? { if requireAccess(.beginFocus) { focus.begin(.task(task)) } } : nil
    }

    /// The tasks the arrow keys walk, in the order Today draws them: the list, then "Also today" when it is open.
    private func navigableTasks(_ overview: TodayOverview?, filter: TaskCategory?) -> [TaskItem] {
        guard let overview else { return [] }
        return TodayTaskFilter.apply(overview.shown + overview.completedToday, to: filter) + (alsoTodayOpen ? overview.alsoToday : [])
    }

    private func focusList() {
        #if os(macOS)
        listFocused = true
        #endif
    }

    private func rowDrop(_ task: TaskItem) -> (() -> Void)? {
        usesPanel ? { droppingTask = task } : nil
    }

    private func drop(_ task: TaskItem) {
        guard requireAccess(.dropTask) else { return }
        TaskActions.drop(task, now: .now, boundary: TodayDay.boundary(in: context), context: context)
        if openTask?.id == task.id { openTask = nil }
        now = .now
    }

    private func toggle(_ task: TaskItem) {
        let boundary = TodayDay.boundary(in: context)
        if task.isCompleted {
            try? TaskActions.uncomplete(task, boundary: boundary, context: context)
        } else {
            TaskActions.complete(task, now: .now, boundary: boundary, context: context)
        }
        now = .now
    }

    private static let timeFormat: DateFormatter = {
        let f = DateFormatter()
        f.timeStyle = .short
        f.dateStyle = .none
        return f
    }()
}

/// What Today reads from Wellbeing: the snapshot and the card to show, if any.
struct WellbeingRead {
    var snapshot: WellbeingSnapshot
    var nudge: WellbeingNudge?
}

/// A timed habit's window the Add minutes sheet is open on.
struct MinutesTarget: Identifiable {
    let habit: Habit
    let window: HabitTimeWindow
    var id: UUID { window.id }
}

/// Pins its content to the list's usable width less the side margins, when `isOn`, so one long word at an accessibility size wraps
/// instead of widening the column. The width is measured by the caller (outside the scroll view), not taken from
/// `containerRelativeFrame`, which kept the *portrait* width after the phone was rotated to landscape and left Today as a narrow
/// column in the middle of the screen (#315). Until it has been measured the content is not pinned.
private struct PinnedToViewport: ViewModifier {
    let isOn: Bool
    let width: CGFloat

    @ViewBuilder
    func body(content: Content) -> some View {
        if isOn && width > 0 {
            content.frame(width: max(0, width - ThreadsSpace.gutter * 2), alignment: .leading)
        } else {
            content
        }
    }
}
