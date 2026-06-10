import SwiftUI

struct DailyPlanningView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss
    @State private var selectedIDs: Set<UUID> = []

    private var availableTasks: [TaskItem] { store.tasks.filter { !$0.isComplete } }

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundPatternView()
                ScrollView {
                    VStack(spacing: 16) {
                        AppCard(accent: Color("AppPrimary")) {
                            HStack(spacing: 12) {
                                IconCircle(icon: "sun.max.fill", size: 44, color: Color("AppPrimary"))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Morning Planting")
                                        .font(.headline)
                                        .foregroundStyle(Color("AppTextPrimary"))
                                    Text("Choose up to 3 seeds to plant today")
                                        .font(.caption)
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                            }
                        }
                        .padding(.horizontal, 16)

                        if availableTasks.isEmpty {
                            EmptyStateView(
                                icon: "leaf",
                                title: "No seeds available",
                                subtitle: "Plant some seeds first, then plan your garden bed."
                            )
                        } else {
                            LazyVStack(spacing: 10) {
                                ForEach(availableTasks) { task in
                                    DailyPlanCell(
                                        task: task,
                                        isSelected: selectedIDs.contains(task.id)
                                    ) { toggleSelection(task.id) }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .padding(.vertical, 16)
                }
            }
            .navigationTitle("Today's Planting")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Later") { dismiss() }.foregroundStyle(Color("AppTextSecondary"))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save Seeds") { savePlan() }
                        .foregroundStyle(Color("AppPrimary"))
                        .disabled(selectedIDs.isEmpty)
                }
            }
            .onAppear { selectedIDs = Set(store.dailyPlanTaskIDs) }
        }
    }

    private func toggleSelection(_ id: UUID) {
        HapticManager.lightTap()
        if selectedIDs.contains(id) { selectedIDs.remove(id) }
        else if selectedIDs.count < 3 { selectedIDs.insert(id) }
        else { HapticManager.warning() }
    }

    private func savePlan() {
        store.setDailyPlan(taskIDs: Array(selectedIDs))
        HapticManager.mediumTap()
        SoundManager.playSuccess()
        dismiss()
    }
}

struct EndOfDayReviewView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundPatternView()
                ScrollView {
                    VStack(spacing: 20) {
                        AppCard(accent: Color("AppAccent")) {
                            HStack(spacing: 12) {
                                IconCircle(icon: "moon.stars.fill", size: 44, color: Color("AppAccent"))
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Evening Garden Review")
                                        .font(.headline)
                                        .foregroundStyle(Color("AppTextPrimary"))
                                    Text("Reflect on today's growth and plan ahead")
                                        .font(.caption)
                                        .foregroundStyle(Color("AppTextSecondary"))
                                }
                            }
                        }
                        .padding(.horizontal, 16)

                        reviewSection(title: "Harvested", icon: "checkmark.circle.fill", tasks: store.tasks.filter(\.isComplete), empty: "No seeds harvested yet")
                        reviewSection(title: "Still Growing", icon: "clock.fill", tasks: store.incompleteTasks(), empty: "Garden is all caught up!", showMove: true)

                        AppCard {
                            MetricsRow(tiles: [
                                ("sun.max.fill", "\(store.todayFocusMinutes)m", "Sunlight", Color("AppAccent")),
                                ("drop.fill", "\(store.habits.filter { $0.isCompleted(on: Date()) }.count)", "Watered", Color("AppPrimary")),
                                ("flame.fill", "\(store.streakDays)d", "Streak", Color("AppPrimary"))
                            ])
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 16)
                }
            }
            .navigationTitle("Garden Review")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        store.lastReviewDate = DateHelpers.startOfDay()
                        dismiss()
                    }
                    .foregroundStyle(Color("AppPrimary"))
                }
            }
        }
    }

    @ViewBuilder
    private func reviewSection(title: String, icon: String, tasks: [TaskItem], empty: String, showMove: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: title)
                .padding(.horizontal, 16)
            if tasks.isEmpty {
                Text(empty)
                    .font(.subheadline)
                    .foregroundStyle(Color("AppTextSecondary"))
                    .padding(.horizontal, 16)
            } else {
                LazyVStack(spacing: 8) {
                    ForEach(tasks) { task in
                        ReviewTaskCell(
                            task: task,
                            showMoveButton: showMove,
                            onMove: showMove ? { store.moveTaskToTomorrow(id: task.id) } : nil
                        )
                    }
                }
                .padding(.horizontal, 16)
            }
        }
    }
}

struct WeeklyReportView: View {
    @EnvironmentObject private var store: AppDataStore

    private var report: WeeklyReportData { store.weeklyReport() }

    var body: some View {
        AppCard(accent: Color("AppPrimary")) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Weekly Growth")
                        .font(.headline)
                        .foregroundStyle(Color("AppTextPrimary"))
                    Spacer()
                    TagPill(text: "\(report.currentStreak)d streak", icon: "flame.fill", style: .primary)
                }

                MetricsRow(tiles: [
                    ("leaf.fill", "\(report.tasksCompleted)", "Seeds", Color("AppPrimary")),
                    ("sun.max.fill", "\(report.focusMinutes)m", "Sunlight", Color("AppAccent")),
                    ("drop.fill", "\(report.habitCheckIns)", "Watered", Color("AppPrimary"))
                ])

                chartBlock(title: "Sunlight Minutes", data: report.dailyFocusBreakdown)
                chartBlock(title: "Daily Watering", data: report.dailyTaskBreakdown)
            }
        }
        .padding(.horizontal, 16)
    }

    private func chartBlock(title: String, data: [Int]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color("AppTextSecondary"))
            WeeklyStreakChart(counts: data)
                .frame(height: 72)
        }
    }
}
