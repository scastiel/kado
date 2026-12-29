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

    @Test("Migration plan declares five successive lightweight stages")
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

    @Test("Lightweight migration from V1 populates default color and icon")
    func v1ToV2Migration() throws {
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

        // Step 2: reopen as V2 + migration plan; lightweight migration runs.
        let schema = Schema(versionedSchema: KadoSchemaV2.self)
        let config = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
        let container = try ModelContainer(
            for: schema,
            migrationPlan: KadoMigrationPlan.self,
            configurations: config
        )
        let habits = try container.mainContext.fetch(FetchDescriptor<KadoSchemaV2.HabitRecord>())
        #expect(habits.count == 1)
        let habit = try #require(habits.first)
        #expect(habit.name == "Pre-migration habit")
        #expect(habit.color == .blue)
        #expect(habit.icon == HabitIcon.default)
    }

    @Test("Lightweight migration from V2 populates default reminder fields")
    func v2ToV3Migration() throws {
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

        // Step 2: reopen as V3; lightweight stage fills reminder defaults.
        let schema = Schema(versionedSchema: KadoSchemaV3.self)
        let config = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
        let container = try ModelContainer(
            for: schema,
            migrationPlan: KadoMigrationPlan.self,
            configurations: config
        )
        let habits = try container.mainContext.fetch(FetchDescriptor<KadoSchemaV3.HabitRecord>())
        #expect(habits.count == 1)
        let habit = try #require(habits.first)
        #expect(habit.name == "V2 habit")
        #expect(habit.color == .orange)
        #expect(habit.remindersEnabled == false)
        #expect(habit.reminderHour == 9)
        #expect(habit.reminderMinute == 0)
    }

    @Test("Lightweight migration from V3 populates default sortOrder")
    func v3ToV4Migration() throws {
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

        // Step 2: reopen as V4; lightweight stage fills sortOrder default.
        let schema = Schema(versionedSchema: KadoSchemaV4.self)
        let config = ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
        let container = try ModelContainer(
            for: schema,
            migrationPlan: KadoMigrationPlan.self,
            configurations: config
        )
        let habits = try container.mainContext.fetch(FetchDescriptor<KadoSchemaV4.HabitRecord>())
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

    @Test("V5 timestamps remain intact and distinguishable after migration and reopening")
    func v5ToV6Migration() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: url) }
        let instant = TestCalendar.instant(TestCalendar.paris, 2026, 4, 13, 0, 30)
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

        let schema = Schema(versionedSchema: KadoSchemaV6.self)
        for pass in 1...2 {
            let container = try ModelContainer(
                for: schema, migrationPlan: KadoMigrationPlan.self,
                configurations: ModelConfiguration(schema: schema, url: url, cloudKitDatabase: .none)
            )
            let context = container.mainContext
            let records = try context.fetch(FetchDescriptor<CompletionRecord>())
            let old = try #require(records.first { $0.id == id })
            #expect(old.logicalDay == nil)
            #expect(old.date == instant)
            #expect(old.value == 3)
            #expect(old.note == "Legacy")
            #expect(old.day(in: TestCalendar.paris) == TestCalendar.instant(TestCalendar.paris, 2026, 4, 12))
            let habit = try #require(old.habit)
            if pass == 1 {
                CompletionLogger(calendar: TestCalendar.paris).setCounter(
                    for: habit, on: instant, to: 5, in: context
                )
                try context.save()
            } else {
                #expect(records.count == 2)
                let new = try #require(records.first { $0.id != id })
                #expect(new.logicalDay == 20260413)
                #expect(new.date == instant)
                #expect(new.value == 5)
                #expect(new.day(in: TestCalendar.utc) == TestCalendar.instant(TestCalendar.utc, 2026, 4, 13))
            }
        }
    }
}
