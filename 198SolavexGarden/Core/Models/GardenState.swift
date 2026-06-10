import Foundation
import CoreGraphics

enum GardenGrowthStage: Int, CaseIterable {
    case dormant = 0
    case seedling = 1
    case sprout = 2
    case blooming = 3
    case flourishing = 4

    var title: String {
        switch self {
        case .dormant: return "Empty Bed"
        case .seedling: return "First Sprouts"
        case .sprout: return "Growing Strong"
        case .blooming: return "In Bloom"
        case .flourishing: return "Flourishing Garden"
        }
    }

    var icon: String {
        switch self {
        case .dormant: return "square.dashed"
        case .seedling: return "leaf"
        case .sprout: return "leaf.fill"
        case .blooming: return "camera.macro"
        case .flourishing: return "tree.fill"
        }
    }

    var plantScale: CGFloat {
        switch self {
        case .dormant: return 0.45
        case .seedling: return 0.6
        case .sprout: return 0.75
        case .blooming: return 0.9
        case .flourishing: return 1.0
        }
    }
}

struct GardenState {
    let sunlightLevel: Double
    let waterLevel: Double
    let soilRichness: Double
    let growthStage: GardenGrowthStage
    let plantCount: Int
    let seedsPlanted: Int
    let speciesDiscovered: Int
    let vitality: Double

    var stageTitle: String { growthStage.title }

    init(
        sunlightLevel: Double,
        waterLevel: Double,
        soilRichness: Double,
        growthStage: GardenGrowthStage,
        plantCount: Int,
        seedsPlanted: Int,
        speciesDiscovered: Int,
        vitality: Double
    ) {
        self.sunlightLevel = sunlightLevel
        self.waterLevel = waterLevel
        self.soilRichness = soilRichness
        self.growthStage = growthStage
        self.plantCount = plantCount
        self.seedsPlanted = seedsPlanted
        self.speciesDiscovered = speciesDiscovered
        self.vitality = vitality
    }

    static func from(store: AppDataStore) -> GardenState {
        let sunlight = store.dailyFocusProgress
        let totalHabits = max(store.habits.count, 1)
        let wateredToday = store.habits.filter { $0.isCompleted(on: Date()) }.count
        let water = store.habits.isEmpty ? 0 : Double(wateredToday) / Double(totalHabits)
        let soil = min(1.0, Double(store.tasksCompleted) / 25.0)
        let vitality = (sunlight * 0.4) + (water * 0.35) + (soil * 0.25)

        let stage: GardenGrowthStage
        switch vitality {
        case 0..<0.15: stage = .dormant
        case 0.15..<0.35: stage = .seedling
        case 0.35..<0.55: stage = .sprout
        case 0.55..<0.75: stage = .blooming
        default: stage = .flourishing
        }

        let plants = store.tasksCompleted == 0 && store.habits.isEmpty && store.focusSessionsCompleted == 0
            ? 1
            : min(5, max(1, store.tasksCompleted / 3 + store.habits.count / 2 + 1))

        return GardenState(
            sunlightLevel: sunlight,
            waterLevel: water,
            soilRichness: soil,
            growthStage: stage,
            plantCount: plants,
            seedsPlanted: store.tasksCompleted,
            speciesDiscovered: store.achievementsUnlocked.count,
            vitality: vitality
        )
    }
}
