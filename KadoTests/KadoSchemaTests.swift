import Testing
import Foundation
import SwiftData
@testable import Kado
import KadoCore

@Suite("KadoSchema + KadoMigrationPlan")
@MainActor
struct KadoSchemaTests {
    @Test("V1 version identifier is 1.0.0")
    func v1Version() {
        #expect(KadoSchemaV1.versionIdentifier == Schema.Version(1, 0, 0))
    }

    @Test("V2 version identifier is 2.0.0")
    func v2Version() {
        #expect(KadoSchemaV2.versionIdentifier == Schema.Version(2, 0, 0))
    }

    @Test("V3 version identifier is 3.0.0")
    func v3Version() {
        #expect(KadoSchemaV3.versionIdentifier == Schema.Version(3, 0, 0))
    }

    @Test("V4 version identifier is 4.0.0")
    func v4Version() {
        #expect(KadoSchemaV4.versionIdentifier == Schema.Version(4, 0, 0))
    }

    @Test("Migration plan declares five successive stages")
    func migrationPlanShape() {
        #expect(KadoMigrationPlan.schemas.count == 6)
        #expect(KadoMigrationPlan.stages.count == 5)
    }

    @Test("In-memory ModelContainer constructs from the current (V6) schema")
    func containerBuildsFromPlan() throws {
        let schema = Schema(versionedSchema: KadoSchemaV6.self)
        let container = try ModelContainer(
            for: schema,
            migrationPlan: KadoMigrationPlan.self,
            configurations: ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        )
        let habit = HabitRecord(name: "Smoke")
        container.mainContext.insert(habit)
        try container.mainContext.save()
        let fetched = try container.mainContext.fetch(FetchDescriptor<HabitRecord>())
        #expect(fetched.count == 1)
    }

    // A custom stage runs through the plan's final schema. Open each
    // historical store with the same destination the app uses.
    private func openCurrentStore(at url: URL) throws -> ModelContainer {
        let schema = Schema(versionedSchema: KadoSchemaV6.self)
        return try ModelContainer(
            for: schema, migrationPlan: KadoMigrationPlan.self,
            configurations: ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
        )
    }

    @Test("Upgrading from V1 populates default color and icon")
    func v1ToCurrentMigration() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("migration-test-\(UUID().uuidString).store")
        defer { try? FileManager.default.removeItem(at: url) }

        // Step 1: open a V1 store at the temp URL and insert a habit.
        do {
            let schema = Schema(versionedSchema: KadoSchemaV1.self)
            let config = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
            let container = try ModelContainer(
                for: schema,
                migrationPlan: nil,
                configurations: config
            )
            let habit = KadoSchemaV1.HabitRecord(name: "Pre-migration habit")
            container.mainContext.insert(habit)
            try container.mainContext.save()
        }

        let container = try openCurrentStore(at: url)
        let habits = try container.mainContext.fetch(FetchDescriptor<HabitRecord>())
        #expect(habits.count == 1)
        let habit = try #require(habits.first)
        #expect(habit.name == "Pre-migration habit")
        #expect(habit.color == .blue)
        #expect(habit.icon == HabitIcon.default)
    }

    @Test("Upgrading from V2 populates default reminder fields")
    func v2ToCurrentMigration() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("migration-test-\(UUID().uuidString).store")
        defer { try? FileManager.default.removeItem(at: url) }

        // Step 1: seed a V2 store.
        do {
            let schema = Schema(versionedSchema: KadoSchemaV2.self)
            let config = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
            let container = try ModelContainer(
                for: schema,
                migrationPlan: nil,
                configurations: config
            )
            let habit = KadoSchemaV2.HabitRecord(name: "V2 habit", color: .orange)
            container.mainContext.insert(habit)
            try container.mainContext.save()
        }

        let container = try openCurrentStore(at: url)
        let habits = try container.mainContext.fetch(FetchDescriptor<HabitRecord>())
        #expect(habits.count == 1)
        let habit = try #require(habits.first)
        #expect(habit.name == "V2 habit")
        #expect(habit.color == .orange)
        #expect(habit.remindersEnabled == false)
        #expect(habit.reminderHour == 9)
        #expect(habit.reminderMinute == 0)
    }

    @Test("Upgrading from V3 populates default sortOrder")
    func v3ToCurrentMigration() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("migration-test-\(UUID().uuidString).store")
        defer { try? FileManager.default.removeItem(at: url) }

        // Step 1: seed a V3 store.
        do {
            let schema = Schema(versionedSchema: KadoSchemaV3.self)
            let config = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
            let container = try ModelContainer(
                for: schema,
                migrationPlan: nil,
                configurations: config
            )
            let habit = KadoSchemaV3.HabitRecord(name: "V3 habit", color: .green)
            container.mainContext.insert(habit)
            try container.mainContext.save()
        }

        let container = try openCurrentStore(at: url)
        let habits = try container.mainContext.fetch(FetchDescriptor<HabitRecord>())
        #expect(habits.count == 1)
        let habit = try #require(habits.first)
        #expect(habit.name == "V3 habit")
        #expect(habit.color == .green)
        #expect(habit.sortOrder == 0)
    }

    @Test("V6 version identifier is 6.0.0")
    func v6Version() {
        #expect(KadoSchemaV6.versionIdentifier == Schema.Version(6, 0, 0))
    }

    @Test("V5 entries keep their local day after migration and reopening")
    func v5ToV6Migration() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: url) }
        var local = TestCalendar.utc
        local.timeZone = .current
        let instant = TestCalendar.instant(local, 2026, 4, 13, 0, 30)
        let id = UUID()
        do {
            let schema = Schema(versionedSchema: KadoSchemaV5.self)
            let container = try ModelContainer(
                for: schema, configurations: ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
            )
            let habit = KadoSchemaV5.HabitRecord(name: "Water")
            container.mainContext.insert(habit)
            container.mainContext.insert(KadoSchemaV5.CompletionRecord(
                id: id, date: instant, value: 3, note: "Legacy", habit: habit
            ))
            try container.mainContext.save()
        }

        for pass in 1...2 {
            let container = try openCurrentStore(at: url)
            let context = container.mainContext
            let records = try context.fetch(FetchDescriptor<CompletionRecord>())
            let old = try #require(records.first { $0.id == id })
            #expect(old.logicalDay == 20260413)
            #expect(old.isDayEstimated)
            #expect(old.date == instant)
            #expect(old.value == (pass == 1 ? 3 : 4))
            #expect(old.note == "Legacy")
            #expect(old.day(in: TestCalendar.paris) == TestCalendar.instant(TestCalendar.paris, 2026, 4, 13))
            let habit = try #require(old.habit)
            if pass == 1 {
                CompletionLogger(calendar: TestCalendar.paris).incrementCounter(
                    for: habit, on: TestCalendar.instant(TestCalendar.paris, 2026, 4, 13), in: context
                )
                try context.save()
            } else {
                #expect(records.count == 1)
                #expect(old.day(in: TestCalendar.utc) == TestCalendar.instant(TestCalendar.utc, 2026, 4, 13))
            }
        }
    }

    @Test("Late legacy records take the first device's day once, even without a parent")
    func lateArrivals() throws {
        let container = try ModelContainer(
            for: HabitRecord.self, CompletionRecord.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        )
        let context = container.mainContext
        let instant = TestCalendar.instant(TestCalendar.paris, 2026, 4, 13, 0, 30)
        let known = CompletionRecord(date: instant, calendar: TestCalendar.utc)
        context.insert(known)
        try context.save()
        try KadoMigrationPlan.fillMissingCompletionDays(in: context, calendar: TestCalendar.paris)
        #expect(known.logicalDay == 20260412)
        #expect(!known.isDayEstimated)

        let late = CompletionRecord(date: instant, value: 7, note: "Synced")
        late.logicalDay = nil
        context.insert(late)
        try context.save()
        try KadoMigrationPlan.fillMissingCompletionDays(in: context, calendar: TestCalendar.paris)
        #expect(late.logicalDay == 20260413)
        #expect(late.isDayEstimated)
        #expect(!context.hasChanges)
        try KadoMigrationPlan.fillMissingCompletionDays(in: context, calendar: TestCalendar.utc)
        #expect(late.logicalDay == 20260413)
        #expect(late.date == instant)
        #expect(late.value == 7)
        #expect(late.note == "Synced")
        #expect(known.logicalDay == 20260412)
        #expect(!context.hasChanges)
    }
}
