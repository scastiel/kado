import Foundation
import SwiftData

/// Migration plan for Kadō's persistent schema. Schemas are listed
/// oldest-to-newest; `stages` bridges each consecutive pair.
public enum KadoMigrationPlan: SchemaMigrationPlan {
    public static var schemas: [any VersionedSchema.Type] {
        [KadoSchemaV1.self, KadoSchemaV2.self, KadoSchemaV3.self, KadoSchemaV4.self, KadoSchemaV5.self, KadoSchemaV6.self]
    }

    public static var stages: [MigrationStage] {
        [
            .lightweight(
                fromVersion: KadoSchemaV1.self,
                toVersion: KadoSchemaV2.self
            ),
            .lightweight(
                fromVersion: KadoSchemaV2.self,
                toVersion: KadoSchemaV3.self
            ),
            .lightweight(
                fromVersion: KadoSchemaV3.self,
                toVersion: KadoSchemaV4.self
            ),
            .lightweight(
                fromVersion: KadoSchemaV4.self,
                toVersion: KadoSchemaV5.self
            ),
            .custom(
                fromVersion: KadoSchemaV5.self,
                toVersion: KadoSchemaV6.self,
                willMigrate: nil,
                didMigrate: { context in
                    try fillMissingCompletionDays(in: context)
                }
            )
        ]
    }

    /// Older clients can keep contributing records through CloudKit after
    /// schema migration. A missing day is the per-record migration marker.
    public static func fillMissingCompletionDays(
        in context: ModelContext,
        calendar: Calendar = .current
    ) throws {
        let missing = FetchDescriptor<CompletionRecord>(
            predicate: #Predicate { $0.logicalDay == nil }
        )
        let records = try context.fetch(missing)
        guard !records.isEmpty else { return }
        for record in records {
            record.fillMissingDay(calendar: calendar)
        }
        try context.save()
    }
}
