import Foundation

struct Habit: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var createdAt: Date
    var daysCompleted: [String]
    var category: HabitCategory
    var frequency: HabitFrequency
    var weeklyTarget: Int

    init(
        id: UUID = UUID(),
        title: String,
        createdAt: Date = Date(),
        daysCompleted: [String] = [],
        category: HabitCategory = .general,
        frequency: HabitFrequency = .daily,
        weeklyTarget: Int = 7
    ) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.daysCompleted = daysCompleted
        self.category = category
        self.frequency = frequency
        self.weeklyTarget = weeklyTarget
    }

    enum CodingKeys: String, CodingKey {
        case id, title, createdAt, daysCompleted, category, frequency, weeklyTarget
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        createdAt = try container.decode(Date.self, forKey: .createdAt)
        daysCompleted = try container.decode([String].self, forKey: .daysCompleted)
        category = try container.decodeIfPresent(HabitCategory.self, forKey: .category) ?? .general
        frequency = try container.decodeIfPresent(HabitFrequency.self, forKey: .frequency) ?? .daily
        weeklyTarget = try container.decodeIfPresent(Int.self, forKey: .weeklyTarget) ?? 7
    }

    func isCompleted(on date: Date) -> Bool {
        daysCompleted.contains(Habit.dayKey(for: date))
    }

    func completionsThisWeek(calendar: Calendar = .current) -> Int {
        let today = calendar.startOfDay(for: Date())
        guard let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: today)) else {
            return 0
        }
        var count = 0
        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: weekStart) else { continue }
            if isCompleted(on: day) { count += 1 }
        }
        return count
    }

    var weeklyProgress: Double {
        guard frequency == .weekly, weeklyTarget > 0 else { return 0 }
        return min(1.0, Double(completionsThisWeek()) / Double(weeklyTarget))
    }

    static func dayKey(for date: Date) -> String {
        DateHelpers.dayKey(for: date)
    }
}
