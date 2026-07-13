import Foundation
import CoreGraphics

// MARK: - Season

enum GardenSeason: String, CaseIterable {
    case spring, summer, autumn, winter

    static var current: GardenSeason {
        let month = Calendar.current.component(.month, from: Date())
        switch month {
        case 3, 4, 5: return .spring
        case 6, 7, 8: return .summer
        case 9, 10, 11: return .autumn
        default: return .winter
        }
    }

    var title: String {
        switch self {
        case .spring: return "Spring"
        case .summer: return "Summer"
        case .autumn: return "Autumn"
        case .winter: return "Winter"
        }
    }

    var icon: String {
        switch self {
        case .spring: return "leaf.fill"
        case .summer: return "sun.max.fill"
        case .autumn: return "wind"
        case .winter: return "snowflake"
        }
    }
}

// MARK: - Growth & Health

enum GardenGrowthStage: Int, CaseIterable, Codable {
    case empty = 0
    case seed = 1
    case sprout = 2
    case sapling = 3
    case bloom = 4
    case mature = 5

    var title: String {
        switch self {
        case .empty: return "Empty Plot"
        case .seed: return "Seed Buried"
        case .sprout: return "First Sprout"
        case .sapling: return "Young Plant"
        case .bloom: return "In Bloom"
        case .mature: return "Mature Growth"
        }
    }

    var heightFactor: CGFloat {
        switch self {
        case .empty: return 0.05
        case .seed: return 0.12
        case .sprout: return 0.35
        case .sapling: return 0.55
        case .bloom: return 0.78
        case .mature: return 1.0
        }
    }
}

enum GardenHealth: String, Codable {
    case thriving
    case healthy
    case dry
    case wilted

    var title: String {
        switch self {
        case .thriving: return "Thriving"
        case .healthy: return "Healthy"
        case .dry: return "Needs Care"
        case .wilted: return "Wilted"
        }
    }
}

// MARK: - Species (collection, not generic badges)

struct GardenSpecies: Identifiable, Equatable {
    let id: String
    let name: String
    let lore: String
    let iconName: String
    let unlockHint: String

    static let catalog: [GardenSpecies] = [
        GardenSpecies(id: "moonseed", name: "Moonseed", lore: "Appears when you plant your first intention.", iconName: "leaf.fill", unlockHint: "Plant your first seed"),
        GardenSpecies(id: "sunflare", name: "Sunflare Bloom", lore: "Opens only after a real sunlight session.", iconName: "sun.max.fill", unlockHint: "Complete one sun session"),
        GardenSpecies(id: "dewdrop", name: "Dewdrop Fern", lore: "Grows when watering follows sunlight.", iconName: "drop.fill", unlockHint: "Water after sunlight"),
        GardenSpecies(id: "tenroot", name: "Tenroot Vine", lore: "Twines through ten planted seeds.", iconName: "leaf.arrow.circlepath", unlockHint: "Plant 10 seeds"),
        GardenSpecies(id: "orchard", name: "Orchard Heart", lore: "Awakens after fifty seeds take root.", iconName: "tree.fill", unlockHint: "Plant 50 seeds"),
        GardenSpecies(id: "emberleaf", name: "Emberleaf", lore: "Keeps glowing through a 3-day care streak.", iconName: "flame.fill", unlockHint: "Tend garden 3 days"),
        GardenSpecies(id: "harvest_crown", name: "Harvest Crown", lore: "Blooms after a full week of tending.", iconName: "crown.fill", unlockHint: "Tend garden 7 days"),
        GardenSpecies(id: "solara", name: "Solara Lily", lore: "Needs an hour of accumulated sunlight.", iconName: "sun.horizon.fill", unlockHint: "60 minutes of sunlight")
    ]

    static func species(forAchievementID id: String) -> GardenSpecies? {
        let map: [String: String] = [
            "first_task": "moonseed",
            "focused_starter": "sunflare",
            "habit_initiator": "dewdrop",
            "task_tactician": "tenroot",
            "power_user": "orchard",
            "three_day_streak": "emberleaf",
            "week_long_habit": "harvest_crown",
            "time_invested": "solara"
        ]
        guard let sid = map[id] else { return nil }
        return catalog.first { $0.id == sid }
    }
}

// MARK: - Journal

enum GardenJournalKind: String, Codable {
    case planted
    case watered
    case wateredBlocked
    case sunlight
    case wilted
    case recovered
    case speciesUnlocked
    case seasonNote

    var icon: String {
        switch self {
        case .planted: return "leaf.fill"
        case .watered: return "drop.fill"
        case .wateredBlocked: return "drop.triangle.fill"
        case .sunlight: return "sun.max.fill"
        case .wilted: return "thermometer.snowflake"
        case .recovered: return "sparkles"
        case .speciesUnlocked: return "star.fill"
        case .seasonNote: return "calendar"
        }
    }
}

struct GardenJournalEvent: Identifiable, Codable, Equatable {
    let id: UUID
    let date: Date
    let kind: GardenJournalKind
    let title: String
    let detail: String

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        kind: GardenJournalKind,
        title: String,
        detail: String
    ) {
        self.id = id
        self.date = date
        self.kind = kind
        self.title = title
        self.detail = detail
    }
}

// MARK: - Bed slot (visual plot)

struct GardenBed: Identifiable, Equatable {
    let id: Int
    let stage: GardenGrowthStage
    let health: GardenHealth
    let speciesName: String?
}
