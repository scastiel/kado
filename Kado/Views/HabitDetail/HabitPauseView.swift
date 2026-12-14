import KadoCore
import SwiftData
import SwiftUI

struct HabitPauseView: View {
    private let habitID: UUID
    private let originalPauses: [HabitPause]
    private let editingIndex: Int?
    private let earliestStart: Date
    private let wasPaused: Bool

    @Environment(\.calendar) private var calendar
    @Environment(\.today) private var today
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \HabitRecord.sortOrder) private var habits: [HabitRecord]

    @State private var start: Date
    @State private var resumesAutomatically: Bool
    @State private var resume: Date
    @State private var showingSaveError = false

    init(habit: Habit, today: Date, calendar: Calendar) {
        habitID = habit.id
        originalPauses = habit.pauses
        let editingIndex = habit.pauses.lastIndex {
            $0.resumeDate(calendar: calendar).map { $0 > today } ?? true
        }
        self.editingIndex = editingIndex
        let editing = editingIndex.map { habit.pauses[$0] }
        let previousEnd = habit.pauses.enumerated().compactMap { index, pause in
            index == editingIndex ? nil : pause.resumeDate(calendar: calendar)
        }.max()
        let createdDay = calendar.startOfDay(for: habit.createdAt)
        let earliestStart = max(previousEnd ?? .distantPast, min(createdDay, today))
        self.earliestStart = earliestStart
        let start = editing?.startDate(calendar: calendar) ?? max(today, earliestStart)
        let resume = editing?.resumeDate(calendar: calendar)
        wasPaused = editing?.contains(today, calendar: calendar) ?? false
        _start = State(initialValue: start)
        _resumesAutomatically = State(initialValue: resume != nil)
        _resume = State(initialValue: resume ?? Self.nextDay(after: max(start, today), calendar: calendar))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    if wasPaused {
                        LabeledContent("Pause starts") {
                            Text(start, format: .dateTime.year().month().day())
                        }
                    } else {
                        DatePicker("Pause starts", selection: $start, in: earliestStart..., displayedComponents: .date)
                    }
                    Toggle("Resume automatically", isOn: $resumesAutomatically)
                    if resumesAutomatically {
                        DatePicker("Resume on", selection: $resume, in: earliestResume..., displayedComponents: .date)
                    }
                } footer: {
                    Text("Paused days don’t affect your score. The habit is scheduled again from the resume date.")
                }

                if editingIndex != nil {
                    Section {
                        if wasPaused {
                            Button("Resume today") { updatePause(resumingOn: today) }
                        } else {
                            Button("Cancel scheduled pause", role: .destructive) { save(nil) }
                        }
                    }
                }
            }
            .navigationTitle(editingIndex == nil ? Text("Pause habit") : Text("Manage pause"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { updatePause(resumingOn: resumesAutomatically ? resume : nil) }
                        .disabled(resumesAutomatically && resume < earliestResume)
                }
            }
            .onChange(of: earliestResume) { _, minimum in
                resume = max(resume, minimum)
            }
            .alert("Couldn’t save the pause", isPresented: $showingSaveError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Close and reopen the pause settings to try again.")
            }
        }
    }

    private var earliestResume: Date {
        Self.nextDay(after: start, calendar: calendar)
    }

    private static func nextDay(after date: Date, calendar: Calendar) -> Date {
        calendar.startOfDay(for: calendar.date(byAdding: .day, value: 1, to: date)!)
    }

    private func updatePause(resumingOn resumeDate: Date?) {
        if let resumeDate, calendar.isDate(resumeDate, inSameDayAs: start) {
            save(nil)
        } else {
            save(HabitPause(start: start, resume: resumeDate, calendar: calendar))
        }
    }

    private func save(_ pause: HabitPause?) {
        guard let record = habits.first(where: { $0.id == habitID && $0.archivedAt == nil }),
              record.pauses == originalPauses else {
            showingSaveError = true
            return
        }

        var pauses = originalPauses
        if let editingIndex { pauses.remove(at: editingIndex) }
        if let pause { pauses.append(pause) }
        record.pauses = pauses
        do {
            try modelContext.save()
        } catch {
            record.pauses = originalPauses
            showingSaveError = true
            return
        }
        WidgetReloader.reloadAll(using: modelContext)
        dismiss()
    }
}
