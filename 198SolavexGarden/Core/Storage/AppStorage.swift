import Foundation
import Combine

struct WeeklyReportData {
    let tasksCompleted: Int
    let focusMinutes: Int
    let habitCheckIns: Int
    let currentStreak: Int
    let dailyFocusBreakdown: [Int]
    let dailyTaskBreakdown: [Int]
}

final class AppDataStore: ObservableObject {
    static let shared = AppDataStore()

    private let defaults = UserDefaults.standard
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    private enum Keys {
        static let hasSeenOnboarding = "hasSeenOnboarding"
        static let totalSessionsCompleted = "totalSessionsCompleted"
        static let totalMinutesUsed = "totalMinutesUsed"
        static let streakDays = "streakDays"
        static let longestStreak = "longestStreak"
        static let lastActivityDate = "lastActivityDate"
        static let achievementsUnlocked = "achievementsUnlocked"
        static let tasks = "tasks"
        static let defaultCategory = "defaultCategory"
        static let tasksCompleted = "tasksCompleted"
        static let focusDurationSec = "focusDurationSec"
        static let breakDurationSec = "breakDurationSec"
        static let completedSessions = "completedSessions"
        static let currentSessionType = "currentSessionType"
        static let focusSessionsCompleted = "focusSessionsCompleted"
        static let totalFocusSeconds = "totalFocusSeconds"
        static let habits = "habits"
        static let streaks = "streaks"
        static let selectedDayIndex = "selectedDayIndex"
        static let habitCheckInDates = "habitCheckInDates"
        static let habitCheckInsCount = "habitCheckInsCount"
        static let hasConfiguredFocusCycle = "hasConfiguredFocusCycle"
        static let dailyFocusGoalMinutes = "dailyFocusGoalMinutes"
        static let dailyPlanTaskIDs = "dailyPlanTaskIDs"
        static let lastPlanningDate = "lastPlanningDate"
        static let lastReviewDate = "lastReviewDate"
        static let focusPresets = "focusPresets"
        static let dismissedHabitReminderDate = "dismissedHabitReminderDate"
        static let gardenRemindersEnabled = "gardenRemindersEnabled"
        static let gardenJournal = "gardenJournal"
        static let lastWiltLoggedDate = "lastWiltLoggedDate"
    }

    @Published var hasSeenOnboarding: Bool {
        didSet { defaults.set(hasSeenOnboarding, forKey: Keys.hasSeenOnboarding) }
    }

    @Published var totalSessionsCompleted: Int {
        didSet { defaults.set(totalSessionsCompleted, forKey: Keys.totalSessionsCompleted) }
    }

    @Published var totalMinutesUsed: Int {
        didSet { defaults.set(totalMinutesUsed, forKey: Keys.totalMinutesUsed) }
    }

    @Published var streakDays: Int {
        didSet { defaults.set(streakDays, forKey: Keys.streakDays) }
    }

    @Published var longestStreak: Int {
        didSet { defaults.set(longestStreak, forKey: Keys.longestStreak) }
    }

    @Published var lastActivityDate: Date? {
        didSet {
            if let date = lastActivityDate {
                defaults.set(date.timeIntervalSince1970, forKey: Keys.lastActivityDate)
            } else {
                defaults.removeObject(forKey: Keys.lastActivityDate)
            }
        }
    }

    @Published var achievementsUnlocked: [String: Date] {
        didSet { saveDictionary(achievementsUnlocked, forKey: Keys.achievementsUnlocked) }
    }

    @Published var tasks: [TaskItem] {
        didSet { save(tasks, forKey: Keys.tasks) }
    }

    @Published var defaultCategory: String {
        didSet { defaults.set(defaultCategory, forKey: Keys.defaultCategory) }
    }

    @Published var tasksCompleted: Int {
        didSet { defaults.set(tasksCompleted, forKey: Keys.tasksCompleted) }
    }

    @Published var focusDurationSec: Int {
        didSet { defaults.set(focusDurationSec, forKey: Keys.focusDurationSec) }
    }

    @Published var breakDurationSec: Int {
        didSet { defaults.set(breakDurationSec, forKey: Keys.breakDurationSec) }
    }

    @Published var completedSessions: [FocusSession] {
        didSet { save(completedSessions, forKey: Keys.completedSessions) }
    }

    @Published var currentSessionType: SessionType {
        didSet { defaults.set(currentSessionType.rawValue, forKey: Keys.currentSessionType) }
    }

    @Published var focusSessionsCompleted: Int {
        didSet { defaults.set(focusSessionsCompleted, forKey: Keys.focusSessionsCompleted) }
    }

    @Published var totalFocusSeconds: Int {
        didSet { defaults.set(totalFocusSeconds, forKey: Keys.totalFocusSeconds) }
    }

    @Published var habits: [Habit] {
        didSet { save(habits, forKey: Keys.habits) }
    }

    @Published var streaks: [String: Int] {
        didSet { saveDictionary(streaks, forKey: Keys.streaks) }
    }

    @Published var selectedDayIndex: Int {
        didSet { defaults.set(selectedDayIndex, forKey: Keys.selectedDayIndex) }
    }

    @Published var habitCheckInDates: [Date] {
        didSet { save(habitCheckInDates, forKey: Keys.habitCheckInDates) }
    }

    @Published var habitCheckInsCount: Int {
        didSet { defaults.set(habitCheckInsCount, forKey: Keys.habitCheckInsCount) }
    }

    @Published var hasConfiguredFocusCycle: Bool {
        didSet { defaults.set(hasConfiguredFocusCycle, forKey: Keys.hasConfiguredFocusCycle) }
    }

    @Published var dailyFocusGoalMinutes: Int {
        didSet { defaults.set(dailyFocusGoalMinutes, forKey: Keys.dailyFocusGoalMinutes) }
    }

    @Published var dailyPlanTaskIDs: [UUID] {
        didSet { saveUUIDArray(dailyPlanTaskIDs, forKey: Keys.dailyPlanTaskIDs) }
    }

    @Published var lastPlanningDate: Date? {
        didSet { saveOptionalDate(lastPlanningDate, forKey: Keys.lastPlanningDate) }
    }

    @Published var lastReviewDate: Date? {
        didSet { saveOptionalDate(lastReviewDate, forKey: Keys.lastReviewDate) }
    }

    @Published var focusPresets: [FocusPreset] {
        didSet { save(focusPresets, forKey: Keys.focusPresets) }
    }

    @Published var dismissedHabitReminderDate: Date? {
        didSet { saveOptionalDate(dismissedHabitReminderDate, forKey: Keys.dismissedHabitReminderDate) }
    }

    @Published var gardenRemindersEnabled: Bool {
        didSet {
            defaults.set(gardenRemindersEnabled, forKey: Keys.gardenRemindersEnabled)
            if gardenRemindersEnabled {
                GardenNotificationService.scheduleDailyWaterReminder()
            } else {
                GardenNotificationService.cancelAll()
            }
        }
    }

    @Published var gardenJournal: [GardenJournalEvent] {
        didSet { save(gardenJournal, forKey: Keys.gardenJournal) }
    }

    @Published var pendingGardenMessage: String?
    @Published var pendingAchievement: Achievement?

    private var achievementQueue: [Achievement] = []
    private var lastWiltLoggedDate: Date? {
        didSet { saveOptionalDate(lastWiltLoggedDate, forKey: Keys.lastWiltLoggedDate) }
    }

    static let taskCategories = ["Garden Bed", "Greenhouse", "Wellness", "Creative", "Other"]

    var gardenState: GardenState { GardenState.from(store: self) }

    var unlockedSpecies: [GardenSpecies] {
        Achievement.all.compactMap { achievement in
            guard isAchievementUnlocked(achievement.id) else { return nil }
            return GardenSpecies.species(forAchievementID: achievement.id)
        }
    }

    /// Days since last garden care. 0 if cared for today or never started.
    var missedCareDays: Int {
        guard let last = lastActivityDate else { return 0 }
        let lastDay = Calendar.current.startOfDay(for: last)
        let today = Calendar.current.startOfDay(for: Date())
        return max(0, Calendar.current.dateComponents([.day], from: lastDay, to: today).day ?? 0)
    }

    var hasSunlightToday: Bool { todayFocusMinutes > 0 }

    init() {
        hasSeenOnboarding = defaults.bool(forKey: Keys.hasSeenOnboarding)
        totalSessionsCompleted = defaults.integer(forKey: Keys.totalSessionsCompleted)
        totalMinutesUsed = defaults.integer(forKey: Keys.totalMinutesUsed)
        streakDays = defaults.integer(forKey: Keys.streakDays)
        longestStreak = defaults.integer(forKey: Keys.longestStreak)

        if defaults.object(forKey: Keys.lastActivityDate) != nil {
            lastActivityDate = Date(timeIntervalSince1970: defaults.double(forKey: Keys.lastActivityDate))
        } else {
            lastActivityDate = nil
        }

        achievementsUnlocked = Self.loadDateDictionary(forKey: Keys.achievementsUnlocked, decoder: decoder) ?? [:]
        tasks = Self.load([TaskItem].self, forKey: Keys.tasks, decoder: decoder) ?? []
        defaultCategory = defaults.string(forKey: Keys.defaultCategory) ?? "Garden Bed"
        tasksCompleted = defaults.integer(forKey: Keys.tasksCompleted)
        focusDurationSec = defaults.object(forKey: Keys.focusDurationSec) as? Int ?? 1500
        breakDurationSec = defaults.object(forKey: Keys.breakDurationSec) as? Int ?? 300
        completedSessions = Self.load([FocusSession].self, forKey: Keys.completedSessions, decoder: decoder) ?? []

        if let typeRaw = defaults.string(forKey: Keys.currentSessionType),
           let type = SessionType(rawValue: typeRaw) {
            currentSessionType = type
        } else {
            currentSessionType = .work
        }

        focusSessionsCompleted = defaults.integer(forKey: Keys.focusSessionsCompleted)
        totalFocusSeconds = defaults.integer(forKey: Keys.totalFocusSeconds)
        habits = Self.load([Habit].self, forKey: Keys.habits, decoder: decoder) ?? []
        streaks = Self.loadIntDictionary(forKey: Keys.streaks, decoder: decoder) ?? [:]
        selectedDayIndex = defaults.object(forKey: Keys.selectedDayIndex) as? Int ?? Calendar.current.component(.weekday, from: Date()) - 1
        habitCheckInDates = Self.load([Date].self, forKey: Keys.habitCheckInDates, decoder: decoder) ?? []
        habitCheckInsCount = defaults.integer(forKey: Keys.habitCheckInsCount)
        hasConfiguredFocusCycle = true
        dailyFocusGoalMinutes = defaults.object(forKey: Keys.dailyFocusGoalMinutes) as? Int ?? 60
        dailyPlanTaskIDs = Self.loadUUIDArray(forKey: Keys.dailyPlanTaskIDs) ?? []
        lastPlanningDate = Self.loadOptionalDate(forKey: Keys.lastPlanningDate)
        lastReviewDate = Self.loadOptionalDate(forKey: Keys.lastReviewDate)
        focusPresets = Self.load([FocusPreset].self, forKey: Keys.focusPresets, decoder: decoder) ?? FocusPreset.defaults
        dismissedHabitReminderDate = Self.loadOptionalDate(forKey: Keys.dismissedHabitReminderDate)
        gardenRemindersEnabled = defaults.bool(forKey: Keys.gardenRemindersEnabled)
        gardenJournal = Self.load([GardenJournalEvent].self, forKey: Keys.gardenJournal, decoder: decoder) ?? []
        lastWiltLoggedDate = Self.loadOptionalDate(forKey: Keys.lastWiltLoggedDate)
        pendingGardenMessage = nil

        evaluateGardenHealthOnLaunch()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleDataReset),
            name: .dataReset,
            object: nil
        )
    }

    // MARK: - Task Queries

    var overdueTasksCount: Int {
        tasks.filter { $0.isOverdue }.count
    }

    var todayTasksCount: Int {
        tasks.filter { $0.isDueToday }.count
    }

    var tomorrowTasksCount: Int {
        tasks.filter { $0.isDueTomorrow }.count
    }

    var dailyPlanTasks: [TaskItem] {
        dailyPlanTaskIDs.compactMap { id in tasks.first { $0.id == id } }
    }

    func filteredTasks(
        status: TaskFilter,
        dueFilter: TaskDueFilter,
        searchText: String,
        sort: TaskSortOption
    ) -> [TaskItem] {
        var result = tasks

        switch status {
        case .all: break
        case .incomplete: result = result.filter { !$0.isComplete }
        case .complete: result = result.filter(\.isComplete)
        }

        switch dueFilter {
        case .all: break
        case .today: result = result.filter { $0.isDueToday }
        case .tomorrow: result = result.filter { $0.isDueTomorrow }
        case .overdue: result = result.filter { $0.isOverdue }
        }

        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if !query.isEmpty {
            result = result.filter {
                $0.title.lowercased().contains(query)
                    || $0.notes.lowercased().contains(query)
                    || $0.category.lowercased().contains(query)
            }
        }

        switch sort {
        case .priority:
            result.sort { $0.priority.sortOrder < $1.priority.sortOrder }
        case .dueDate:
            result.sort { lhs, rhs in
                switch (lhs.dueDate, rhs.dueDate) {
                case let (l?, r?): return l < r
                case (nil, _?): return false
                case (_?, nil): return true
                default: return lhs.title < rhs.title
                }
            }
        case .category:
            result.sort { $0.category < $1.category }
        case .title:
            result.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }

        return result
    }

    // MARK: - Task Actions

    func addTask(_ task: TaskItem) {
        tasks.append(task)
        recordActivity()
        checkAchievements()
    }

    func addTaskFromTemplate(_ template: TaskTemplate) {
        let subtasks = template.subtaskTitles.map { SubTaskItem(title: $0) }
        let task = TaskItem(
            title: template.title,
            category: template.category,
            priority: template.priority,
            notes: template.notes,
            subtasks: subtasks
        )
        addTask(task)
    }

    func updateTask(_ task: TaskItem) {
        guard let index = tasks.firstIndex(where: { $0.id == task.id }) else { return }
        tasks[index] = task
        checkAchievements()
    }

    func deleteTask(id: UUID) {
        tasks.removeAll { $0.id == id }
        dailyPlanTaskIDs.removeAll { $0 == id }
    }

    func completeTask(id: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        guard !tasks[index].isComplete else { return }
        let task = tasks[index]
        tasks[index].isComplete = true
        tasksCompleted += 1
        handleRecurringTaskCompletion(task)
        appendGardenJournal(
            kind: .planted,
            title: "Seed planted",
            detail: "“\(task.title)” took root in your garden bed."
        )
        recordActivity()
        checkAchievements()
    }

    func toggleTaskComplete(id: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        let wasComplete = tasks[index].isComplete
        tasks[index].isComplete.toggle()
        if !wasComplete && tasks[index].isComplete {
            let task = tasks[index]
            tasksCompleted += 1
            handleRecurringTaskCompletion(task)
            appendGardenJournal(
                kind: .planted,
                title: "Seed planted",
                detail: "“\(task.title)” took root in your garden bed."
            )
            recordActivity()
        }
        checkAchievements()
    }

    func moveTaskToTomorrow(id: UUID) {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return }
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: DateHelpers.startOfDay()) ?? Date()
        tasks[index].dueDate = tomorrow
        tasks[index].isComplete = false
    }

    func setDailyPlan(taskIDs: [UUID]) {
        dailyPlanTaskIDs = Array(taskIDs.prefix(3))
        lastPlanningDate = DateHelpers.startOfDay()
        recordActivity()
    }

    private func handleRecurringTaskCompletion(_ task: TaskItem) {
        guard task.recurrence != .none,
              let nextDue = task.recurrence.nextDueDate(after: task.dueDate ?? Date()) else { return }
        var next = task
        next = TaskItem(
            id: UUID(),
            title: task.title,
            category: task.category,
            priority: task.priority,
            isComplete: false,
            dueDate: nextDue,
            notes: task.notes,
            subtasks: task.subtasks.map { SubTaskItem(title: $0.title) },
            recurrence: task.recurrence
        )
        tasks.append(next)
    }

    // MARK: - Focus Actions

    func completeFocusSession(duration: Int, type: SessionType, note: String = "") {
        let wasWilted = missedCareDays >= 2
        let session = FocusSession(duration: duration, sessionType: type, note: note)
        completedSessions.insert(session, at: 0)
        totalSessionsCompleted += 1
        if type == .work {
            focusSessionsCompleted += 1
            appendGardenJournal(
                kind: .sunlight,
                title: "Sunlight absorbed",
                detail: "\(duration / 60) minutes of sunlight warmed your garden."
            )
            if wasWilted {
                appendGardenJournal(
                    kind: .recovered,
                    title: "Garden recovering",
                    detail: "Sunlight returned after \(missedCareDays) days away. Keep watering after sun sessions."
                )
            }
        }
        totalFocusSeconds += duration
        totalMinutesUsed = totalFocusSeconds / 60
        recordActivity()
        checkAchievements()
    }

    func updateSessionNote(id: UUID, note: String) {
        guard let index = completedSessions.firstIndex(where: { $0.id == id }) else { return }
        completedSessions[index].note = note
    }

    func applyFocusPreset(_ preset: FocusPreset) {
        focusDurationSec = preset.workDurationSec
        breakDurationSec = preset.breakDurationSec
        hasConfiguredFocusCycle = true
    }

    var todayFocusMinutes: Int {
        let today = DateHelpers.startOfDay()
        return completedSessions
            .filter { $0.sessionType == .work && DateHelpers.isSameDay($0.timestamp, today) }
            .reduce(0) { $0 + $1.duration } / 60
    }

    var dailyFocusProgress: Double {
        guard dailyFocusGoalMinutes > 0 else { return 0 }
        return min(1.0, Double(todayFocusMinutes) / Double(dailyFocusGoalMinutes))
    }

    func focusMinutesByDay(lastDays: Int = 7) -> [Int] {
        let calendar = Calendar.current
        let today = DateHelpers.startOfDay()
        return (0..<lastDays).reversed().map { offset -> Int in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return 0 }
            return completedSessions
                .filter { $0.sessionType == .work && DateHelpers.isSameDay($0.timestamp, day) }
                .reduce(0) { $0 + $1.duration } / 60
        }
    }

    // MARK: - Habit Actions

    func addHabit(_ habit: Habit) {
        habits.append(habit)
        streaks[habit.id.uuidString] = 0
        recordActivity()
        checkAchievements()
    }

    func updateHabit(_ habit: Habit) {
        guard let index = habits.firstIndex(where: { $0.id == habit.id }) else { return }
        habits[index] = habit
    }

    func deleteHabit(id: UUID) {
        habits.removeAll { $0.id == id }
        streaks.removeValue(forKey: id.uuidString)
    }

    /// Watering only nourishes the garden if there was sunlight today.
    @discardableResult
    func toggleHabitCheckIn(habitID: UUID, date: Date = Date()) -> Bool {
        guard let index = habits.firstIndex(where: { $0.id == habitID }) else { return false }
        let key = Habit.dayKey(for: date)
        if habits[index].daysCompleted.contains(key) {
            habits[index].daysCompleted.removeAll { $0 == key }
            checkAchievements()
            return true
        }

        // RULE: habit watering without sunlight does not count
        guard hasSunlightToday else {
            pendingGardenMessage = "Complete a Sun Session first. Watering without sunlight cannot nourish your plants."
            appendGardenJournal(
                kind: .wateredBlocked,
                title: "Watering blocked",
                detail: "Tried to water “\(habits[index].title)” without sunlight today."
            )
            HapticManager.warning()
            return false
        }

        habits[index].daysCompleted.append(key)
        habitCheckInsCount += 1
        habitCheckInDates.append(date)
        updateHabitStreak(habitID: habitID)
        appendGardenJournal(
            kind: .watered,
            title: "Garden watered",
            detail: "“\(habits[index].title)” watered the beds after sunlight."
        )
        recordActivity()
        checkAchievements()
        return true
    }

    func uncheckedHabitsToday() -> [Habit] {
        habits.filter { habit in
            if habit.frequency == .daily {
                return !habit.isCompleted(on: Date())
            }
            return habit.completionsThisWeek() < habit.weeklyTarget && !habit.isCompleted(on: Date())
        }
    }

    var shouldShowHabitReminder: Bool {
        let unchecked = uncheckedHabitsToday()
        guard !unchecked.isEmpty else { return false }
        if let dismissed = dismissedHabitReminderDate,
           DateHelpers.isSameDay(dismissed, Date()) {
            return false
        }
        return true
    }

    func dismissHabitReminder() {
        dismissedHabitReminderDate = Date()
    }

    private func updateHabitStreak(habitID: UUID) {
        guard let index = habits.firstIndex(where: { $0.id == habitID }) else { return }
        let sortedDays = habits[index].daysCompleted.sorted()
        var streak = 0
        var checkDate = Calendar.current.startOfDay(for: Date())
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        while sortedDays.contains(formatter.string(from: checkDate)) {
            streak += 1
            guard let previous = Calendar.current.date(byAdding: .day, value: -1, to: checkDate) else { break }
            checkDate = previous
        }

        streaks[habitID.uuidString] = streak
    }

    func habitStreak(for habitID: UUID) -> Int {
        streaks[habitID.uuidString] ?? 0
    }

    // MARK: - Productivity Prompts

    var shouldShowDailyPlanning: Bool {
        guard DateHelpers.isMorning() else { return false }
        if let last = lastPlanningDate, DateHelpers.isSameDay(last, Date()) { return false }
        return true
    }

    var shouldShowEndOfDayReview: Bool {
        guard DateHelpers.isEvening() else { return false }
        if let last = lastReviewDate, DateHelpers.isSameDay(last, Date()) { return false }
        return true
    }

    func tasksCompletedToday() -> [TaskItem] {
        tasks.filter(\.isComplete)
    }

    func incompleteTasks() -> [TaskItem] {
        tasks.filter { !$0.isComplete }
    }

    func weeklyReport() -> WeeklyReportData {
        let calendar = Calendar.current
        let today = DateHelpers.startOfDay()
        var focusBreakdown: [Int] = []
        var taskBreakdown: [Int] = []
        var weekHabitCheckIns = 0

        for offset in (0..<7).reversed() {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            let focusMin = completedSessions
                .filter { $0.sessionType == .work && DateHelpers.isSameDay($0.timestamp, day) }
                .reduce(0) { $0 + $1.duration } / 60
            focusBreakdown.append(focusMin)

            let key = Habit.dayKey(for: day)
            let habitCount = habits.filter { $0.daysCompleted.contains(key) }.count
            taskBreakdown.append(habitCount)
            weekHabitCheckIns += habitCount
        }

        return WeeklyReportData(
            tasksCompleted: tasksCompleted,
            focusMinutes: totalFocusSeconds / 60,
            habitCheckIns: weekHabitCheckIns,
            currentStreak: streakDays,
            dailyFocusBreakdown: focusBreakdown,
            dailyTaskBreakdown: taskBreakdown
        )
    }

    // MARK: - Activity & Streaks

    func recordActivity() {
        let today = Calendar.current.startOfDay(for: Date())

        if let last = lastActivityDate {
            let lastDay = Calendar.current.startOfDay(for: last)
            let dayDiff = Calendar.current.dateComponents([.day], from: lastDay, to: today).day ?? 0

            if dayDiff == 0 {
                return
            } else if dayDiff == 1 {
                streakDays += 1
            } else {
                streakDays = 1
            }
        } else {
            streakDays = 1
        }

        lastActivityDate = today
        if streakDays > longestStreak {
            longestStreak = streakDays
        }
        checkAchievements()
    }

    // MARK: - Achievements

    func isAchievementUnlocked(_ id: String) -> Bool {
        achievementsUnlocked[id] != nil
    }

    func checkAchievements() {
        var newlyUnlocked: [Achievement] = []

        for achievement in Achievement.all {
            guard !isAchievementUnlocked(achievement.id) else { continue }
            if shouldUnlock(achievement) {
                achievementsUnlocked[achievement.id] = Date()
                newlyUnlocked.append(achievement)
                if let species = GardenSpecies.species(forAchievementID: achievement.id) {
                    appendGardenJournal(
                        kind: .speciesUnlocked,
                        title: "New species: \(species.name)",
                        detail: species.lore
                    )
                }
            }
        }

        for achievement in newlyUnlocked {
            enqueueAchievement(achievement)
        }
    }

    private func shouldUnlock(_ achievement: Achievement) -> Bool {
        switch achievement.id {
        case "first_task": return tasksCompleted >= 1
        case "focused_starter": return focusSessionsCompleted >= 1
        case "habit_initiator": return habitCheckInsCount >= 1
        case "task_tactician": return tasksCompleted >= 10
        case "power_user": return tasksCompleted >= 50
        case "three_day_streak": return longestStreak >= 3
        case "week_long_habit": return longestStreak >= 7
        case "time_invested": return totalFocusSeconds >= 3600
        default: return false
        }
    }

    private func enqueueAchievement(_ achievement: Achievement) {
        achievementQueue.append(achievement)
        showNextAchievementIfNeeded()
    }

    func showNextAchievementIfNeeded() {
        guard pendingAchievement == nil, let next = achievementQueue.first else { return }
        achievementQueue.removeFirst()
        pendingAchievement = next
        HapticManager.success()
        SoundManager.playSuccess()

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            guard let self else { return }
            self.pendingAchievement = nil
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.showNextAchievementIfNeeded()
            }
        }
    }

    // MARK: - Garden Journal

    func appendGardenJournal(kind: GardenJournalKind, title: String, detail: String) {
        let event = GardenJournalEvent(kind: kind, title: title, detail: detail)
        gardenJournal.insert(event, at: 0)
        if gardenJournal.count > 200 {
            gardenJournal = Array(gardenJournal.prefix(200))
        }
    }

    func dismissGardenMessage() {
        pendingGardenMessage = nil
    }

    private func evaluateGardenHealthOnLaunch() {
        let missed = missedCareDays
        guard missed >= 2 else { return }
        let today = DateHelpers.startOfDay()
        if let logged = lastWiltLoggedDate, DateHelpers.isSameDay(logged, today) { return }
        lastWiltLoggedDate = today
        appendGardenJournal(
            kind: .wilted,
            title: missed >= 4 ? "Deep wilt" : "Garden wilting",
            detail: "No care for \(missed) days. Return with a sun session, then water your habits."
        )
    }

    func seasonWelcomeIfNeeded() {
        let key = "seasonNote-\(GardenSeason.current.rawValue)-\(Calendar.current.component(.year, from: Date()))"
        if defaults.bool(forKey: key) { return }
        defaults.set(true, forKey: key)
        appendGardenJournal(
            kind: .seasonNote,
            title: "\(GardenSeason.current.title) has arrived",
            detail: "Your garden shifts with the season. Keep planting, warming, and watering."
        )
    }

    // MARK: - Reset

    func resetAllData() {
        let domain = Bundle.main.bundleIdentifier ?? ""
        defaults.removePersistentDomain(forName: domain)
        defaults.synchronize()
        reloadFromDefaults()
        NotificationCenter.default.post(name: .dataReset, object: nil)
    }

    @objc private func handleDataReset() {
        reloadFromDefaults()
    }

    private func reloadFromDefaults() {
        hasSeenOnboarding = defaults.bool(forKey: Keys.hasSeenOnboarding)
        totalSessionsCompleted = 0
        totalMinutesUsed = 0
        streakDays = 0
        longestStreak = 0
        lastActivityDate = nil
        achievementsUnlocked = [:]
        tasks = []
        defaultCategory = "Garden Bed"
        tasksCompleted = 0
        focusDurationSec = 1500
        breakDurationSec = 300
        completedSessions = []
        currentSessionType = .work
        focusSessionsCompleted = 0
        totalFocusSeconds = 0
        habits = []
        streaks = [:]
        selectedDayIndex = Calendar.current.component(.weekday, from: Date()) - 1
        habitCheckInDates = []
        habitCheckInsCount = 0
        hasConfiguredFocusCycle = true
        dailyFocusGoalMinutes = 60
        dailyPlanTaskIDs = []
        lastPlanningDate = nil
        lastReviewDate = nil
        focusPresets = FocusPreset.defaults
        dismissedHabitReminderDate = nil
        gardenRemindersEnabled = false
        GardenNotificationService.cancelAll()
        gardenJournal = []
        lastWiltLoggedDate = nil
        pendingGardenMessage = nil
        pendingAchievement = nil
        achievementQueue = []
    }

    // MARK: - Persistence Helpers

    private func save<T: Encodable>(_ value: T, forKey key: String) {
        if let data = try? encoder.encode(value) {
            defaults.set(data, forKey: key)
        }
    }

    private func saveDictionary(_ dict: [String: Date], forKey key: String) {
        let stringDict = dict.mapValues { $0.timeIntervalSince1970 }
        if let data = try? encoder.encode(stringDict) {
            defaults.set(data, forKey: key)
        }
    }

    private func saveDictionary(_ dict: [String: Int], forKey key: String) {
        if let data = try? encoder.encode(dict) {
            defaults.set(data, forKey: key)
        }
    }

    private func saveUUIDArray(_ ids: [UUID], forKey key: String) {
        let strings = ids.map(\.uuidString)
        if let data = try? encoder.encode(strings) {
            defaults.set(data, forKey: key)
        }
    }

    private func saveOptionalDate(_ date: Date?, forKey key: String) {
        if let date {
            defaults.set(date.timeIntervalSince1970, forKey: key)
        } else {
            defaults.removeObject(forKey: key)
        }
    }

    private static func load<T: Decodable>(_ type: T.Type, forKey key: String, decoder: JSONDecoder) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? decoder.decode(type, from: data)
    }

    private static func loadDateDictionary(forKey key: String, decoder: JSONDecoder) -> [String: Date]? {
        guard let data = UserDefaults.standard.data(forKey: key),
              let stringDict = try? decoder.decode([String: Double].self, from: data) else { return nil }
        return stringDict.mapValues { Date(timeIntervalSince1970: $0) }
    }

    private static func loadIntDictionary(forKey key: String, decoder: JSONDecoder) -> [String: Int]? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? decoder.decode([String: Int].self, from: data)
    }

    private static func loadUUIDArray(forKey key: String) -> [UUID]? {
        guard let data = UserDefaults.standard.data(forKey: key),
              let strings = try? JSONDecoder().decode([String].self, from: data) else { return nil }
        return strings.compactMap(UUID.init(uuidString:))
    }

    private static func loadOptionalDate(forKey key: String) -> Date? {
        guard UserDefaults.standard.object(forKey: key) != nil else { return nil }
        return Date(timeIntervalSince1970: UserDefaults.standard.double(forKey: key))
    }
}
