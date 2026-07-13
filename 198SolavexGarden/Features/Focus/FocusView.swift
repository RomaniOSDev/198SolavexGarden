import SwiftUI

struct FocusView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel = FocusViewModel()

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundPatternView()

                ScrollView {
                    VStack(spacing: 20) {
                        GardenArtBanner(
                            imageName: GardenArt.sunlight,
                            height: 120,
                            title: "Sun Sessions",
                            subtitle: "Sunlight unlocks watering for your garden"
                        )
                        .padding(.horizontal, 16)

                        dailyGoalCard

                        if viewModel.showBreakPrompt {
                            InfoBanner(
                                icon: "cup.and.saucer.fill",
                                title: "Work session complete!",
                                message: "Take a well-deserved break to recharge.",
                                primaryAction: "Start Break",
                                secondaryAction: "Skip",
                                onPrimary: { viewModel.startBreakFromPrompt() },
                                onSecondary: { viewModel.dismissBreakPrompt() }
                            )
                            .padding(.horizontal, 16)
                            .transition(.move(edge: .top).combined(with: .opacity))
                        }

                        if !viewModel.hasStarted {
                            EmptyStateView(
                                icon: "sun.max",
                                title: "Bring Sunlight to Your Garden",
                                subtitle: "Tap Start Session to begin a sunlight block for your plants."
                            )
                        }

                        timerRing

                        modeSegment

                        if viewModel.hasStarted {
                            TagPill(
                                text: "Elapsed \(viewModel.formattedElapsed)",
                                icon: "clock",
                                style: .accent
                            )
                        }

                        controlButtons
                        quickActions
                    }
                    .padding(.vertical, 16)
                    .tabBarScrollPadding()
                }

                if viewModel.showSuccessCheckmark {
                    SuccessCheckmarkView(isVisible: $viewModel.showSuccessCheckmark)
                }
            }
            .navigationTitle("Sun Sessions")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { viewModel.showingSettings = true } label: {
                        IconCircle(icon: "gearshape.fill", size: 36, color: Color("AppPrimary"))
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingSettings) { FocusSettingsSheet(viewModel: viewModel) }
            .sheet(isPresented: $viewModel.showingHistory) { FocusHistoryView() }
            .sheet(isPresented: $viewModel.showingStatistics) { FocusStatisticsView() }
            .sheet(isPresented: $viewModel.showSessionNoteSheet) {
                SessionNoteSheet(
                    note: $viewModel.pendingSessionNote,
                    onSave: { viewModel.saveSessionNote() },
                    onSkip: { viewModel.skipSessionNote() }
                )
            }
            .onAppear { viewModel.configure(store: store) }
            .onChange(of: scenePhase) { phase in
                if phase == .active { viewModel.resumeIfPaused() }
                else { viewModel.handleScenePhase(phase) }
            }
        }
    }

    private var dailyGoalCard: some View {
        AppCard(accent: Color("AppAccent")) {
            VStack(spacing: 12) {
                HStack {
                    IconCircle(icon: "target", size: 36, color: Color("AppAccent"))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Daily Sunlight Goal")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color("AppTextPrimary"))
                        Text("\(viewModel.todayFocusMinutes) of \(viewModel.dailyGoalMinutes) minutes")
                            .font(.caption)
                            .foregroundStyle(Color("AppTextSecondary"))
                    }
                    Spacer()
                    Text("\(Int(viewModel.dailyGoalProgress * 100))%")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(Color("AppAccent"))
                }
                ProgressView(value: viewModel.dailyGoalProgress)
                    .tint(Color("AppAccent"))
                    .scaleEffect(y: 1.5)
            }
        }
        .padding(.horizontal, 16)
    }

    private var timerRing: some View {
        ZStack {
            Circle()
                .stroke(
                    LinearGradient(
                        colors: [Color("AppSurface"), Color("AppBackground").opacity(0.7)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 16
                )
                .frame(width: 240, height: 240)
                .shadow(color: .black.opacity(0.15), radius: 8, y: 4)

            Circle()
                .trim(from: 0, to: viewModel.progress)
                .stroke(
                    LinearGradient(
                        colors: [Color("AppAccent"), Color("AppPrimary"), Color("AppAccent").opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 16, lineCap: .round)
                )
                .frame(width: 240, height: 240)
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 0.3), value: viewModel.progress)
                .scaleEffect(viewModel.completionAnimation ? 1.04 : 1.0)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color("AppAccent").opacity(0.08), Color.clear],
                        center: .center,
                        startRadius: 20,
                        endRadius: 110
                    )
                )
                .frame(width: 220, height: 220)
                .allowsHitTesting(false)

            VStack(spacing: 6) {
                Text(viewModel.formattedRemaining)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundStyle(Color("AppTextPrimary"))
                    .monospacedDigit()
                TagPill(text: viewModel.sessionType.displayName, style: .accent)
                if viewModel.isPaused {
                    TagPill(text: "Paused", icon: "pause.fill", style: .primary)
                }
            }
        }
        .frame(height: 260)
        .contentShape(Circle())
        .onTapGesture { if viewModel.hasStarted { viewModel.togglePause() } }
        .onLongPressGesture(minimumDuration: 0.5) {
            HapticManager.lightTap()
            viewModel.showingSettings = true
        }
    }

    private var modeSegment: some View {
        CustomSegmentedControl(
            options: SessionType.allCases.map(\.displayName),
            selection: Binding(
                get: { SessionType.allCases.firstIndex(of: viewModel.sessionType) ?? 0 },
                set: { viewModel.sessionType = SessionType.allCases[$0] }
            )
        )
        .padding(.horizontal, 16)
        .disabled(viewModel.isRunning || viewModel.isPaused)
    }

    private var controlButtons: some View {
        HStack(spacing: 12) {
            Button { viewModel.startSession(type: .work) } label: {
                Label("Start Session", systemImage: "sun.max.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(PrimaryButtonStyle())
            .disabled(viewModel.isRunning)

            Button { viewModel.startSession(type: .breakTime) } label: {
                Label("Break", systemImage: "pause.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(SecondaryButtonStyle())
            .disabled(viewModel.isRunning)
        }
        .padding(.horizontal, 16)
    }

    private var quickActions: some View {
        HStack(spacing: 0) {
            quickAction(icon: "list.bullet.rectangle", label: "Logs") {
                viewModel.showingHistory = true
            }
            quickAction(icon: "chart.bar.fill", label: "Stats") {
                viewModel.showingStatistics = true
            }
            if viewModel.hasStarted {
                quickAction(icon: "stop.fill", label: "Stop", color: Color("AppTextSecondary")) {
                    viewModel.stopSession()
                }
            }
        }
        .padding(.horizontal, 16)
    }

    private func quickAction(icon: String, label: String, color: Color = Color("AppPrimary"), action: @escaping () -> Void) -> some View {
        Button {
            HapticManager.lightTap()
            action()
        } label: {
            VStack(spacing: 6) {
                IconCircle(icon: icon, size: 40, color: color)
                Text(label)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(Color("AppTextSecondary"))
            }
            .frame(maxWidth: .infinity)
        }
    }
}

struct FocusSettingsSheet: View {
    @ObservedObject var viewModel: FocusViewModel
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss

    @State private var workMinutes: Double = 25
    @State private var breakMinutes: Double = 5
    @State private var goalMinutes: Double = 60

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    SectionHeader(title: "Presets")
                    LazyVStack(spacing: 10) {
                        ForEach(store.focusPresets) { preset in
                            FocusPresetCell(
                                preset: preset,
                                isActive: store.focusDurationSec == preset.workDurationSec
                            ) {
                                viewModel.applyPreset(preset)
                                workMinutes = Double(preset.workDurationSec / 60)
                                breakMinutes = Double(preset.breakDurationSec / 60)
                            }
                        }
                    }

                    sliderCard(title: "Work Duration", value: $workMinutes, range: 5...90, step: 5, suffix: "min")
                    sliderCard(title: "Break Duration", value: $breakMinutes, range: 1...30, step: 1, suffix: "min")
                    sliderCard(title: "Daily Goal", value: $goalMinutes, range: 15...240, step: 15, suffix: "min/day")
                }
                .padding(16)
            }
            .background(Color("AppBackground"))
            .navigationTitle("Sunlight Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        viewModel.updateWorkDuration(Int(workMinutes) * 60)
                        viewModel.updateBreakDuration(Int(breakMinutes) * 60)
                        viewModel.updateDailyGoal(Int(goalMinutes))
                        viewModel.markConfigured()
                        HapticManager.mediumTap()
                        dismiss()
                    }
                    .foregroundStyle(Color("AppPrimary"))
                }
            }
            .onAppear {
                workMinutes = Double(store.focusDurationSec / 60)
                breakMinutes = Double(store.breakDurationSec / 60)
                goalMinutes = Double(store.dailyFocusGoalMinutes)
            }
        }
        .presentationDetents([.large])
    }

    private func sliderCard(title: String, value: Binding<Double>, range: ClosedRange<Double>, step: Double, suffix: String) -> some View {
        AppCard {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color("AppTextPrimary"))
                    Spacer()
                    Text("\(Int(value.wrappedValue)) \(suffix)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color("AppAccent"))
                }
                Slider(value: value, in: range, step: step)
                    .tint(Color("AppPrimary"))
            }
        }
    }
}

struct SessionNoteSheet: View {
    @Binding var note: String
    let onSave: () -> Void
    let onSkip: () -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                IconCircle(icon: "pencil.and.list.clipboard", size: 56, color: Color("AppAccent"))
                Text("What did you accomplish?")
                    .font(.headline)
                    .foregroundStyle(Color("AppTextPrimary"))
                TextField("Session notes...", text: $note, axis: .vertical)
                    .lineLimit(4...8)
                    .padding(14)
                    .insetFieldBackground()
                    .foregroundStyle(Color("AppTextPrimary"))
                    .padding(.horizontal)
                Spacer()
            }
            .padding(.top, 24)
            .background(Color("AppBackground"))
            .navigationTitle("Session Note")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Skip") { onSkip() }.foregroundStyle(Color("AppTextSecondary"))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { onSave() }.foregroundStyle(Color("AppPrimary"))
                }
            }
        }
        .presentationDetents([.medium])
    }
}

struct FocusHistoryView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color("AppBackground").ignoresSafeArea()
                if store.completedSessions.isEmpty {
                    EmptyStateView(icon: "sun.max", title: "No sunlight yet", subtitle: "Complete a sun session to see your logs here.")
                } else {
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(store.completedSessions) { session in
                                FocusSessionCell(session: session)
                                    .contextMenu {
                                        Button(role: .destructive) {
                                            store.completedSessions.removeAll { $0.id == session.id }
                                        } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .navigationTitle("Sunlight Logs")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }.foregroundStyle(Color("AppPrimary"))
                }
            }
        }
    }
}

struct FocusStatisticsView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                BackgroundPatternView()
                ScrollView {
                    VStack(spacing: 20) {
                        MetricsRow(tiles: [
                            ("sun.max.fill", "\(store.todayFocusMinutes)m", "Today", Color("AppAccent")),
                            ("clock.fill", "\(store.totalFocusSeconds / 60)m", "Total", Color("AppPrimary")),
                            ("checkmark.seal.fill", "\(store.focusSessionsCompleted)", "Sessions", Color("AppAccent"))
                        ])

                        AppCard(accent: Color("AppAccent")) {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Sunlight — 7 Days")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color("AppTextPrimary"))
                                WeeklyStreakChart(counts: store.focusMinutesByDay())
                                    .frame(height: 120)
                            }
                        }
                    }
                    .padding(16)
                }
            }
            .navigationTitle("Sunlight Stats")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }.foregroundStyle(Color("AppPrimary"))
                }
            }
        }
    }
}
