import Foundation

enum RecurrencePattern: String, Codable, CaseIterable, Identifiable {
    case none = "None"
    case daily = "Daily"
    case weekly = "Weekly"
    case weekdays = "Weekdays"
    case monday = "Every Monday"
    case tuesday = "Every Tuesday"
    case wednesday = "Every Wednesday"
    case thursday = "Every Thursday"
    case friday = "Every Friday"
    case saturday = "Every Saturday"
    case sunday = "Every Sunday"

    var id: String { rawValue }

    func nextDueDate(after date: Date) -> Date? {
        guard self != .none else { return nil }
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: date)

        switch self {
        case .none:
            return nil
        case .daily:
            return calendar.date(byAdding: .day, value: 1, to: start)
        case .weekly:
            return calendar.date(byAdding: .weekOfYear, value: 1, to: start)
        case .weekdays:
            var next = calendar.date(byAdding: .day, value: 1, to: start) ?? start
            for _ in 0..<7 {
                let weekday = calendar.component(.weekday, from: next)
                if weekday >= 2 && weekday <= 6 { return next }
                next = calendar.date(byAdding: .day, value: 1, to: next) ?? next
            }
            return next
        case .monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday:
            let target = targetWeekday
            var next = calendar.date(byAdding: .day, value: 1, to: start) ?? start
            for _ in 0..<14 {
                if calendar.component(.weekday, from: next) == target { return next }
                next = calendar.date(byAdding: .day, value: 1, to: next) ?? next
            }
            return next
        }
    }

    private var targetWeekday: Int {
        switch self {
        case .monday: return 2
        case .tuesday: return 3
        case .wednesday: return 4
        case .thursday: return 5
        case .friday: return 6
        case .saturday: return 7
        case .sunday: return 1
        default: return 1
        }
    }
}

enum TaskDueFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case today = "Today"
    case tomorrow = "Tomorrow"
    case overdue = "Overdue"

    var id: String { rawValue }
}

enum TaskSortOption: String, CaseIterable, Identifiable {
    case priority = "Priority"
    case dueDate = "Due Date"
    case category = "Category"
    case title = "Title"

    var id: String { rawValue }
}
