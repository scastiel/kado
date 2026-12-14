import Foundation
import KadoCore
import SwiftData
import Testing

struct HabitPauseTests {
    private let calendar = TestCalendar.utc(firstWeekday: 2)

    @Test("Pauses hold the score steady for all schedule types, including with a log on a paused day")
    func scoreResumesOnSelectedDate() {
        let calculator = DefaultHabitScoreCalculator(alpha: 0.5, calendar: calendar)
        let evaluator = DefaultFrequencyEvaluator(calendar: calendar)
        let frequencies: [Frequency] = [
            .daily, .specificDays([.monday, .thursday]), .everyNDays(2), .daysPerWeek(3)
        ]
        for frequency in frequencies {
            let habit = Habit(name: "Read", frequency: frequency, type: .binary,
                              createdAt: TestCalendar.day(0), pauses: [pause(from: 1, to: 3)])
            let logs = [0, 1, 3].map { Completion(habitID: habit.id, date: TestCalendar.day($0)) }
            let history = calculator.scoreHistory(for: habit, completions: logs,
                                                  from: TestCalendar.day(0), to: TestCalendar.day(3))
            #expect(history.map(\.score) == [0.5, 0.5, 0.5, 0.75])
            #expect(!evaluator.isOutstanding(habit: habit, on: TestCalendar.day(2), completions: logs))
            #expect(!evaluator.isDueOrLogged(habit: habit, on: TestCalendar.day(1),
                                             completions: logs, calendar: calendar))
        }
    }

    @Test("A paused avoidance habit earns no credit and its grid cells show the pause")
    func pausedNegativeHabit() {
        let habit = Habit(name: "Avoid sugar", frequency: .daily, type: .negative,
                          createdAt: TestCalendar.day(0), pauses: [pause(from: 1)])
        let days = (0...2).map { calendar.startOfDay(for: TestCalendar.day($0)) }
        let calculator = DefaultHabitScoreCalculator(alpha: 0.5, calendar: calendar)
        let history = calculator.scoreHistory(for: habit, completions: [], from: days[0], to: days[2])
        #expect(history.map(\.score) == [0.5, 0.5, 0.5])
        let matrix = OverviewMatrix.compute(
            habits: [habit], completions: [], days: days, today: days[2],
            calendar: calendar, frequencyEvaluator: DefaultFrequencyEvaluator(calendar: calendar)
        )
        #expect(matrix.first?.days == [.scored(1), .paused, .paused])
    }

    @Test("Streak carries across paused days and grows again after resuming")
    func streakBridgesPause() {
        let habit = Habit(name: "Read", frequency: .daily, type: .binary,
                          createdAt: TestCalendar.day(0), pauses: [pause(from: 1, to: 3)])
        let logs = [0, 3].map { Completion(habitID: habit.id, date: TestCalendar.day($0)) }
        let calculator = DefaultStreakCalculator(calendar: calendar)
        #expect(calculator.current(for: habit, completions: logs, asOf: TestCalendar.day(2)) == 1)
        #expect(calculator.current(for: habit, completions: logs, asOf: TestCalendar.day(3)) == 2)
        #expect(calculator.best(for: habit, completions: logs, asOf: TestCalendar.day(3)) == 2)
    }

    @Test("A fully paused week carries a weekly streak without incrementing it")
    func streakBridgesPausedWeek() {
        let habit = Habit(name: "Read", frequency: .daysPerWeek(2), type: .binary,
                          createdAt: TestCalendar.day(0), pauses: [pause(from: 7, to: 14)])
        let logs = [0, 1, 14, 15].map { Completion(habitID: habit.id, date: TestCalendar.day($0)) }
        let calculator = DefaultStreakCalculator(calendar: calendar)
        #expect(calculator.current(for: habit, completions: logs, asOf: TestCalendar.day(10)) == 1)
        #expect(calculator.best(for: habit, completions: logs, asOf: TestCalendar.day(16)) == 2)
    }

    @Test("A pause starts and resumes on the chosen date after travel")
    func boundariesStayOnChosenDates() {
        let start = TestCalendar.instant(TestCalendar.paris, 2026, 12, 14)
        let end = TestCalendar.instant(TestCalendar.paris, 2026, 12, 16)
        let pause = HabitPause(start: start, resume: end, calendar: TestCalendar.paris)
        #expect(!pause.contains(TestCalendar.instant(calendar, 2026, 12, 13, 23), calendar: calendar))
        #expect(pause.contains(TestCalendar.instant(calendar, 2026, 12, 14), calendar: calendar))
        #expect(!pause.contains(TestCalendar.instant(calendar, 2026, 12, 16), calendar: calendar))
    }

    @Test("JSON and CSV carry completed and open pause periods")
    func backupRoundTrip() throws {
        let habit = Habit(name: "Read", frequency: .daily, type: .binary,
                          createdAt: TestCalendar.day(0), pauses: [pause(from: 1, to: 3), pause(from: 7)])
        let backup = BackupDocument(exportedAt: .now, appVersion: "", habits: [
            HabitBackup(habit: habit, completions: [])
        ])
        let json = try JSONDecoder().decode(BackupDocument.self, from: JSONEncoder().encode(backup))
        #expect(json.habits.first?.habitSnapshot.pauses == habit.pauses)
        let csv = CSVBackupCoder()
        #expect(try csv.decode(csv.encode(backup)).habits.first?.habitSnapshot.pauses == habit.pauses)
    }

    @Test("Migrating an existing habit preserves completions and initializes empty pause history")
    @MainActor
    func migratesFromV4() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("pause-migration-\(UUID().uuidString).store")
        defer { try? FileManager.default.removeItem(at: url) }

        do {
            let schema = Schema(versionedSchema: KadoSchemaV4.self)
            let config = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
            let container = try ModelContainer(for: schema, configurations: config)
            let habit = KadoSchemaV4.HabitRecord(name: "Read", sortOrder: 2)
            container.mainContext.insert(habit)
            container.mainContext.insert(KadoSchemaV4.CompletionRecord(habit: habit))
            try container.mainContext.save()
        }

        let schema = Schema(versionedSchema: KadoSchemaV5.self)
        let config = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
        let container = try ModelContainer(for: schema, migrationPlan: KadoMigrationPlan.self, configurations: config)
        let records = try container.mainContext.fetch(FetchDescriptor<HabitRecord>())
        let habit = try #require(records.first)
        #expect(habit.name == "Read")
        #expect(habit.sortOrder == 2)
        #expect(habit.completions?.count == 1)
        #expect(habit.pauses.isEmpty)

        habit.pauses = [pause(from: 1, to: 3)]
        try container.mainContext.save()
        let readContext = ModelContext(container)
        let saved = try readContext.fetch(FetchDescriptor<HabitRecord>())
        #expect(saved.first?.snapshot.pauses == habit.pauses)
    }

    private func pause(from start: Int, to end: Int? = nil) -> HabitPause {
        HabitPause(start: TestCalendar.day(start), resume: end.map(TestCalendar.day), calendar: calendar)
    }
}
