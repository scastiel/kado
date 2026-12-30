import SwiftUI

/// The name shown to the user and the ID to resolve on confirmation;
/// never retain a SwiftData record across a dialog or a store swap.
struct HabitDeletionTarget {
    let id: UUID
    let name: String
}

extension View {
    /// An alert (rather than an action-sheet popover) gives the user an
    /// explicit Cancel button on regular-width iPad as well as iPhone.
    func confirmHabitDeletion(
        _ target: Binding<HabitDeletionTarget?>,
        confirmID: String,
        perform: @escaping (UUID) -> Void
    ) -> some View {
        let title = target.wrappedValue.map { String(localized: "Delete “\($0.name)”?") }
            ?? String(localized: "Delete this habit?")
        return alert(
            title,
            isPresented: Binding(
                get: { target.wrappedValue != nil },
                set: { if !$0 { target.wrappedValue = nil } }
            ),
            presenting: target.wrappedValue
        ) { habit in
            Button(String(localized: "Cancel"), role: .cancel) {}
            Button(String(localized: "Delete"), role: .destructive) {
                perform(habit.id)
            }
            .accessibilityIdentifier(confirmID)
        } message: { _ in
            Text("This permanently deletes the habit and all of its history. This can’t be undone.")
        }
    }
}
