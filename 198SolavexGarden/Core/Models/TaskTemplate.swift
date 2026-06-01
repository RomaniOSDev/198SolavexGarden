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
            id: "weekly_review",
            title: "Weekly Review",
            category: "Work",
            priority: .high,
            notes: "Review accomplishments and plan the upcoming week.",
            subtaskTitles: ["Review completed tasks", "Update priorities", "Plan next week goals"]
        ),
        TaskTemplate(
            id: "morning_routine",
            title: "Morning Routine",
            category: "Personal",
            priority: .medium,
            notes: "Start the day with intention and clarity.",
            subtaskTitles: ["Make bed", "Review today's plan", "10 min stretch"]
        ),
        TaskTemplate(
            id: "project_kickoff",
            title: "Project Kickoff",
            category: "Work",
            priority: .high,
            notes: "Set up a new project with clear milestones.",
            subtaskTitles: ["Define scope", "Set deadline", "Create first milestone"]
        ),
        TaskTemplate(
            id: "inbox_zero",
            title: "Inbox Zero",
            category: "Work",
            priority: .low,
            notes: "Process and organize pending items.",
            subtaskTitles: ["Sort emails", "Archive old items", "Flag urgent items"]
        )
    ]
}
