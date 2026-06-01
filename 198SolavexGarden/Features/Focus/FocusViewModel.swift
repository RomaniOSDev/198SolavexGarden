import SwiftUI
import Combine

@MainActor
final class FocusViewModel: ObservableObject {
    @Published var sessionType: SessionType = .work
    @Published var isRunning = false
    @Published var isPaused = false
    @Published var elapsedSeconds = 0
    @Published var showingSettings = false
    @Published var showingHistory = false
    @Published var showingStatistics = false
    @Published var completionAnimation = false
    @Published var showSuccessCheckmark = false
    @Published var showBreakPrompt = false
    @Published var showSessionNoteSheet = false
    @Published var pendingSessionNote = ""
    @Published var lastCompletedDuration = 0
    @Published var lastCompletedType: SessionType = .work

    private var store: AppDataStore?
    private var timerCancellable: AnyCancellable?

    func configure(store: AppDataStore) {
        self.store = store
        sessionType = store.currentSessionType
    }

    var totalDuration: Int {
        guard let store else { return 1500 }
        return sessionType == .work ? store.focusDurationSec : store.breakDurationSec
    }

    var remainingSeconds: Int { max(0, totalDuration - elapsedSeconds) }

    var progress: Double {
        guard totalDuration > 0 else { return 0 }
        return min(1.0, Double(elapsedSeconds) / Double(totalDuration))
    }

    var hasStarted: Bool { isRunning || isPaused || elapsedSeconds > 0 }

    var formattedElapsed: String { formatTime(elapsedSeconds) }
    var formattedRemaining: String { formatTime(remainingSeconds) }

    var dailyGoalProgress: Double { store?.dailyFocusProgress ?? 0 }
    var todayFocusMinutes: Int { store?.todayFocusMinutes ?? 0 }
    var dailyGoalMinutes: Int { store?.dailyFocusGoalMinutes ?? 60 }

    var canStartSession: Bool { true }

    func startSession(type: SessionType) {
        guard !isRunning else { return }
        stopTimer()
        sessionType = type
        store?.currentSessionType = type
        elapsedSeconds = 0
        isRunning = true
        isPaused = false
        showBreakPrompt = false
        HapticManager.mediumTap()
        startTimer()
    }

    func startBreakFromPrompt() {
        showBreakPrompt = false
        elapsedSeconds = 0
        isPaused = false
        startSession(type: .breakTime)
    }

    func dismissBreakPrompt() {
        showBreakPrompt = false
    }

    func togglePause() {
        if isRunning {
            isRunning = false
            isPaused = true
            stopTimer()
        } else if isPaused {
            isRunning = true
            isPaused = false
            startTimer()
        }
        HapticManager.lightTap()
    }

    func stopSession() {
        isRunning = false
        isPaused = false
        elapsedSeconds = 0
        showBreakPrompt = false
        stopTimer()
    }

    func handleScenePhase(_ phase: ScenePhase) {
        if phase != .active, isRunning {
            isRunning = false
            isPaused = true
            stopTimer()
        }
    }

    func resumeIfPaused() {
        if isPaused && elapsedSeconds < totalDuration && !isRunning {
            isRunning = true
            isPaused = false
            startTimer()
        }
    }

    private func startTimer() {
        stopTimer()
        timerCancellable = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tick()
            }
    }

    private func stopTimer() {
        timerCancellable?.cancel()
        timerCancellable = nil
    }

    private func tick() {
        guard isRunning else { return }
        elapsedSeconds += 1
        if elapsedSeconds >= totalDuration {
            completeSession()
        }
    }

    private func completeSession() {
        stopTimer()
        isRunning = false
        isPaused = false

        let duration = totalDuration
        let type = sessionType
        lastCompletedDuration = duration
        lastCompletedType = type

        if type == .work {
            showSessionNoteSheet = true
        } else {
            store?.completeFocusSession(duration: duration, type: type)
        }

        HapticManager.mediumTap()
        SoundManager.playTick()
        completionAnimation = true
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { showSuccessCheckmark = true }
        HapticManager.success()
        SoundManager.playSuccess()

        if type == .work { showBreakPrompt = true }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            withAnimation { self?.showSuccessCheckmark = false }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.completionAnimation = false
            self?.elapsedSeconds = 0
        }
    }

    func saveSessionNote() {
        store?.completeFocusSession(
            duration: lastCompletedDuration,
            type: lastCompletedType,
            note: pendingSessionNote.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        pendingSessionNote = ""
        showSessionNoteSheet = false
        HapticManager.mediumTap()
        SoundManager.playSuccess()
    }

    func skipSessionNote() {
        store?.completeFocusSession(duration: lastCompletedDuration, type: lastCompletedType)
        pendingSessionNote = ""
        showSessionNoteSheet = false
    }

    func updateWorkDuration(_ seconds: Int) { store?.focusDurationSec = seconds }
    func updateBreakDuration(_ seconds: Int) { store?.breakDurationSec = seconds }
    func updateDailyGoal(_ minutes: Int) { store?.dailyFocusGoalMinutes = minutes }

    func markConfigured() { store?.hasConfiguredFocusCycle = true }

    func applyPreset(_ preset: FocusPreset) {
        store?.applyFocusPreset(preset)
    }

    private func formatTime(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}
