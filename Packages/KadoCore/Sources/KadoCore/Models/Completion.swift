import Foundation

/// A single recorded performance of a habit on a given day. `value`
/// semantics depend on the habit's type:
/// - `.binary` → ignored (presence means done).
/// - `.counter(target)` → units achieved (e.g. 6 of 8 glasses).
/// - `.timer(targetSeconds)` → seconds achieved.
/// - `.negative` → ignored; presence means "I had it" (failure).
///
/// Equality and hashing are by `id` only — same rationale as `Habit`.
public struct Completion: Identifiable, Hashable, Sendable {
    public let id: UUID
    public var habitID: UUID
    public var date: Date
    /// Gregorian YYYYMMDD. A legacy snapshot can arrive before backfill.
    public var logicalDay: Int?
    public var isDayEstimated: Bool
    public var value: Double
    public var note: String?

    public init(
        id: UUID = UUID(),
        habitID: UUID,
        date: Date,
        calendar: Calendar,
        value: Double = 1.0,
        note: String? = nil
    ) {
        self.init(
            id: id, habitID: habitID, date: date,
            logicalDay: CalendarDay.number(for: date, calendar: calendar),
            value: value, note: note
        )
    }

    public init(
        id: UUID = UUID(),
        habitID: UUID,
        date: Date,
        logicalDay: Int? = nil,
        isDayEstimated: Bool = false,
        value: Double = 1.0,
        note: String? = nil
    ) {
        self.id = id
        self.habitID = habitID
        self.date = date
        self.logicalDay = logicalDay
        self.isDayEstimated = isDayEstimated
        self.value = value
        self.note = note
    }

    /// Compare days without constructing a local midnight for every pair
    /// during history sorting and repeated schedule lookups.
    public func dayNumber(in calendar: Calendar) -> Int {
        logicalDay ?? CalendarDay.number(for: date, calendar: calendar)
    }

    public func day(in calendar: Calendar) -> Date {
        CalendarDay.date(for: dayNumber(in: calendar), calendar: calendar)
    }

    public static func == (lhs: Completion, rhs: Completion) -> Bool {
        lhs.id == rhs.id
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
