import Foundation

struct TaskTemplate: Identifiable {
    let id: String
    let title: String
    let category: String
    let priority: TaskPriority
    let notes: String
    let subtaskTitles: [String]

    static let all: [TaskTemplate] = [
        TaskTemplate(
            id: "greenhouse_prep",
            title: "Greenhouse Prep",
            category: "Greenhouse",
            priority: .high,
            notes: "Prepare your workspace and plan what to grow this week.",
            subtaskTitles: ["Clear the greenhouse bench", "Review last week's harvest", "Choose 3 seeds to plant"]
        ),
        TaskTemplate(
            id: "morning_garden",
            title: "Morning Garden Walk",
            category: "Garden Bed",
            priority: .medium,
            notes: "Start the day by tending your garden with intention.",
            subtaskTitles: ["Check plant health", "Review today's seeds", "5 min stretch in fresh air"]
        ),
        TaskTemplate(
            id: "deep_sun_session",
            title: "Deep Sun Session",
            category: "Creative",
            priority: .high,
            notes: "A focused block of sunlight for your most important growth work.",
            subtaskTitles: ["Pick one seed to nurture", "Set a 25-min timer", "Note what bloomed"]
        ),
        TaskTemplate(
            id: "bed_cleanup",
            title: "Bed Cleanup",
            category: "Garden Bed",
            priority: .low,
            notes: "Clear finished plants and make room for new seeds.",
            subtaskTitles: ["Archive completed tasks", "Remove wilted items", "Plan tomorrow's planting"]
        )
    ]
}
