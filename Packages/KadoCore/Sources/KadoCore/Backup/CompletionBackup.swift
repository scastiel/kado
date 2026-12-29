import Foundation

/// DTO mirror of `Completion`, minus `habitID` — the parent
/// `HabitBackup` holds the habit identity via nesting.
public struct CompletionBackup: Hashable, Codable, Sendable {
    public var id: UUID
    public var date: Date
    public var logicalDay: Int?
    /// Present only for days inferred from a legacy timestamp.
    public var isDayEstimated: Bool?
    public var value: Double
    public var note: String?

    public init(
        id: UUID,
        date: Date,
        logicalDay: Int? = nil,
        isDayEstimated: Bool? = nil,
        value: Double = 1.0,
        note: String? = nil
    ) {
        self.id = id
        self.date = date
        self.logicalDay = logicalDay
        self.isDayEstimated = isDayEstimated
        self.value = value
        self.note = note
    }
}

public extension CompletionBackup {
    init(completion: Completion) {
        self.init(
            id: completion.id,
            date: completion.date,
            logicalDay: completion.logicalDay,
            isDayEstimated: completion.isDayEstimated ? true : nil,
            value: completion.value,
            note: completion.note
        )
    }

    func completionSnapshot(habitID: UUID) -> Completion {
        Completion(
            id: id,
            habitID: habitID,
            date: date,
            logicalDay: logicalDay,
            isDayEstimated: isDayEstimated ?? (logicalDay == nil),
            value: value,
            note: note
        )
    }
}
