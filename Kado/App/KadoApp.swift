import CoreData
import OSLog
import SwiftData
import SwiftUI
import KadoCore

@main
struct KadoApp: App {
    @AppStorage(DevModeDefaults.key, store: DevModeDefaults.sharedDefaults) private var isDevMode = false
    @AppStorage(DayStartDefaults.key, store: DayStartDefaults.sharedDefaults)
    private var dayStartHour = DayStartDefaults.defaultHour
    @AppStorage(WeekStartDefaults.key, store: WeekStartDefaults.sharedDefaults)
    private var weekStart: WeekStart = WeekStartDefaults.defaultValue
    @AppStorage(HabitThemeDefaults.key, store: HabitThemeDefaults.sharedDefaults)
    private var habitTheme: HabitTheme = HabitThemeDefaults.defaultValue
    @AppStorage(AppIconDefaults.key) private var appIcon: AppIcon = AppIconDefaults.defaultValue
    @Environment(\.scenePhase) private var scenePhase

    @State private var devModeController = DevModeController()
    @State private var cloudAccountStatus: any CloudAccountStatusObserving = Self.makeCloudAccountStatus()
    @State private var notificationScheduler: any NotificationScheduling
    @State private var notificationManager: NotificationManager
    @State private var tipJarStore = DefaultTipJarStore(tipNudge: DefaultTipNudgeService())
    @State private var supporterPack: any SupporterPackStoring = Self.makeSupporterPack()
    @State private var appIconApplier = AppIconApplier(switcher: LiveAppIconSwitcher())

    /// Raw wall-clock marker, bumped whenever the logical day may have
    /// changed. `\.today` is *derived* from it rather than stored, so
    /// changing the "Day starts at" hour re-resolves the current day
    /// immediately without needing its own invalidation path.
    @State private var clockMark: Date = .now

    /// `Calendar.current` with the user's "Week starts on" choice
    /// applied, injected as `\.calendar` at the root.
    ///
    /// The preference travels as a calendar rather than as a setting
    /// of its own because `Calendar` already models it: a view asking
    /// `calendar.firstWeekday` gets the region's answer by default and
    /// the user's the moment they override it, with nothing to wire up
    /// per view. The day boundary is built on the same calendar so the
    /// app has one, not two that agree by accident.
    private var weekCalendar: Calendar {
        weekStart.calendar()
    }

    /// Rebuilt on every `body` evaluation, so it always reflects the
    /// live `dayStartHour`.
    private var dayBoundary: DayBoundary {
        DayBoundary(calendar: weekCalendar, startHour: DayStartDefaults.clamp(dayStartHour))
    }

    /// The app, or — on a screenshot run that asked for it — the
    /// gallery of widgets it photographs tile by tile. Swapped here
    /// rather than inside `ContentView` so the gallery sits under the
    /// same container and environment the app does, and the seed task
    /// below still runs.
    @ViewBuilder
    private var rootView: some View {
        #if DEBUG
        if UITestSupport.showsWidgetGallery {
            WidgetGalleryView()
        } else {
            ContentView()
        }
        #else
        ContentView()
        #endif
    }

    /// The theme habits actually paint in: the stored pick, unless it
    /// needs a Supporter pack this device doesn't own. Read from the
    /// live store, so a purchase, restore or refund repaints at once.
    private var renderedHabitTheme: HabitTheme {
        HabitTheme.effective(preferred: habitTheme, isSupporter: supporterPack.isSupporter)
    }

    /// Puts the Home Screen icon back in line with the pick and the
    /// pack: the default when a refund lapsed it, the pick again after a
    /// restore. A no-op — and no system alert — when they already agree.
    /// A failure is logged, not shown: the user didn't ask for this
    /// switch, and the next foreground tries again.
    private func reconcileAppIcon() {
        let applier = appIconApplier
        let preferred = appIcon
        let isSupporter = supporterPack.isSupporter
        Task { @MainActor in
            do {
                try await applier.apply(preferred: preferred, isSupporter: isSupporter)
            } catch {
                Logger(subsystem: "dev.scastiel.kado", category: "app-icon")
                    .error("Couldn't reconcile the app icon: \(error.localizedDescription, privacy: .public)")
            }
        }
    }

    /// CloudKit's account observer — or, on a UI test run that asked
    /// for one, a signed-in account with healthy sync, since a test run
    /// has no CloudKit to sign in to.
    private static func makeCloudAccountStatus() -> any CloudAccountStatusObserving {
        #if DEBUG
        if UITestSupport.reportsICloudAvailable {
            return MockCloudAccountStatusObserver(status: .available, syncHealth: .healthy)
        }
        #endif
        return DefaultCloudAccountStatusObserver()
    }

    /// StoreKit's store — or, on a UI test run that asked to own the
    /// pack, a mock that does, since a test run can't buy it.
    private static func makeSupporterPack() -> any SupporterPackStoring {
        #if DEBUG
        if UITestSupport.forcesSupporter {
            return MockSupporterPackStore(isSupporter: true)
        }
        #endif
        return DefaultSupporterPackStore()
    }

    init() {
        #if DEBUG
        // Before anything opens a `ModelContainer`: a run that asked for
        // a clean slate needs the store files gone first.
        UITestSupport.applyLaunchArguments()
        #endif
        DevModeDefaults.migrateFromStandardIfNeeded()
        KadoFont.register()
        // The scheduler's reminder copy quotes a streak, and a
        // days-per-week streak is counted in calendar weeks — so it
        // needs the user's week, not the region's. Read from
        // `UserDefaults` rather than `@AppStorage`: `init` runs before
        // any property wrapper is readable.
        let scheduler = DefaultNotificationScheduler(
            center: LiveUserNotificationCenter(),
            calendar: WeekStartDefaults.calendar()
        )
        _notificationScheduler = State(initialValue: scheduler)
        _notificationManager = State(initialValue: NotificationManager(scheduler: scheduler))
    }

    var body: some Scene {
        let boundary = dayBoundary
        let container = devModeController.container(forDevMode: isDevMode)
        // Publish the active container to the process-scoped cache
        // so `CompleteHabitIntent` (running in-app via
        // `openAppWhenRun`) reuses the same instance instead of
        // opening a second CloudKit-attached one.
        ActiveContainer.shared.set(container)
        ActiveScheduler.shared.set(notificationScheduler)

        return WindowGroup {
            rootView
                .task { await cloudAccountStatus.refresh() }
                // A refund granted while the app was closed arrives as a
                // missing entitlement, not an update — this is where the
                // app (and, through the mirror, the widget) falls back.
                .task { await supporterPack.refreshEntitlement() }
                .task {
                    // Seed the widget's App Group JSON snapshot at
                    // launch so widgets have fresh data even if the
                    // user hasn't mutated anything since install.
                    fillMissingCompletionDays(in: container)
                    WidgetSnapshotBuilder.rebuildAndWrite(using: container.mainContext)
                }
                .task {
                    await notificationManager.configure()
                    // Seed pending notifications at launch so a user
                    // who installed yesterday and never opened the
                    // app still gets today's reminder.
                    RemindersSync.rescheduleAll(using: container.mainContext)
                }
                .onReceive(NotificationCenter.default.publisher(
                    for: NSPersistentCloudKitContainer.eventChangedNotification
                )) { notification in
                    let key = NSPersistentCloudKitContainer.eventNotificationUserInfoKey
                    guard let event = notification.userInfo?[key] as? NSPersistentCloudKitContainer.Event,
                          event.type == .import, event.endDate != nil else { return }
                    fillMissingCompletionDays(in: container)
                }
                .onReceive(NotificationCenter.default.publisher(for: .NSSystemTimeZoneDidChange)) { _ in
                    // Even on the same logical day, the next rollover and the widget
                    // timeline now belong to a different time zone.
                    clockMark = .now
                    WidgetReloader.reloadAll(using: container.mainContext)
                }
                .task(id: RolloverTick(mark: clockMark, hour: boundary.startHour)) {
                    await advanceAtNextDayEdge(boundary)
                }
                #if DEBUG
                // Asked of the controller rather than of `container`:
                // the dev-mode swap tests start in dev mode, so the
                // mounted container is the *dev* one and the store that
                // needs rows is the one they will swap to.
                .task {
                    UITestSupport.seedProductionIfRequested(
                        using: devModeController.productionContainerForUITests()
                    )
                }
                #endif
        }
        .modelContainer(container)
        .environment(\.cloudAccountStatus, cloudAccountStatus)
        .environment(\.notificationScheduler, notificationScheduler)
        .environment(\.tipJarStore, tipJarStore)
        .environment(\.supporterPack, supporterPack)
        .environment(\.appIconApplier, appIconApplier)
        .environment(\.calendar, weekCalendar)
        // The one calculator that reads `firstWeekday`: a
        // `.daysPerWeek` streak is counted in whole calendar weeks, so
        // the week it counts has to be the week the calendar draws.
        // The score and frequency evaluators answer `.daysPerWeek` over
        // a rolling seven days and are unaffected.
        .environment(\.streakCalculator, DefaultStreakCalculator(calendar: weekCalendar))
        .environment(\.today, boundary.startOfDay(for: clockMark))
        .environment(\.dayBoundary, boundary)
        .environment(\.habitTheme, renderedHabitTheme)
        .onChange(of: scenePhase) { _, newPhase in
            // Reconciles the pending set every time the app comes
            // to the foreground — handles clock-drift, day-rollover,
            // and cases where a background reminder fired while
            // the app was suspended.
            guard newPhase == .active else { return }
            reconcileAppIcon()
            guard !boundary.isDate(clockMark, inSameDayAs: .now) else {
                RemindersSync.rescheduleAll(using: container.mainContext)
                return
            }
            // A new day since the app was last awake. The edge task that
            // was sleeping towards it either never woke (the process was
            // frozen, then resumed just now) or is waking at this very
            // moment — and bumping `clockMark` *first* is what settles
            // it: the bump restarts that task for the next edge,
            // cancelling a waking one before it reaches its own reload,
            // so the rebuild below happens exactly once. Reorder these
            // two and a resumed task and this branch can both run a
            // multi-second series build back to back (#82).
            clockMark = .now
            // Deferred a tick so the resumed frame renders first — the
            // series build is synchronous on MainActor and, for a long
            // history, not instant. `reloadAll` reschedules reminders
            // too, so the branch above's call is not repeated here.
            Task { @MainActor in
                WidgetReloader.reloadAll(using: container.mainContext)
            }
        }
        .onChange(of: dayStartHour) { _, _ in
            // `\.today` re-derives itself from the new boundary, but the
            // widget renders a snapshot the app wrote under the old one.
            // Without this the home screen keeps yesterday's (or
            // tomorrow's) day until the next habit mutation.
            WidgetReloader.reloadAll(using: container.mainContext)
        }
        .onChange(of: habitTheme) { _, _ in
            // The widgets read the theme themselves, but only redraw
            // when their timeline reloads — without this the home
            // screen keeps the old hues until the next habit mutation.
            WidgetReloader.reloadAll(using: container.mainContext)
        }
        .onChange(of: supporterPack.isSupporter) { _, _ in
            // A purchase, restore or refund while the app is open.
            reconcileAppIcon()
        }
        .onChange(of: isDevMode) { oldValue, newValue in
            if newValue && !oldValue {
                devModeController.activateDevMode()
            } else if !newValue && oldValue {
                devModeController.deactivateDevMode()
            }
            let swapped = devModeController.container(forDevMode: newValue)
            ActiveContainer.shared.set(swapped)
            // The reload below reports the *new* store's day to the
            // celebration; without a reset it would be compared with
            // the old store's, and a dev dataset that happens to be
            // finished would throw confetti for flipping a toggle.
            DayCompletionCelebration.shared.reset()
            // Widgets read a JSON snapshot, not the live SwiftData
            // store. Without this the widget keeps showing the
            // previous dataset (dev vs production) until the next
            // habit mutation triggers `WidgetReloader.reloadAll`.
            WidgetReloader.reloadAll(using: swapped.mainContext)
        }
    }

    private func fillMissingCompletionDays(in container: ModelContainer) {
        do {
            // Keep the backfill independent of unsaved edits in the UI.
            try KadoMigrationPlan.fillMissingCompletionDays(in: ModelContext(container))
        } catch {
            Logger(subsystem: "dev.scastiel.kado", category: "migration")
                .error("Could not save legacy completion days: \(error.localizedDescription)")
        }
    }

    /// Identity for the day-edge task. Keyed on `clockMark` itself
    /// rather than the derived logical day, because one of the two
    /// edges — wall-clock midnight — deliberately leaves the logical
    /// day unchanged, and a task keyed on the logical day would finish
    /// without ever rescheduling itself.
    private struct RolloverTick: Equatable {
        let mark: Date
        let hour: Int
    }

    /// The next instant at which something the UI renders changes:
    /// either the day rolls over, or the wall clock passes midnight and
    /// Today's "still yesterday" caption becomes due.
    ///
    /// Under the default midnight hour the two coincide, so this is
    /// just the next midnight.
    private func nextDayEdge(_ boundary: DayBoundary, after now: Date) -> Date {
        let calendar = boundary.calendar
        let rollover = boundary.nextRollover(after: now)
        guard let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) else {
            return rollover
        }
        return min(rollover, calendar.startOfDay(for: tomorrow))
    }

    /// Advances the app's notion of "today" at the next day edge,
    /// without waiting for a backgrounding round-trip.
    ///
    /// Needed rather than nice-to-have in both directions: Today's
    /// caption promises "rolls over at 04:00", so leaving it up at
    /// 04:01 makes the app contradict itself — and the caption also has
    /// to *appear* at midnight, which is otherwise an instant when
    /// nothing in the view's inputs changes and SwiftUI has no reason
    /// to re-render. Bumping `clockMark` restarts this task, which
    /// schedules the following edge.
    @MainActor
    private func advanceAtNextDayEdge(_ boundary: DayBoundary) async {
        let delay = nextDayEdge(boundary, after: .now).timeIntervalSinceNow
        if delay > 0 {
            // Throws on cancellation — which is exactly what happens
            // when the hour setting changes and the task restarts.
            guard (try? await Task.sleep(for: .seconds(delay))) != nil else { return }
        }
        clockMark = .now
        // Read the container from the process-scoped cache rather than
        // capturing it: a dev-mode swap replaces the container without
        // changing this task's id, so a captured one would go stale and
        // write production data over the dev snapshot.
        guard let container = try? ActiveContainer.shared.get() else { return }
        // Full reload, not just `rebuildAndWrite` — the snapshot is
        // anchored to a day that just changed, and without the timeline
        // reload WidgetKit keeps rendering the old JSON for up to an
        // hour, which is precisely the disagreement this exists to stop.
        WidgetReloader.reloadAll(using: container.mainContext)
    }
}
