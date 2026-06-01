import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppDataStore
    @Binding var selectedTab: AppTab

    @State private var showDailyPlanning = false
    @State private var showAddTask = false

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundPatternView()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        HomeHeroBanner(
                            greeting: greetingText,
                            dateText: formattedDate,
                            streak: store.streakDays
                        )
                        .padding(.horizontal, 16)

                        if store.shouldShowHabitReminder && !store.uncheckedHabitsToday().isEmpty {
                            habitAlert
                        }

                        widgetGrid

                        weeklySnapshot
                    }
                    .tabBarScrollPadding()
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        HapticManager.lightTap()
                        showDailyPlanning = true
                    } label: {
                        IconCircle(icon: "sun.max.fill", size: 36, color: Color("AppPrimary"))
                    }
                }
            }
            .sheet(isPresented: $showDailyPlanning) { DailyPlanningView() }
            .sheet(isPresented: $showAddTask) {
                TaskFormSheet(mode: .add) { task in
                    store.addTask(task)
                    HapticManager.mediumTap()
                    SoundManager.playSuccess()
                    return true
                }
            }
        }
    }

    // MARK: - Widget Grid

    private var widgetGrid: some View {
        VStack(spacing: 12) {
            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
                spacing: 12
            ) {
                focusWidget
                planWidget
                tasksWidget
                habitsWidget
            }

            streakWidget
            quickActionsWidget
        }
        .padding(.horizontal, 16)
    }

    private var focusWidget: some View {
        HomeWidgetCard(
            title: "Focus Today",
            subtitle: "\(store.todayFocusMinutes)/\(store.dailyFocusGoalMinutes) min",
            imageName: "widget_focus",
            accent: Color("AppAccent"),
            onTap: { selectedTab = .focusHabits }
        ) {
            VStack(spacing: 10) {
                ProgressView(value: store.dailyFocusProgress)
                    .tint(Color("AppAccent"))
                    .scaleEffect(y: 1.8)
                HStack {
                    Label("\(store.focusSessionsCompleted) sessions", systemImage: "checkmark.seal")
                        .font(.caption2)
                        .foregroundStyle(Color("AppTextSecondary"))
                    Spacer()
                    Text("\(Int(store.dailyFocusProgress * 100))%")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color("AppAccent"))
                }
            }
        }
    }

    private var planWidget: some View {
        HomeWidgetCard(
            title: "Today's Plan",
            subtitle: planSubtitle,
            imageName: nil,
            accent: Color("AppPrimary"),
            onTap: { showDailyPlanning = true }
        ) {
            if store.dailyPlanTasks.isEmpty {
                HStack {
                    Image(systemName: "star")
                        .foregroundStyle(Color("AppTextSecondary"))
                    Text("Tap to set 3 priorities")
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                }
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(store.dailyPlanTasks.prefix(3).enumerated()), id: \.element.id) { idx, task in
                        HStack(spacing: 8) {
                            Text("\(idx + 1)")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(Color("AppBackground"))
                                .frame(width: 18, height: 18)
                                .background(Circle().fill(Color("AppPrimary")))
                            Text(task.title)
                                .font(.caption)
                                .foregroundStyle(Color("AppTextPrimary"))
                                .lineLimit(1)
                        }
                    }
                }
            }
        }
    }

    private var tasksWidget: some View {
        HomeWidgetCard(
            title: "Tasks",
            subtitle: tasksSubtitle,
            imageName: "widget_tasks",
            accent: Color("AppPrimary"),
            onTap: { selectedTab = .tasks }
        ) {
            HStack(spacing: 8) {
                taskStatPill(value: store.overdueTasksCount, label: "Overdue", style: .primary)
                taskStatPill(value: store.todayTasksCount, label: "Today", style: .accent)
                taskStatPill(value: store.incompleteTasks().count, label: "Open", style: .neutral)
            }
        }
    }

    private var habitsWidget: some View {
        HomeWidgetCard(
            title: "Habits",
            subtitle: habitsSubtitle,
            imageName: "widget_habits",
            accent: Color("AppAccent"),
            onTap: { selectedTab = .focusHabits }
        ) {
            let unchecked = store.uncheckedHabitsToday()
            if unchecked.isEmpty && !store.habits.isEmpty {
                Label("All done today!", systemImage: "checkmark.circle.fill")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color("AppPrimary"))
            } else if store.habits.isEmpty {
                Text("Add your first habit")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
            } else {
                VStack(spacing: 6) {
                    ForEach(unchecked.prefix(2)) { habit in
                        HStack {
                            Circle()
                                .stroke(Color("AppTextSecondary").opacity(0.4), lineWidth: 1.5)
                                .frame(width: 16, height: 16)
                            Text(habit.title)
                                .font(.caption)
                                .foregroundStyle(Color("AppTextPrimary"))
                                .lineLimit(1)
                            Spacer()
                        }
                    }
                    if unchecked.count > 2 {
                        Text("+\(unchecked.count - 2) more")
                            .font(.caption2)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
            }
        }
    }

    private var streakWidget: some View {
        HomeWidgetCard(
            title: "Activity Streak",
            subtitle: "Keep the momentum going",
            accent: Color("AppPrimary"),
            onTap: { selectedTab = .stats }
        ) {
            HStack(spacing: 16) {
                MetricsRow(tiles: [
                    ("flame.fill", "\(store.streakDays)d", "Current", Color("AppPrimary")),
                    ("trophy.fill", "\(store.longestStreak)d", "Best", Color("AppAccent")),
                    ("star.fill", "\(store.achievementsUnlocked.count)", "Badges", Color("AppPrimary"))
                ])
            }
        }
    }

    private var quickActionsWidget: some View {
        HomeWidgetCard(
            title: "Quick Actions",
            subtitle: "Jump right in",
            accent: Color("AppAccent")
        ) {
            HomeQuickActionGrid(
                onAddTask: { showAddTask = true },
                onStartFocus: { selectedTab = .focusHabits },
                onAddHabit: { selectedTab = .focusHabits },
                onDailyPlan: { showDailyPlanning = true }
            )
        }
    }

    private var weeklySnapshot: some View {
        HomeWidgetCard(
            title: "This Week",
            subtitle: "Focus minutes by day",
            accent: Color("AppAccent"),
            onTap: { selectedTab = .stats }
        ) {
            MiniBarChart(values: store.focusMinutesByDay())
            HStack {
                Text("Total: \(store.totalFocusSeconds / 60)m focus")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
                Spacer()
                Text("\(store.tasksCompleted) tasks done")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
            }
        }
        .padding(.horizontal, 16)
    }

    private var habitAlert: some View {
        InfoBanner(
            icon: "bell.badge.fill",
            title: "\(store.uncheckedHabitsToday().count) habits waiting",
            message: "Check in to maintain your streak.",
            primaryAction: "Go to Habits",
            onPrimary: { selectedTab = .focusHabits },
            onDismiss: { store.dismissHabitReminder() }
        )
        .padding(.horizontal, 16)
    }

    // MARK: - Helpers

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        case 17..<22: return "Good Evening"
        default: return "Good Night"
        }
    }

    private var formattedDate: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMMM d"
        return f.string(from: Date())
    }

    private var planSubtitle: String {
        store.dailyPlanTasks.isEmpty ? "Set your priorities" : "\(store.dailyPlanTasks.count) priorities set"
    }

    private var tasksSubtitle: String {
        let open = store.incompleteTasks().count
        return open == 0 ? "All caught up" : "\(open) open tasks"
    }

    private var habitsSubtitle: String {
        let done = store.habits.filter { $0.isCompleted(on: Date()) }.count
        let total = store.habits.count
        return total == 0 ? "Start a routine" : "\(done)/\(total) done today"
    }

    private func taskStatPill(value: Int, label: String, style: TagPill.TagStyle) -> some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.title3.weight(.bold))
                .foregroundStyle(Color("AppTextPrimary"))
            TagPill(text: label, style: style)
        }
        .frame(maxWidth: .infinity)
    }
}
