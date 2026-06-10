import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppDataStore
    @Binding var selectedTab: AppTab

    @State private var showDailyPlanning = false
    @State private var showAddTask = false

    private var garden: GardenState { store.gardenState }

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundPatternView()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        headerCard
                            .padding(.horizontal, 16)

                        GardenSceneView(state: garden)
                            .padding(.horizontal, 16)
                            .frame(maxWidth: 640)

                        if store.tasksCompleted == 0 && store.habits.isEmpty && store.focusSessionsCompleted == 0 {
                            GardenLegendCard(state: garden)
                                .padding(.horizontal, 16)
                        }

                        if store.shouldShowHabitReminder && !store.uncheckedHabitsToday().isEmpty {
                            habitAlert
                        }

                        widgetGrid
                        weeklySnapshot
                    }
                    .tabBarScrollPadding()
                    .padding(.top, 8)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationTitle("My Garden")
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

    private var headerCard: some View {
        AppCard(accent: Color("AppAccent")) {
            HStack(alignment: .center, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(greetingText)
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text(formattedDate)
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                    TagPill(
                        text: "\(garden.speciesDiscovered) species discovered",
                        icon: "star.fill",
                        style: .primary
                    )
                }
                Spacer()
                VStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.title3)
                        .foregroundStyle(Color("AppPrimary"))
                    Text("\(store.streakDays)d")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text("streak")
                        .font(.caption2)
                        .foregroundStyle(Color("AppTextSecondary"))
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(AppVisuals.insetWell)
                )
            }
        }
    }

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
        .frame(maxWidth: 640)
    }

    private var focusWidget: some View {
        HomeWidgetCard(
            title: "Sunlight Today",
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
                    Label("\(store.focusSessionsCompleted) sessions", systemImage: "sun.max")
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
            title: "Today's Planting",
            subtitle: planSubtitle,
            imageName: nil,
            accent: Color("AppPrimary"),
            onTap: { showDailyPlanning = true }
        ) {
            if store.dailyPlanTasks.isEmpty {
                HStack {
                    Image(systemName: "leaf")
                        .foregroundStyle(Color("AppTextSecondary"))
                    Text("Choose up to 3 seeds for today")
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
            title: "Seed Bed",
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
            title: "Watering",
            subtitle: habitsSubtitle,
            imageName: "widget_habits",
            accent: Color("AppAccent"),
            onTap: { selectedTab = .focusHabits }
        ) {
            let unchecked = store.uncheckedHabitsToday()
            if unchecked.isEmpty && !store.habits.isEmpty {
                Label("Garden watered today!", systemImage: "drop.fill")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Color("AppPrimary"))
            } else if store.habits.isEmpty {
                Text("Add a habit to water daily")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
            } else {
                VStack(spacing: 6) {
                    ForEach(unchecked.prefix(2)) { habit in
                        HStack {
                            Image(systemName: "drop")
                                .font(.caption)
                                .foregroundStyle(Color("AppAccent"))
                            Text(habit.title)
                                .font(.caption)
                                .foregroundStyle(Color("AppTextPrimary"))
                                .lineLimit(1)
                            Spacer()
                        }
                    }
                    if unchecked.count > 2 {
                        Text("+\(unchecked.count - 2) need water")
                            .font(.caption2)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                }
            }
        }
    }

    private var streakWidget: some View {
        HomeWidgetCard(
            title: "Garden Streak",
            subtitle: "Consistency helps your garden thrive",
            accent: Color("AppPrimary"),
            onTap: { selectedTab = .stats }
        ) {
            MetricsRow(tiles: [
                ("flame.fill", "\(store.streakDays)d", "Current", Color("AppPrimary")),
                ("trophy.fill", "\(store.longestStreak)d", "Best", Color("AppAccent")),
                ("star.fill", "\(garden.speciesDiscovered)", "Species", Color("AppPrimary"))
            ])
        }
    }

    private var quickActionsWidget: some View {
        HomeWidgetCard(
            title: "Tend Garden",
            subtitle: "Quick actions",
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
            title: "Weekly Growth",
            subtitle: "Sunlight minutes by day",
            accent: Color("AppAccent"),
            onTap: { selectedTab = .stats }
        ) {
            MiniBarChart(values: store.focusMinutesByDay())
            HStack {
                Text("Total: \(store.totalFocusSeconds / 60)m sunlight")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
                Spacer()
                Text("\(store.tasksCompleted) seeds planted")
                    .font(.caption)
                    .foregroundStyle(Color("AppTextSecondary"))
            }
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: 640)
    }

    private var habitAlert: some View {
        InfoBanner(
            icon: "drop.fill",
            title: "\(store.uncheckedHabitsToday().count) plants need water",
            message: "Check in on your habits to keep your garden healthy.",
            primaryAction: "Start Watering",
            onPrimary: { selectedTab = .focusHabits },
            onDismiss: { store.dismissHabitReminder() }
        )
        .padding(.horizontal, 16)
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good Morning, Gardener"
        case 12..<17: return "Good Afternoon, Gardener"
        case 17..<22: return "Good Evening, Gardener"
        default: return "Night Garden Watch"
        }
    }

    private var formattedDate: String {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMMM d"
        return f.string(from: Date())
    }

    private var planSubtitle: String {
        store.dailyPlanTasks.isEmpty ? "Plan your seeds" : "\(store.dailyPlanTasks.count) seeds chosen"
    }

    private var tasksSubtitle: String {
        let open = store.incompleteTasks().count
        return open == 0 ? "All seeds planted" : "\(open) seeds waiting"
    }

    private var habitsSubtitle: String {
        let done = store.habits.filter { $0.isCompleted(on: Date()) }.count
        let total = store.habits.count
        return total == 0 ? "Set up watering" : "\(done)/\(total) watered"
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
