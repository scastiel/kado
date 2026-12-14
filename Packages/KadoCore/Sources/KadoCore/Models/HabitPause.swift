import Foundation

/// A pause starts on the selected day. The resume day is the first day
/// back on the schedule. Store Gregorian calendar dates so travel across
/// time zones does not move either boundary to another day.
public struct HabitPause: Hashable, Codable, Sendable {
    private let startDay: Int
    private let resumeDay: Int?

    public init(start: Date, resume: Date? = nil, calendar: Calendar) {
        startDay = Self.dayNumber(for: start, calendar: calendar)
        resumeDay = resume.map { Self.dayNumber(for: $0, calendar: calendar) }
    }

    public func contains(_ date: Date, calendar: Calendar) -> Bool {
        let day = Self.dayNumber(for: date, calendar: calendar)
        return startDay <= day && (resumeDay.map { day < $0 } ?? true)
    }

    public func startDate(calendar: Calendar) -> Date {
        Self.date(for: startDay, calendar: calendar)
    }

    public func resumeDate(calendar: Calendar) -> Date? {
        resumeDay.map { Self.date(for: $0, calendar: calendar) }
    }

    private static func date(for day: Int, calendar: Calendar) -> Date {
        gregorian(in: calendar.timeZone).date(from: DateComponents(
            year: day / 10_000, month: (day / 100) % 100, day: day % 100
        )) ?? .distantPast
    }

    private static func dayNumber(for date: Date, calendar: Calendar) -> Int {
        let parts = gregorian(in: calendar.timeZone).dateComponents([.year, .month, .day], from: date)
        return (parts.year ?? 0) * 10_000 + (parts.month ?? 0) * 100 + (parts.day ?? 0)
    }

    private static func gregorian(in timeZone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }
}
