import Foundation

struct Achievement: Identifiable {
    let id: String
    let title: String
    let description: String
    let iconName: String

    static let all: [Achievement] = [
        Achievement(
            id: "first_task",
            title: "First Task",
            description: "Completed the very first task.",
            iconName: "checkmark.circle.fill"
        ),
        Achievement(
            id: "focused_starter",
            title: "Focused Starter",
            description: "Completed one focus session.",
            iconName: "timer"
        ),
        Achievement(
            id: "habit_initiator",
            title: "Habit Initiator",
            description: "Checked in on a habit once.",
            iconName: "leaf.fill"
        ),
        Achievement(
            id: "task_tactician",
            title: "Task Tactician",
            description: "Completed ten tasks.",
            iconName: "list.bullet.clipboard.fill"
        ),
        Achievement(
            id: "power_user",
            title: "Power User",
            description: "Reached 50 items.",
            iconName: "star.fill"
        ),
        Achievement(
            id: "three_day_streak",
            title: "Three-Day Streak",
            description: "Used the app 3 days in a row.",
            iconName: "flame.fill"
        ),
        Achievement(
            id: "week_long_habit",
            title: "Week-Long Habit",
            description: "Used the app 7 days in a row.",
            iconName: "calendar"
        ),
        Achievement(
            id: "time_invested",
            title: "Time Invested",
            description: "Spent 60 minutes total in the app.",
            iconName: "clock.fill"
        )
    ]
}
