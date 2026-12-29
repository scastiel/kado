import Foundation

/// A pause starts on the selected day. The resume day is the first day
/// back on the schedule. Store Gregorian calendar dates so travel across
/// time zones does not move either boundary to another day.
public struct HabitPause: Hashable, Codable, Sendable {
    private let startDay: Int
    private let resumeDay: Int?

    public init(start: Date, resume: Date? = nil, calendar: Calendar) {
        startDay = CalendarDay.number(for: start, calendar: calendar)
        resumeDay = resume.map { CalendarDay.number(for: $0, calendar: calendar) }
    }

    public func contains(_ date: Date, calendar: Calendar) -> Bool {
        let day = CalendarDay.number(for: date, calendar: calendar)
        return startDay <= day && (resumeDay.map { day < $0 } ?? true)
    }

    public func startDate(calendar: Calendar) -> Date {
        CalendarDay.date(for: startDay, calendar: calendar)
    }

    public func resumeDate(calendar: Calendar) -> Date? {
        resumeDay.map { CalendarDay.date(for: $0, calendar: calendar) }
    }
}
