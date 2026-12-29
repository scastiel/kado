import Foundation

/// Gregorian YYYYMMDD, independent of the device calendar and time zone.
enum CalendarDay {
    static func date(for day: Int, calendar: Calendar) -> Date {
        let local = gregorian(in: calendar.timeZone)
        return local.date(from: DateComponents(
            year: day / 10_000, month: (day / 100) % 100, day: day % 100
        )) ?? .distantPast
    }

    static func number(for date: Date, calendar: Calendar) -> Int {
        let parts = gregorian(in: calendar.timeZone).dateComponents([.year, .month, .day], from: date)
        return (parts.year ?? 0) * 10_000 + (parts.month ?? 0) * 100 + (parts.day ?? 0)
    }

    private static func gregorian(in timeZone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }
}
