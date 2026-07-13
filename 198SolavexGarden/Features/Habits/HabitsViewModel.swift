import SwiftUI
import Combine

final class HabitsViewModel: ObservableObject {
    @Published var showingAddSheet = false
    @Published var editingHabit: Habit?
    @Published var showingSummary = false
    @Published var showingCalendar = false
    @Published var pulsingHabitID: UUID?
    @Published var showSuccessCheckmark = false
    @Published var dragOffset: CGFloat = 0
    @Published var selectedCategory: HabitCategory?

    private var store: AppDataStore?

    func configure(store: AppDataStore) {
        self.store = store
    }

    var habits: [Habit] {
        guard let store else { return [] }
        if let cat = selectedCategory {
            return store.habits.filter { $0.category == cat }
        }
        return store.habits
    }

    var isEmpty: Bool { store?.habits.isEmpty ?? true }

    var uncheckedCount: Int { store?.uncheckedHabitsToday().count ?? 0 }

    var shouldShowReminder: Bool { store?.shouldShowHabitReminder ?? false }

    func addHabit(
        title: String,
        startDate: Date,
        category: HabitCategory,
        frequency: HabitFrequency,
        weeklyTarget: Int
    ) -> Bool {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let store else { return false }
        let habit = Habit(
            title: trimmed,
            createdAt: startDate,
            category: category,
            frequency: frequency,
            weeklyTarget: weeklyTarget
        )
        store.addHabit(habit)
        HapticManager.mediumTap()
        SoundManager.playSuccess()
        return true
    }

    func updateHabit(_ habit: Habit) -> Bool {
        let trimmed = habit.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let store else { return false }
        store.updateHabit(habit)
        HapticManager.mediumTap()
        SoundManager.playSuccess()
        return true
    }

    func toggleCheckIn(_ habit: Habit) {
        guard let store else { return }
        let wasComplete = habit.isCompleted(on: Date())
        if wasComplete {
            _ = store.toggleHabitCheckIn(habitID: habit.id)
            HapticManager.lightTap()
            return
        }

        let watered = store.toggleHabitCheckIn(habitID: habit.id)
        if watered {
            HapticManager.lightTap()
            SoundManager.playComplete()
            HapticManager.success()
            SoundManager.playSuccess()
            pulsingHabitID = habit.id
            triggerSuccessFeedback()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
                self?.pulsingHabitID = nil
            }
        }
    }

    func deleteHabit(_ habit: Habit) {
        store?.deleteHabit(id: habit.id)
        HapticManager.lightTap()
    }

    func dismissReminder() {
        store?.dismissHabitReminder()
    }

    func streak(for habit: Habit) -> Int {
        store?.habitStreak(for: habit.id) ?? 0
    }

    func weeklyCompletionCounts() -> [Int] {
        guard let store else { return Array(repeating: 0, count: 7) }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<7).reversed().map { offset -> Int in
            guard let date = calendar.date(byAdding: .day, value: -offset, to: today) else { return 0 }
            let key = Habit.dayKey(for: date)
            return store.habits.filter { $0.daysCompleted.contains(key) }.count
        }
    }

    private func triggerSuccessFeedback() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { showSuccessCheckmark = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            withAnimation { self?.showSuccessCheckmark = false }
        }
    }
}
