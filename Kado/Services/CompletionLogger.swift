import Foundation
import SwiftData
import KadoCore

/// Counter/timer completion operations for the detail view's
/// quick-log surface. Mirrors `CompletionToggler`'s shape but
/// handles value-carrying mutations rather than presence toggles.
@MainActor
struct CompletionLogger {
    let calendar: Calendar

    init(calendar: Calendar = .current) {
        self.calendar = calendar
    }

    /// The day's recorded value, 0 when there is no record. Read
    /// before a mutation so the quick-log haptic can compare the
    /// value it moved from with the one it moved to.
    func value(for habit: HabitRecord, on date: Date = .now) -> Double {
        todayCompletion(for: habit, on: date)?.value ?? 0
    }

    /// Adds `delta` to today's completion value, creating a record
    /// if none exists.
    func incrementCounter(
        for habit: HabitRecord,
        on date: Date = .now,
        by delta: Double = 1,
        in context: ModelContext
    ) {
        if let existing = todayCompletion(for: habit, on: date) {
            existing.value += delta
        } else {
            let completion = CompletionRecord(date: date, calendar: calendar, value: delta, habit: habit)
            context.insert(completion)
        }
    }

    /// Subtracts 1 from today's completion value. When the value
    /// drops below 1, the record is deleted — unless it carries a
    /// note, in which case the value is zeroed to preserve the note.
    func decrementCounter(
        for habit: HabitRecord,
        on date: Date = .now,
        in context: ModelContext
    ) {
        guard let existing = todayCompletion(for: habit, on: date) else { return }
        if existing.value <= 1 {
            if existing.note != nil {
                existing.value = 0
            } else {
                context.delete(existing)
            }
        } else {
            existing.value -= 1
        }
    }

    /// Replaces today's completion with the exact value. Used by the
    /// "Log specific value…" sheet on the Today row's context menu —
    /// the row's `−/+` stepper handles unit changes; this handles
    /// "I forgot all day, set it to 5". A non-positive value deletes
    /// today's completion (preserves the "no completion ↔ not started"
    /// bijection).
    func setCounter(
        for habit: HabitRecord,
        on date: Date = .now,
        to value: Double,
        in context: ModelContext
    ) {
        if value <= 0 {
            clear(for: habit, on: date, in: context)
            return
        }
        if let existing = todayCompletion(for: habit, on: date) {
            existing.value = value
        } else {
            let completion = CompletionRecord(date: date, calendar: calendar, value: value, habit: habit)
            context.insert(completion)
        }
    }

    /// Empties the day: deletes its record, or zeroes the value when
    /// the record carries a note the user would otherwise lose. The
    /// day popover's Clear, `setCounter`'s non-positive branch and a
    /// timer stepped down to zero are all this one operation. No-op
    /// when the day has no record.
    func clear(
        for habit: HabitRecord,
        on date: Date = .now,
        in context: ModelContext
    ) {
        guard let existing = todayCompletion(for: habit, on: date) else { return }
        if existing.note != nil {
            existing.value = 0
        } else {
            context.delete(existing)
        }
    }

    /// Replaces today's completion with one recording the given
    /// session duration. Single-record-per-day invariant holds.
    /// Preserves any existing note on the record.
    func logTimerSession(
        for habit: HabitRecord,
        seconds: TimeInterval,
        on date: Date = .now,
        in context: ModelContext
    ) {
        if let existing = todayCompletion(for: habit, on: date) {
            existing.value = seconds
        } else {
            let completion = CompletionRecord(date: date, calendar: calendar, value: seconds, habit: habit)
            context.insert(completion)
        }
    }

    /// Sets or clears the note on the day's completion. When no record
    /// exists and `note` is non-empty, creates a zero-value record to
    /// hold the standalone note. Clearing the note on a zero-value
    /// record deletes it (no value + no note = no reason to exist).
    func setNote(
        for habit: HabitRecord,
        on date: Date = .now,
        to note: String?,
        in context: ModelContext
    ) {
        let normalized = note.flatMap { $0.isEmpty ? nil : $0 }
        if let existing = todayCompletion(for: habit, on: date) {
            if normalized == nil && existing.value == 0 {
                context.delete(existing)
            } else {
                existing.note = normalized
            }
        } else if let normalized {
            let completion = CompletionRecord(date: date, calendar: calendar, value: 0, note: normalized, habit: habit)
            context.insert(completion)
        }
    }

    /// Removes a specific completion: the History list's Delete, which
    /// addresses a record by identity rather than by day.
    func delete(_ completion: CompletionRecord, in context: ModelContext) {
        context.delete(completion)
    }

    private func todayCompletion(for habit: HabitRecord, on date: Date) -> CompletionRecord? {
        habit.completions?.first {
            calendar.isDate($0.day(in: calendar), inSameDayAs: date)
        }
    }
}
