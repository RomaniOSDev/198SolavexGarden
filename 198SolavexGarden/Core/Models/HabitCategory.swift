import Foundation

enum HabitCategory: String, Codable, CaseIterable, Identifiable {
    case health = "Health"
    case learning = "Learning"
    case mindfulness = "Mindfulness"
    case general = "General"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .health: return "heart.fill"
        case .learning: return "book.fill"
        case .mindfulness: return "leaf.fill"
        case .general: return "star.fill"
        }
    }
}

enum HabitFrequency: String, Codable, CaseIterable, Identifiable {
    case daily = "Daily"
    case weekly = "Weekly"

    var id: String { rawValue }
}
