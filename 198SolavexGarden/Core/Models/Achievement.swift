import Foundation

struct Achievement: Identifiable {
    let id: String
    let title: String
    let description: String
    let iconName: String

    static let all: [Achievement] = [
        Achievement(
            id: "first_task",
            title: "First Seed",
            description: "Planted your very first seed by completing a task.",
            iconName: "leaf.fill"
        ),
        Achievement(
            id: "focused_starter",
            title: "Morning Sun",
            description: "Completed your first sunlight session.",
            iconName: "sun.max.fill"
        ),
        Achievement(
            id: "habit_initiator",
            title: "First Watering",
            description: "Watered your garden with a habit check-in.",
            iconName: "drop.fill"
        ),
        Achievement(
            id: "task_tactician",
            title: "Seed Collector",
            description: "Planted ten seeds in your garden.",
            iconName: "leaf.arrow.circlepath"
        ),
        Achievement(
            id: "power_user",
            title: "Master Gardener",
            description: "Planted fifty seeds across your garden beds.",
            iconName: "tree.fill"
        ),
        Achievement(
            id: "three_day_streak",
            title: "Three-Day Bloom",
            description: "Tended your garden 3 days in a row.",
            iconName: "flame.fill"
        ),
        Achievement(
            id: "week_long_habit",
            title: "Weekly Harvest",
            description: "Kept your garden alive for 7 days straight.",
            iconName: "calendar"
        ),
        Achievement(
            id: "time_invested",
            title: "Sunlight Keeper",
            description: "Provided 60 minutes of sunlight through focus.",
            iconName: "sun.horizon.fill"
        )
    ]
}
