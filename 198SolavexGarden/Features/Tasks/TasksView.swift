import SwiftUI

struct TasksView: View {
    @EnvironmentObject private var store: AppDataStore
    @StateObject private var viewModel = TasksViewModel()
    @State private var showAddSheet = false

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottomTrailing) {
                BackgroundPatternView()

                ScrollView {
                    VStack(spacing: 16) {
                        AppCard(accent: Color("AppPrimary")) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Planting Bed")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(Color("AppTextPrimary"))
                                Text("Seeds are intentions you plant. Completing one fills a garden plot — this is not a classic todo list.")
                                    .font(.caption)
                                    .foregroundStyle(Color("AppTextSecondary"))
                                HStack(spacing: 8) {
                                    TagPill(text: "\(store.tasksCompleted) planted", icon: "leaf.fill", style: .primary)
                                    TagPill(text: "\(store.incompleteTasks().count) waiting", icon: "circle.dashed", style: .accent)
                                }
                            }
                        }
                        .padding(.horizontal, 16)

                        GardenArtBanner(
                            imageName: GardenArt.planting,
                            height: 120,
                            title: "Plant a Seed",
                            subtitle: "Each planted intention grows a plot"
                        )
                        .padding(.horizontal, 16)

                        if !store.dailyPlanTasks.isEmpty {
                            dailyPlanCard
                        }

                        StyledSearchBar(text: $viewModel.searchText, placeholder: "Search seeds...")
                            .padding(.horizontal, 16)

                        statusSegment

                        if viewModel.filteredTasks.isEmpty {
                            EmptyStateView(
                                icon: "leaf",
                                title: "Empty planting bed",
                                subtitle: "Add a seed to plant. When you plant it, a plot appears in your living garden.",
                                buttonTitle: "Plant Seed"
                            ) { showAddSheet = true }
                        } else {
                            LazyVStack(spacing: 10) {
                                ForEach(viewModel.filteredTasks) { task in
                                    TaskCell(
                                        task: task,
                                        isPulsing: viewModel.pulsingTaskID == task.id,
                                        onComplete: task.isComplete ? nil : { viewModel.completeTask(task) },
                                        onTap: { viewModel.editingTask = task }
                                    )
                                    .contextMenu {
                                        if !task.isComplete {
                                            Button { viewModel.completeTask(task) } label: {
                                                Label("Plant", systemImage: "leaf.fill")
                                            }
                                        }
                                        Button { viewModel.editingTask = task } label: {
                                            Label("Edit", systemImage: "pencil")
                                        }
                                        Button(role: .destructive) { viewModel.deleteTask(task) } label: {
                                            Label("Remove", systemImage: "trash")
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                    .tabBarScrollPadding()
                    .padding(.top, 8)
                }

                if viewModel.showSuccessCheckmark {
                    SuccessCheckmarkView(isVisible: $viewModel.showSuccessCheckmark)
                }

                FloatingAddButton { showAddSheet = true }
                    .padding(.trailing, 20)
                    .padding(.bottom, TabBarMetrics.floatingButtonLift)
            }
            .navigationTitle("Planting")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color("AppBackground"), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Menu {
                        Picker("Sort", selection: $viewModel.sortOption) {
                            ForEach(TaskSortOption.allCases) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                    } label: {
                        IconCircle(icon: "arrow.up.arrow.down", size: 36, color: Color("AppPrimary"))
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { viewModel.showingTemplates = true } label: {
                        IconCircle(icon: "doc.on.doc", size: 36, color: Color("AppAccent"))
                    }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                TaskFormSheet(mode: .add) { task in
                    viewModel.addTask(
                        title: task.title, category: task.category, priority: task.priority,
                        dueDate: task.dueDate, notes: task.notes, subtasks: task.subtasks,
                        recurrence: task.recurrence
                    )
                }
            }
            .sheet(item: $viewModel.editingTask) { task in
                TaskFormSheet(mode: .edit(task)) { viewModel.updateTask($0) }
            }
            .sheet(isPresented: $viewModel.showingTemplates) {
                TaskTemplatesSheet { viewModel.addFromTemplate($0) }
            }
            .onAppear { viewModel.configure(store: store) }
        }
    }

    private var dailyPlanCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Today's Planting", action: nil, onAction: nil)
            ForEach(Array(store.dailyPlanTasks.enumerated()), id: \.element.id) { index, task in
                HStack(spacing: 10) {
                    Text("\(index + 1)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color("AppBackground"))
                        .frame(width: 22, height: 22)
                        .background(Circle().fill(Color("AppPrimary")))
                    Text(task.title)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Color("AppTextPrimary"))
                        .lineLimit(1)
                }
            }
        }
        .padding(14)
        .background(
            ZStack {
                ElevatedSurface(cornerRadius: 16)
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color("AppPrimary").opacity(0.1), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .shadow(color: Color("AppPrimary").opacity(0.18), radius: 6, y: 3)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color("AppPrimary").opacity(0.25), lineWidth: 1)
        )
        .padding(.horizontal, 16)
    }

    private var dueFilterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TaskDueFilter.allCases) { filter in
                    FilterChip(
                        title: filter.rawValue,
                        count: countFor(filter),
                        isSelected: viewModel.dueFilter == filter
                    ) { viewModel.dueFilter = filter }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private var statusSegment: some View {
        CustomSegmentedControl(
            options: TaskFilter.allCases.map(\.rawValue),
            selection: Binding(
                get: { TaskFilter.allCases.firstIndex(of: viewModel.filter) ?? 0 },
                set: { viewModel.filter = TaskFilter.allCases[$0] }
            )
        )
        .padding(.horizontal, 16)
    }

    private func countFor(_ filter: TaskDueFilter) -> Int? {
        switch filter {
        case .all: return nil
        case .today: return viewModel.todayCount
        case .tomorrow: return viewModel.tomorrowCount
        case .overdue: return viewModel.overdueCount
        }
    }
}

enum TaskFormMode {
    case add, edit(TaskItem)

    var title: String {
        switch self {
        case .add: return "New Seed"
        case .edit: return "Edit Seed"
        }
    }

    func buildDraft() -> TaskItem {
        switch self {
        case .add: return TaskItem(title: "", category: "Garden Bed")
        case .edit(let task): return task
        }
    }
}

struct TaskFormSheet: View {
    @Environment(\.dismiss) private var dismiss
    let mode: TaskFormMode
    let onSave: (TaskItem) -> Bool

    @State private var draft: TaskItem
    @State private var hasDueDate: Bool
    @State private var newSubtaskTitle = ""
    @State private var showError = false
    @State private var shakeField = false

    init(mode: TaskFormMode, onSave: @escaping (TaskItem) -> Bool) {
        self.mode = mode
        self.onSave = onSave
        let initial = mode.buildDraft()
        _draft = State(initialValue: initial)
        _hasDueDate = State(initialValue: initial.dueDate != nil)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    formSection(title: "Title") {
                        TextField("Seed title", text: $draft.title)
                            .shake($shakeField)
                            .foregroundStyle(Color("AppTextPrimary"))
                        if showError {
                            Text("Please enter a task title.").font(.caption).foregroundStyle(Color("AppPrimary"))
                        }
                    }

                    formSection(title: "Details") {
                        pickerRow("Category", selection: $draft.category, options: AppDataStore.taskCategories)
                        pickerRow("Priority", selection: Binding(
                            get: { draft.priority.rawValue },
                            set: { draft.priority = TaskPriority(rawValue: $0) ?? .medium }
                        ), options: TaskPriority.allCases.map(\.rawValue))
                        pickerRow("Recurrence", selection: Binding(
                            get: { draft.recurrence.rawValue },
                            set: { draft.recurrence = RecurrencePattern(rawValue: $0) ?? .none }
                        ), options: RecurrencePattern.allCases.map(\.rawValue))
                    }

                    formSection(title: "Due Date") {
                        Toggle("Set due date", isOn: $hasDueDate)
                            .tint(Color("AppPrimary"))
                        if hasDueDate {
                            DatePicker("Due", selection: Binding(
                                get: { draft.dueDate ?? Date() },
                                set: { draft.dueDate = $0 }
                            ), displayedComponents: .date)
                        }
                    }

                    formSection(title: "Notes") {
                        TextField("Add a description...", text: $draft.notes, axis: .vertical)
                            .lineLimit(3...6)
                            .foregroundStyle(Color("AppTextPrimary"))
                    }

                    formSection(title: "Subtasks") {
                        ForEach(draft.subtasks) { sub in
                            HStack {
                                Button {
                                    if let idx = draft.subtasks.firstIndex(where: { $0.id == sub.id }) {
                                        draft.subtasks[idx].isComplete.toggle()
                                        HapticManager.lightTap()
                                    }
                                } label: {
                                    Image(systemName: sub.isComplete ? "checkmark.square.fill" : "square")
                                        .foregroundStyle(sub.isComplete ? Color("AppPrimary") : Color("AppTextSecondary"))
                                }
                                Text(sub.title)
                                    .foregroundStyle(Color("AppTextPrimary"))
                                    .strikethrough(sub.isComplete)
                            }
                        }
                        HStack {
                            TextField("New subtask", text: $newSubtaskTitle)
                                .foregroundStyle(Color("AppTextPrimary"))
                            Button("Add") { addSubtask() }
                                .foregroundStyle(Color("AppPrimary"))
                                .disabled(newSubtaskTitle.trimmingCharacters(in: .whitespaces).isEmpty)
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
                    Button("Save") { save() }.foregroundStyle(Color("AppPrimary"))
                }
            }
        }
        .presentationDetents([.large])
    }

    @ViewBuilder
    private func formSection(title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color("AppTextSecondary"))
                .textCase(.uppercase)
            VStack(spacing: 12) { content() }
                .padding(14)
                .insetFieldBackground()
        }
    }

    private func pickerRow(_ label: String, selection: Binding<String>, options: [String]) -> some View {
        HStack {
            Text(label).foregroundStyle(Color("AppTextSecondary"))
            Spacer()
            Picker(label, selection: selection) {
                ForEach(options, id: \.self) { Text($0).tag($0) }
            }
            .tint(Color("AppPrimary"))
        }
    }

    private func addSubtask() {
        let trimmed = newSubtaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        draft.subtasks.append(SubTaskItem(title: trimmed))
        newSubtaskTitle = ""
        HapticManager.lightTap()
    }

    private func save() {
        var toSave = draft
        if !hasDueDate { toSave.dueDate = nil }
        if onSave(toSave) { dismiss() }
        else { HapticManager.warning(); showError = true; shakeField = true }
    }
}

struct TaskTemplatesSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSelect: (TaskTemplate) -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(TaskTemplate.all) { template in
                        Button {
                            onSelect(template)
                            dismiss()
                        } label: {
                            TemplateCell(template: template)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(16)
            }
            .background(Color("AppBackground"))
            .navigationTitle("Garden Templates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }.foregroundStyle(Color("AppPrimary"))
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
