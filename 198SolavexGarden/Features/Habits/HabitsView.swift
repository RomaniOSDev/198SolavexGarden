import SwiftUI

struct HabitsView: View {
    @EnvironmentObject private var store: AppDataStore
    @StateObject private var viewModel = HabitsViewModel()
    @State private var showAddSheet = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                BackgroundPatternView()

                ScrollView {
                    VStack(spacing: 16) {
                        if let message = store.pendingGardenMessage {
                            GardenBlockedBanner(message: message) {
                                store.dismissGardenMessage()
                            }
                            .padding(.horizontal, 16)
                        }

                        AppCard(accent: Color("AppAccent")) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text(store.hasSunlightToday ? "Sunlight is active — watering nourishes plants" : "Need sunlight before watering")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(Color("AppTextPrimary"))
                                Text(store.hasSunlightToday
                                     ? "Check in on habits to water your garden beds."
                                     : "Complete a Sun Session first. Without sunlight, watering is blocked.")
                                    .font(.caption)
                                    .foregroundStyle(Color("AppTextSecondary"))
                            }
                        }
                        .padding(.horizontal, 16)

                        GardenArtBanner(
                            imageName: store.hasSunlightToday ? GardenArt.watering : GardenArt.wilt,
                            height: 110,
                            title: store.hasSunlightToday ? "Ready to Water" : "Waiting for Sun",
                            subtitle: store.hasSunlightToday ? "Habits nourish living beds" : "Sun session unlocks watering"
                        )
                        .padding(.horizontal, 16)

                        if viewModel.shouldShowReminder {
                            InfoBanner(
                                icon: "drop.fill",
                                title: "\(viewModel.uncheckedCount) plants need water",
                                message: "Water after sunlight to keep beds healthy.",
                                onDismiss: { viewModel.dismissReminder() }
                            )
                            .padding(.horizontal, 16)
                        }

                        categoryChips

                        if viewModel.isEmpty {
                            EmptyStateView(
                                icon: "drop.fill",
                                title: "No watering habits yet",
                                subtitle: "Add a daily watering habit. It only counts after a sun session.",
                                buttonTitle: "Add Watering Habit"
                            ) { showAddSheet = true }
                        } else {
                            LazyVStack(spacing: 10) {
                                ForEach(viewModel.habits) { habit in
                                    HabitCell(
                                        habit: habit,
                                        isCompletedToday: habit.isCompleted(on: Date()),
                                        streak: viewModel.streak(for: habit),
                                        isPulsing: viewModel.pulsingHabitID == habit.id,
                                        onToggle: { viewModel.toggleCheckIn(habit) }
                                    )
                                    .onTapGesture { viewModel.editingHabit = habit }
                                    .contextMenu {
                                        Button { viewModel.editingHabit = habit } label: {
                                            Label("Edit", systemImage: "pencil")
                                        }
                                        Button(role: .destructive) { viewModel.deleteHabit(habit) } label: {
                                            Label("Delete", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 16)

                            if viewModel.showingSummary || viewModel.dragOffset < -40 {
                                weeklyChart
                                    .transition(.move(edge: .bottom).combined(with: .opacity))
                            }
                        }
                    }
                    .tabBarScrollPadding()
                    .padding(.top, 8)
                }

                FloatingAddButton { showAddSheet = true }
                    .padding(.trailing, 20)
                    .padding(.bottom, TabBarMetrics.floatingButtonLift)

                if viewModel.showSuccessCheckmark {
                    SuccessCheckmarkView(isVisible: $viewModel.showSuccessCheckmark)
                }
            }
            .navigationTitle("Watering Routine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { viewModel.showingCalendar = true } label: {
                        IconCircle(icon: "calendar", size: 36, color: Color("AppAccent"))
                    }
                }
            }
            .gesture(
                DragGesture()
                    .onChanged { if $0.translation.height < 0 { viewModel.dragOffset = $0.translation.height } }
                    .onEnded { if $0.translation.height < -60 { withAnimation { viewModel.showingSummary = true } }; viewModel.dragOffset = 0 }
            )
            .sheet(isPresented: $showAddSheet) {
                HabitFormSheet(mode: .add) { viewModel.addHabit(title: $0.title, startDate: $0.createdAt, category: $0.category, frequency: $0.frequency, weeklyTarget: $0.weeklyTarget) }
            }
            .sheet(item: $viewModel.editingHabit) { habit in
                HabitFormSheet(mode: .edit(habit)) { viewModel.updateHabit($0) }
            }
            .sheet(isPresented: $viewModel.showingCalendar) { HabitCalendarView() }
            .onAppear { viewModel.configure(store: store) }
        }
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                FilterChip(title: "All", isSelected: viewModel.selectedCategory == nil) {
                    viewModel.selectedCategory = nil
                }
                ForEach(HabitCategory.allCases) { cat in
                    FilterChip(title: cat.rawValue, isSelected: viewModel.selectedCategory == cat) {
                        viewModel.selectedCategory = cat
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var weeklyChart: some View {
        AppCard(accent: Color("AppAccent")) {
            VStack(spacing: 10) {
                SectionHeader(title: "Weekly Summary")
                WeeklyStreakChart(counts: viewModel.weeklyCompletionCounts())
                    .frame(height: 100)
            }
        }
        .padding(.horizontal, 16)
    }
}

struct WeeklyStreakChart: View {
    let counts: [Int]
    private let labels = ["M", "T", "W", "T", "F", "S", "S"]

    var body: some View {
        Canvas { context, size in
            let maxCount = max(counts.max() ?? 1, 1)
            let barWidth = (size.width - 48) / 7
            let maxBarHeight = size.height - 24
            for (index, count) in counts.enumerated() {
                let barHeight = maxBarHeight * CGFloat(count) / CGFloat(maxCount)
                let x = 24 + CGFloat(index) * barWidth + barWidth * 0.15
                let y = size.height - 16 - barHeight
                let rect = CGRect(x: x, y: y, width: barWidth * 0.7, height: max(barHeight, 4))
                context.fill(Path(roundedRect: rect, cornerRadius: 4), with: .color(Color("AppAccent")))
            }
        }
        .overlay(alignment: .bottom) {
            HStack {
                ForEach(labels.indices, id: \.self) { i in
                    Text(labels[i])
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Color("AppTextSecondary"))
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 16)
            .offset(y: 12)
        }
    }
}

enum HabitFormMode {
    case add, edit(Habit)
    var title: String { self.isEdit ? "Edit Habit" : "New Habit" }
    private var isEdit: Bool { if case .edit = self { return true }; return false }
    func buildDraft() -> Habit {
        switch self { case .add: return Habit(title: ""); case .edit(let h): return h }
    }
}

struct HabitFormSheet: View {
    @Environment(\.dismiss) private var dismiss
    let mode: HabitFormMode
    let onSave: (Habit) -> Bool

    @State private var draft: Habit
    @State private var showError = false
    @State private var shakeField = false

    init(mode: HabitFormMode, onSave: @escaping (Habit) -> Bool) {
        self.mode = mode
        self.onSave = onSave
        _draft = State(initialValue: mode.buildDraft())
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("NAME")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color("AppTextSecondary"))
                        TextField("Habit name", text: $draft.title)
                            .shake($shakeField)
                            .foregroundStyle(Color("AppTextPrimary"))
                    .padding(14)
                    .insetFieldBackground()
                        if showError {
                            Text("Please enter a habit name.").font(.caption).foregroundStyle(Color("AppPrimary"))
                        }
                    }

                    AppCard {
                        VStack(spacing: 14) {
                            HStack {
                                Text("Category").foregroundStyle(Color("AppTextSecondary"))
                                Spacer()
                                Picker("Category", selection: $draft.category) {
                                    ForEach(HabitCategory.allCases) { Label($0.rawValue, systemImage: $0.iconName).tag($0) }
                                }
                                .tint(Color("AppPrimary"))
                            }
                            HStack {
                                Text("Frequency").foregroundStyle(Color("AppTextSecondary"))
                                Spacer()
                                Picker("Frequency", selection: $draft.frequency) {
                                    ForEach(HabitFrequency.allCases) { Text($0.rawValue).tag($0) }
                                }
                                .tint(Color("AppPrimary"))
                            }
                            if draft.frequency == .weekly {
                                Stepper("Weekly target: \(draft.weeklyTarget)", value: $draft.weeklyTarget, in: 1...7)
                                    .foregroundStyle(Color("AppTextPrimary"))
                            }
                        }
                    }

                    if case .add = mode {
                        AppCard {
                            DatePicker("Start Date", selection: $draft.createdAt, displayedComponents: .date)
                                .foregroundStyle(Color("AppTextPrimary"))
                        }
                    }
                }
                .padding(16)
            }
            .background(Color("AppBackground"))
            .navigationTitle(mode.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.foregroundStyle(Color("AppTextSecondary"))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if onSave(draft) { dismiss() }
                        else { HapticManager.warning(); showError = true; shakeField = true }
                    }
                    .foregroundStyle(Color("AppPrimary"))
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

struct HabitCalendarView: View {
    @EnvironmentObject private var store: AppDataStore
    @Environment(\.dismiss) private var dismiss

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)
    private let weekdayHeaders = ["S", "M", "T", "W", "T", "F", "S"]

    var body: some View {
        NavigationStack {
            ZStack {
                Color("AppBackground").ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 16) {
                        AppCard(accent: Color("AppAccent")) {
                            Text(currentMonthTitle)
                                .font(.headline)
                                .foregroundStyle(Color("AppTextPrimary"))
                                .frame(maxWidth: .infinity)
                        }

                        LazyVGrid(columns: columns, spacing: 6) {
                            ForEach(weekdayHeaders, id: \.self) { day in
                                Text(day)
                                    .font(.caption2.weight(.bold))
                                    .foregroundStyle(Color("AppTextSecondary"))
                            }
                            ForEach(DateHelpers.daysInMonth(), id: \.self) { date in
                                CalendarDayCell(date: date, completionLevel: completionLevel(for: date))
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 16)
                }
            }
            .navigationTitle("Monthly Calendar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }.foregroundStyle(Color("AppPrimary"))
                }
            }
        }
    }

    private var currentMonthTitle: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: Date())
    }

    private func completionLevel(for date: Date) -> Int {
        store.habits.filter { $0.daysCompleted.contains(Habit.dayKey(for: date)) }.count
    }
}

struct CalendarDayCell: View {
    let date: Date
    let completionLevel: Int

    var body: some View {
        let day = Calendar.current.component(.day, from: date)
        let isToday = DateHelpers.isToday(date)
        let intensity = min(1.0, Double(completionLevel) / 3.0)

        Text("\(day)")
            .font(.caption2.weight(isToday ? .bold : .regular))
            .frame(maxWidth: .infinity)
            .frame(height: 36)
            .foregroundStyle(isToday ? Color("AppBackground") : Color("AppTextPrimary"))
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(cellColor(intensity: intensity, isToday: isToday))
            )
    }

    private func cellColor(intensity: Double, isToday: Bool) -> Color {
        if isToday { return Color("AppPrimary") }
        if completionLevel == 0 { return Color("AppSurface") }
        return Color("AppAccent").opacity(0.2 + intensity * 0.8)
    }
}
