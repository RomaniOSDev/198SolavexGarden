import SwiftUI
import Combine

final class TasksViewModel: ObservableObject {
    @Published var filter: TaskFilter = .all
    @Published var dueFilter: TaskDueFilter = .all
    @Published var sortOption: TaskSortOption = .priority
    @Published var searchText = ""
    @Published var editingTask: TaskItem?
    @Published var pulsingTaskID: UUID?
    @Published var showSuccessCheckmark = false
    @Published var showingTemplates = false

    private var store: AppDataStore?

    func configure(store: AppDataStore) {
        self.store = store
    }

    var filteredTasks: [TaskItem] {
        store?.filteredTasks(
            status: filter,
            dueFilter: dueFilter,
            searchText: searchText,
            sort: sortOption
        ) ?? []
    }

    var overdueCount: Int { store?.overdueTasksCount ?? 0 }
    var todayCount: Int { store?.todayTasksCount ?? 0 }
    var tomorrowCount: Int { store?.tomorrowTasksCount ?? 0 }

    func addTask(
        title: String,
        category: String,
        priority: TaskPriority,
        dueDate: Date?,
        notes: String,
        subtasks: [SubTaskItem],
        recurrence: RecurrencePattern
    ) -> Bool {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let store else { return false }
        let task = TaskItem(
            title: trimmed,
            category: category,
            priority: priority,
            dueDate: dueDate,
            notes: notes,
            subtasks: subtasks,
            recurrence: recurrence
        )
        store.addTask(task)
        HapticManager.mediumTap()
        SoundManager.playSuccess()
        triggerSuccessFeedback()
        return true
    }

    func updateTask(_ task: TaskItem) -> Bool {
        let trimmed = task.title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let store else { return false }
        store.updateTask(task)
        HapticManager.mediumTap()
        SoundManager.playSuccess()
        return true
    }

    func addFromTemplate(_ template: TaskTemplate) {
        store?.addTaskFromTemplate(template)
        HapticManager.mediumTap()
        SoundManager.playSuccess()
        triggerSuccessFeedback()
    }

    func completeTask(_ task: TaskItem) {
        guard let store, !task.isComplete else { return }
        store.completeTask(id: task.id)
        HapticManager.mediumTap()
        SoundManager.playComplete()
        pulsingTaskID = task.id
        triggerSuccessFeedback()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
            self?.pulsingTaskID = nil
        }
    }

    func toggleSubtask(taskID: UUID, subtaskID: UUID) {
        guard let store,
              let index = store.tasks.firstIndex(where: { $0.id == taskID }),
              let subIndex = store.tasks[index].subtasks.firstIndex(where: { $0.id == subtaskID })
        else { return }
        store.tasks[index].subtasks[subIndex].isComplete.toggle()
        HapticManager.lightTap()
    }

    func deleteTask(_ task: TaskItem) {
        store?.deleteTask(id: task.id)
        HapticManager.lightTap()
    }

    private func triggerSuccessFeedback() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            showSuccessCheckmark = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            withAnimation { self?.showSuccessCheckmark = false }
        }
    }
}
