import SwiftUI

enum AppTab: Int, CaseIterable, Identifiable {
    case home = 0
    case tasks = 1
    case focusHabits = 2
    case stats = 3
    case settings = 4

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .home: return "Garden"
        case .tasks: return "Plant"
        case .focusHabits: return "Grow"
        case .stats: return "Journal"
        case .settings: return "Settings"
        }
    }

    var icon: String {
        switch self {
        case .home: return "leaf.fill"
        case .tasks: return "leaf.arrow.circlepath"
        case .focusHabits: return "sun.max.fill"
        case .stats: return "basket.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject private var store: AppDataStore
    @State private var selectedTab: AppTab = .home
    @State private var showDailyPlanning = false
    @State private var showEndOfDayReview = false

    var body: some View {
        ZStack(alignment: .top) {
            Group {
                switch selectedTab {
                case .home:
                    HomeView(selectedTab: $selectedTab)
                case .tasks: TasksView()
                case .focusHabits: FocusHabitsContainerView()
                case .stats: StatsView()
                case .settings: SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if let achievement = store.pendingAchievement {
                AchievementBannerView(achievement: achievement)
                    .padding(.top, 8)
                    .zIndex(2)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .safeAreaInset(edge: .bottom, spacing: TabBarMetrics.insetSpacing) {
            CustomTabBar(selectedTab: $selectedTab)
                .background(
                    ZStack(alignment: .top) {
                        LinearGradient(
                            colors: [Color("AppSurface"), Color("AppBackground").opacity(0.96)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.1), Color.clear],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(height: 1)
                    }
                    .ignoresSafeArea(edges: .bottom)
                )
                .shadow(color: .black.opacity(0.18), radius: 8, y: -2)
        }
        .onAppear {
            store.seasonWelcomeIfNeeded()
            checkProductivityPrompts()
        }
        .sheet(isPresented: $showDailyPlanning) { DailyPlanningView() }
        .sheet(isPresented: $showEndOfDayReview) { EndOfDayReviewView() }
    }

    private func checkProductivityPrompts() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if store.shouldShowDailyPlanning { showDailyPlanning = true }
            else if store.shouldShowEndOfDayReview { showEndOfDayReview = true }
        }
    }
}

struct CustomTabBar: View {
    @Binding var selectedTab: AppTab

    var body: some View {
        HStack(spacing: 4) {
            ForEach(AppTab.allCases) { tab in
                TabBarItem(tab: tab, isSelected: selectedTab == tab) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                        selectedTab = tab
                    }
                    HapticManager.lightTap()
                }
            }
        }
        .padding(.horizontal, 10)
        .padding(.top, 8)
        .padding(.bottom, 10)
    }
}

struct TabBarItem: View {
    let tab: AppTab
    let isSelected: Bool
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        Capsule()
                            .fill(AppVisuals.primaryGradient)
                            .frame(width: 52, height: 32)
                            .shadow(color: Color("AppPrimary").opacity(0.35), radius: 4, y: 2)
                    }
                    Image(systemName: tab.icon)
                        .font(.system(size: 18, weight: isSelected ? .semibold : .regular))
                        .foregroundStyle(isSelected ? Color("AppBackground") : Color("AppTextSecondary"))
                }
                Text(tab.title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? Color("AppPrimary") : Color("AppTextSecondary"))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity)
            .scaleEffect(isPressed ? 0.92 : 1.0)
        }
        .buttonStyle(.plain)
        .frame(minHeight: 44)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { isPressed = true } }
                .onEnded { _ in withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { isPressed = false } }
        )
    }
}
