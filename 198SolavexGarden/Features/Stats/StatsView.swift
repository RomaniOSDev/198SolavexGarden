import SwiftUI

struct StatsView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var showDailyPlanning = false
    @State private var showEndOfDayReview = false

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundPatternView()

                ScrollView {
                    VStack(spacing: 20) {
                        heroMetrics

                        productivityActions

                        WeeklyReportView()

                        SectionHeader(title: "Species Discovered")
                            .padding(.horizontal, 16)

                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(Achievement.all) { achievement in
                                AchievementCell(
                                    achievement: achievement,
                                    isUnlocked: store.isAchievementUnlocked(achievement.id)
                                )
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 16)
                    .tabBarScrollPadding()
                }
            }
            .navigationTitle("Harvest")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .sheet(isPresented: $showDailyPlanning) { DailyPlanningView() }
            .sheet(isPresented: $showEndOfDayReview) { EndOfDayReviewView() }
        }
    }

    private var heroMetrics: some View {
        AppCard(accent: Color("AppPrimary")) {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Garden Progress")
                            .font(.headline)
                            .foregroundStyle(Color("AppTextPrimary"))
                        Text("\(store.achievementsUnlocked.count) of \(Achievement.all.count) species discovered")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    Spacer()
                    ProgressRing(
                        progress: Double(store.achievementsUnlocked.count) / Double(Achievement.all.count),
                        lineWidth: 4,
                        size: 48,
                        color: Color("AppPrimary")
                    )
                }
                MetricsRow(tiles: [
                    ("leaf.fill", "\(store.tasksCompleted)", "Seeds", Color("AppPrimary")),
                    ("sun.max.fill", "\(store.totalFocusSeconds / 60)m", "Sunlight", Color("AppAccent")),
                    ("flame.fill", "\(store.streakDays)d", "Streak", Color("AppPrimary"))
                ])
            }
        }
        .padding(.horizontal, 16)
    }

    private var productivityActions: some View {
        HStack(spacing: 12) {
            actionTile(icon: "sun.max.fill", title: "Plan Seeds", color: Color("AppPrimary")) {
                showDailyPlanning = true
            }
            actionTile(icon: "moon.stars.fill", title: "Garden Review", color: Color("AppAccent")) {
                showEndOfDayReview = true
            }
        }
        .padding(.horizontal, 16)
    }

    private func actionTile(icon: String, title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button {
            HapticManager.lightTap()
            action()
        } label: {
            AppCard(accent: color) {
                HStack(spacing: 10) {
                    IconCircle(icon: icon, size: 36, color: color)
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary").opacity(0.5))
                }
            }
        }
        .buttonStyle(.plain)
    }
}

struct SummaryMetricView: View {
    let title: String
    let value: String

    var body: some View {
        MetricTile(icon: "circle.fill", value: value, label: title)
    }
}
