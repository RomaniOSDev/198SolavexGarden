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

                        GardenArtBanner(
                            imageName: GardenArt.sceneBackground(for: garden),
                            height: 132,
                            title: garden.stageTitle,
                            subtitle: "\(garden.season.title) · \(Int(garden.vitality * 100))% vitality"
                        )
                        .padding(.horizontal, 16)
                        .frame(maxWidth: 640)

                        GardenSceneView(state: garden)
                            .padding(.horizontal, 16)
                            .frame(maxWidth: 640)

                        if let message = store.pendingGardenMessage {
                            GardenBlockedBanner(message: message) {
                                store.dismissGardenMessage()
                            }
                            .padding(.horizontal, 16)
                        }

                        GardenLegendCard(state: garden)
                            .padding(.horizontal, 16)
                            .frame(maxWidth: 640)

                        if store.shouldShowHabitReminder && !store.uncheckedHabitsToday().isEmpty {
                            habitAlert
                        }

                        // Core loop actions only — not a planner dashboard
                        loopActions
                            .padding(.horizontal, 16)
                            .frame(maxWidth: 640)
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

    private var loopActions: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                loopButton(
                    icon: "leaf.fill",
                    title: "Plant",
                    subtitle: tasksSubtitle,
                    color: Color("AppPrimary")
                ) { selectedTab = .tasks }

                loopButton(
                    icon: "sun.max.fill",
                    title: "Sunlight",
                    subtitle: "\(store.todayFocusMinutes)m today",
                    color: Color("AppAccent")
                ) { selectedTab = .focusHabits }
            }

            HStack(spacing: 12) {
                loopButton(
                    icon: "drop.fill",
                    title: "Water",
                    subtitle: store.hasSunlightToday ? habitsSubtitle : "Needs sun first",
                    color: Color("AppAccent")
                ) { selectedTab = .focusHabits }

                loopButton(
                    icon: "book.closed.fill",
                    title: "Journal",
                    subtitle: "\(garden.speciesDiscovered) species",
                    color: Color("AppPrimary")
                ) { selectedTab = .stats }
            }

            HomeWidgetCard(
                title: "Tend Garden",
                subtitle: "Plant → Sunlight → Water",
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
    }

    private func loopButton(icon: String, title: String, subtitle: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: {
            HapticManager.lightTap()
            action()
        }) {
            AppCard(accent: color) {
                VStack(alignment: .leading, spacing: 8) {
                    IconCircle(icon: icon, size: 36, color: color)
                    Text(title)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(Color("AppTextSecondary"))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
    }

    private var habitAlert: some View {
        InfoBanner(
            icon: "drop.fill",
            title: "\(store.uncheckedHabitsToday().count) plants need water",
            message: store.hasSunlightToday
                ? "Sunlight is ready — water your habits now."
                : "Get sunlight first, then watering will nourish the garden.",
            primaryAction: store.hasSunlightToday ? "Start Watering" : "Add Sunlight",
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

    private var tasksSubtitle: String {
        let open = store.incompleteTasks().count
        return open == 0 ? "Bed clear" : "\(open) seeds waiting"
    }

    private var habitsSubtitle: String {
        let done = store.habits.filter { $0.isCompleted(on: Date()) }.count
        let total = store.habits.count
        return total == 0 ? "Add habits" : "\(done)/\(total) watered"
    }
}
