import Foundation
import CoreGraphics

struct GardenState {
    let season: GardenSeason
    let sunlightLevel: Double
    let waterLevel: Double
    let soilRichness: Double
    let vitality: Double
    let health: GardenHealth
    let missedCareDays: Int
    let beds: [GardenBed]
    let seedsPlanted: Int
    let speciesDiscovered: Int
    let canWaterToday: Bool
    let hasSunlightToday: Bool
    let stageTitle: String

    var isWilted: Bool { health == .wilted || health == .dry }

    var growthStageIcon: String {
        if isWilted { return "exclamationmark.triangle.fill" }
        switch health {
        case .thriving: return "tree.fill"
        case .healthy: return "leaf.fill"
        case .dry: return "drop.triangle"
        case .wilted: return "thermometer.snowflake"
        }
    }

    static func from(store: AppDataStore) -> GardenState {
        let missed = store.missedCareDays
        let hasSun = store.todayFocusMinutes > 0
        let effectiveWaterCount: Int
        if hasSun {
            effectiveWaterCount = store.habits.filter { $0.isCompleted(on: Date()) }.count
        } else {
            // Watering without sunlight does not nourish the garden
            effectiveWaterCount = 0
        }

        let totalHabits = max(store.habits.count, 1)
        let water = store.habits.isEmpty ? 0 : Double(effectiveWaterCount) / Double(totalHabits)
        let sunlight = store.dailyFocusProgress
        let soil = min(1.0, Double(store.tasksCompleted) / 25.0)

        var vitality = (sunlight * 0.4) + (water * 0.35) + (soil * 0.25)

        // Wilt rules: 2+ missed days crush vitality
        if missed >= 4 {
            vitality = min(vitality, 0.12)
        } else if missed >= 2 {
            vitality = min(vitality, 0.28)
        }

        let health: GardenHealth
        if missed >= 4 || vitality < 0.12 {
            health = .wilted
        } else if missed >= 2 || vitality < 0.3 {
            health = .dry
        } else if vitality >= 0.7 {
            health = .thriving
        } else {
            health = .healthy
        }

        let beds = buildBeds(
            seedsPlanted: store.tasksCompleted,
            vitality: vitality,
            health: health,
            discovered: store.unlockedSpecies
        )

        let dominantStage = beds.map(\.stage).max(by: { $0.rawValue < $1.rawValue }) ?? .empty

        return GardenState(
            season: GardenSeason.current,
            sunlightLevel: sunlight,
            waterLevel: water,
            soilRichness: soil,
            vitality: vitality,
            health: health,
            missedCareDays: missed,
            beds: beds,
            seedsPlanted: store.tasksCompleted,
            speciesDiscovered: store.unlockedSpecies.count,
            canWaterToday: hasSun,
            hasSunlightToday: hasSun,
            stageTitle: health == .wilted ? "Wilted Garden" : dominantStage.title
        )
    }

    private static func buildBeds(
        seedsPlanted: Int,
        vitality: Double,
        health: GardenHealth,
        discovered: [GardenSpecies]
    ) -> [GardenBed] {
        let bedCount = 5
        let filled = min(bedCount, max(0, seedsPlanted == 0 && vitality < 0.05 ? 0 : max(1, min(bedCount, seedsPlanted / 2 + (vitality > 0.2 ? 1 : 0)))))

        return (0..<bedCount).map { index in
            guard index < filled || (seedsPlanted > 0 && index == 0) else {
                return GardenBed(id: index, stage: .empty, health: health, speciesName: nil)
            }

            let progress = vitality + Double(index) * 0.05 + Double(min(seedsPlanted, 20)) * 0.02
            let stage: GardenGrowthStage
            switch progress {
            case 0..<0.15: stage = seedsPlanted > 0 ? .seed : .empty
            case 0.15..<0.35: stage = .sprout
            case 0.35..<0.55: stage = .sapling
            case 0.55..<0.75: stage = .bloom
            default: stage = .mature
            }

            let speciesName = discovered.indices.contains(index) ? discovered[index].name : nil
            let bedHealth: GardenHealth = (stage == .empty) ? .healthy : health
            return GardenBed(id: index, stage: stage == .empty && seedsPlanted > index ? .seed : stage, health: bedHealth, speciesName: speciesName)
        }
    }
}
