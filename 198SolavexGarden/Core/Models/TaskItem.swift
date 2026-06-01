import Foundation

struct TaskItem: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var category: String
    var priority: TaskPriority
    var isComplete: Bool
    var dueDate: Date?
    var notes: String
    var subtasks: [SubTaskItem]
    var recurrence: RecurrencePattern

    init(
        id: UUID = UUID(),
        title: String,
        category: String,
        priority: TaskPriority = .medium,
        isComplete: Bool = false,
        dueDate: Date? = nil,
        notes: String = "",
        subtasks: [SubTaskItem] = [],
        recurrence: RecurrencePattern = .none
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.priority = priority
        self.isComplete = isComplete
        self.dueDate = dueDate
        self.notes = notes
        self.subtasks = subtasks
        self.recurrence = recurrence
    }

    enum CodingKeys: String, CodingKey {
        case id, title, category, priority, isComplete
        case dueDate, notes, subtasks, recurrence
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        category = try container.decode(String.self, forKey: .category)
        priority = try container.decode(TaskPriority.self, forKey: .priority)
        isComplete = try container.decode(Bool.self, forKey: .isComplete)
        dueDate = try container.decodeIfPresent(Date.self, forKey: .dueDate)
        notes = try container.decodeIfPresent(String.self, forKey: .notes) ?? ""
        subtasks = try container.decodeIfPresent([SubTaskItem].self, forKey: .subtasks) ?? []
        recurrence = try container.decodeIfPresent(RecurrencePattern.self, forKey: .recurrence) ?? .none
    }

    var isOverdue: Bool {
        guard let dueDate, !isComplete else { return false }
        return DateHelpers.isOverdue(dueDate)
    }

    var isDueToday: Bool {
        guard let dueDate, !isComplete else { return false }
        return DateHelpers.isToday(dueDate)
    }

    var isDueTomorrow: Bool {
        guard let dueDate, !isComplete else { return false }
        return DateHelpers.isTomorrow(dueDate)
    }

    var subtaskProgress: Double {
        guard !subtasks.isEmpty else { return 0 }
        let done = subtasks.filter(\.isComplete).count
        return Double(done) / Double(subtasks.count)
    }

    var dueDateLabel: String? {
        guard let dueDate else { return nil }
        if isOverdue { return "Overdue" }
        if isDueToday { return "Today" }
        if isDueTomorrow { return "Tomorrow" }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: dueDate)
    }
}

enum TaskPriority: String, Codable, CaseIterable, Identifiable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"

    var id: String { rawValue }

    var sortOrder: Int {
        switch self {
        case .high: return 0
        case .medium: return 1
        case .low: return 2
        }
    }
}

enum TaskFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case incomplete = "Incomplete"
    case complete = "Complete"

    var id: String { rawValue }
}
