import AVFoundation
import AudioToolbox
import Combine
import Foundation
import SwiftUI
import UIKit
import UserNotifications

@MainActor
final class StudyTimerViewModel: ObservableObject {
    // MARK: - Published State
    @Published var mode: TimerMode = .focus
    @Published var isRunning: Bool = false
    @Published var remainingSeconds: Int = 25 * 60
    @Published var sessionTotalSeconds: Int = 25 * 60
    @Published var completedSessionsInCycle: Int = 0
    @Published var settings: AppSettings {
        didSet {
            saveSettings()
            if !isRunning && remainingSeconds == oldDurationForCurrentMode(previous: oldValue) {
                applyDuration(for: mode, resetRunning: false)
            }
        }
    }
    @Published var sessions: [StudySessionRecord] = []
    @Published var activeFocusElapsedSeconds: Int = 0
    @Published var isFocusFilterActive: Bool = false
    @Published var lastCompletionMessage: String?

    // MARK: - Private Properties
    private var timer: Timer?
    private var endDate: Date?
    private var currentSessionStartDate: Date?

    private let settingsKey = "porashuna_settings_v1"
    private let sessionsKey = "porashuna_sessions_v1"

    // MARK: - Init
    init() {
        if let data = UserDefaults.standard.data(forKey: settingsKey),
           let decoded = try? JSONDecoder().decode(AppSettings.self, from: data) {
            self.settings = decoded
        } else {
            self.settings = AppSettings()
        }

        if let data = UserDefaults.standard.data(forKey: sessionsKey),
           let decoded = try? JSONDecoder().decode([StudySessionRecord].self, from: data) {
            self.sessions = decoded
        }

        let initialDuration = durationSeconds(for: .focus, using: settings)
        self.remainingSeconds = initialDuration
        self.sessionTotalSeconds = initialDuration
        self.isFocusFilterActive = UserDefaults.standard.bool(forKey: FocusFilterBridge.isFocusModeActiveKey)

        observeFocusFilterChanges()
        configureAudioSession()
    }

    // MARK: - Computed Metrics
    var progress: Double {
        guard sessionTotalSeconds > 0 else { return 0 }
        return min(1.0, max(0.0, 1.0 - (Double(remainingSeconds) / Double(sessionTotalSeconds))))
    }

    var todayCompletedFocusSessions: [StudySessionRecord] {
        let calendar = Calendar.current
        return sessions.filter { $0.mode == .focus && calendar.isDateInToday($0.completedAt) }
    }

    var todaySessionsCount: Int {
        todayCompletedFocusSessions.count
    }

    /// Total study seconds today including the live in-progress focus session!
    var todayTotalStudySeconds: Int {
        let completed = todayCompletedFocusSessions.reduce(0) { $0 + $1.durationSeconds }
        let live = (mode == .focus) ? activeFocusElapsedSeconds : 0
        return completed + live
    }

    var allTimeSessionsCount: Int {
        sessions.filter { $0.mode == .focus }.count
    }

    var allTimeStudySeconds: Int {
        let completed = sessions.filter { $0.mode == .focus }.reduce(0) { $0 + $1.durationSeconds }
        let live = (mode == .focus) ? activeFocusElapsedSeconds : 0
        return completed + live
    }

    var currentCycleSlot: Int {
        let perCycle = max(1, settings.sessionsBeforeLongBreak)
        return completedSessionsInCycle % perCycle
    }

    var dailyGoalProgress: Double {
        guard settings.dailySessionGoal > 0 else { return 0 }
        return min(1.0, Double(todaySessionsCount) / Double(settings.dailySessionGoal))
    }

    var currentStreakDays: Int {
        let calendar = Calendar.current
        let focusDays = Set(sessions.filter { $0.mode == .focus }.map { calendar.startOfDay(for: $0.completedAt) })
        guard !focusDays.isEmpty else { return 0 }

        var streak = 0
        var checkDay = calendar.startOfDay(for: Date())
        if !focusDays.contains(checkDay),
           let yesterday = calendar.date(byAdding: .day, value: -1, to: checkDay),
           focusDays.contains(yesterday) {
            checkDay = yesterday
        }

        while focusDays.contains(checkDay) {
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: checkDay) else { break }
            checkDay = prev
        }
        return streak
    }

    var lastSevenDaysSummary: [DailyStudySummary] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"

        return (0..<7).reversed().compactMap { offset -> DailyStudySummary? in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let daySessions = sessions.filter {
                $0.mode == .focus && calendar.isDate($0.completedAt, inSameDayAs: day)
            }
            var totalSeconds = daySessions.reduce(0) { $0 + $1.durationSeconds }
            if offset == 0 && mode == .focus {
                totalSeconds += activeFocusElapsedSeconds
            }
            return DailyStudySummary(
                id: ISO8601DateFormatter().string(from: day),
                date: day,
                dayLabel: offset == 0 ? "Today" : formatter.string(from: day),
                totalSeconds: totalSeconds,
                sessionsCount: daySessions.count
            )
        }
    }

    var subjectBreakdown: [SubjectStudySummary] {
        var grouped: [String: (seconds: Int, count: Int)] = [:]
        for session in sessions where session.mode == .focus {
            let key = session.subjectTag.trimmingCharacters(in: .whitespacesAndNewlines)
            let name = key.isEmpty ? "General Study" : key
            let current = grouped[name] ?? (0, 0)
            grouped[name] = (current.seconds + session.durationSeconds, current.count + 1)
        }
        return grouped
            .map { SubjectStudySummary(id: $0.key, subject: $0.key, totalSeconds: $0.value.seconds, sessionsCount: $0.value.count) }
            .sorted { $0.totalSeconds > $1.totalSeconds }
    }

    // MARK: - Controls
    func toggleStartPause() {
        if isRunning {
            pause()
        } else {
            start()
        }
    }

    func start() {
        guard !isRunning else { return }
        if remainingSeconds <= 0 {
            applyDuration(for: mode, resetRunning: false)
        }

        isRunning = true
        lastCompletionMessage = nil
        if currentSessionStartDate == nil {
            currentSessionStartDate = Date()
        }
        endDate = Date().addingTimeInterval(TimeInterval(remainingSeconds))

        startTickTimer()
        scheduleCompletionNotification(in: remainingSeconds)
        triggerHaptic(.light)
    }

    func pause() {
        guard isRunning else { return }
        syncRemainingTime()
        isRunning = false
        endDate = nil
        timer?.invalidate()
        timer = nil
        cancelCompletionNotification()
        triggerHaptic(.light)
    }

    func resetCurrentSession() {
        pause()
        currentSessionStartDate = nil
        activeFocusElapsedSeconds = 0
        applyDuration(for: mode, resetRunning: false)
        triggerHaptic(.medium)
    }

    func switchMode(_ newMode: TimerMode, autoStart: Bool = false) {
        pause()
        if mode == .focus && activeFocusElapsedSeconds >= 60 {
            // Keep partial focus progress recorded if switching away after at least 1 minute
            let record = StudySessionRecord(
                startedAt: currentSessionStartDate ?? Date().addingTimeInterval(-Double(activeFocusElapsedSeconds)),
                completedAt: Date(),
                durationSeconds: activeFocusElapsedSeconds,
                mode: .focus,
                subjectTag: settings.currentSubjectTag
            )
            sessions.insert(record, at: 0)
            saveSessions()
        }

        mode = newMode
        currentSessionStartDate = nil
        activeFocusElapsedSeconds = 0
        applyDuration(for: newMode, resetRunning: false)

        if autoStart {
            start()
        }
    }

    func skipToNextMode() {
        if mode == .focus {
            let perCycle = max(1, settings.sessionsBeforeLongBreak)
            let nextIsLong = ((completedSessionsInCycle + 1) % perCycle == 0)
            switchMode(nextIsLong ? .longBreak : .shortBreak, autoStart: false)
        } else {
            switchMode(.focus, autoStart: false)
        }
    }

    func applyPreset(_ preset: StudyPreset) {
        settings.focusMinutes = preset.focusMinutes
        settings.shortBreakMinutes = preset.shortBreakMinutes
        settings.longBreakMinutes = preset.longBreakMinutes
        settings.sessionsBeforeLongBreak = preset.sessionsBeforeLong
        pause()
        activeFocusElapsedSeconds = 0
        applyDuration(for: mode, resetRunning: false)
        triggerHaptic(.light)
    }

    func clearAllHistory() {
        sessions.removeAll()
        completedSessionsInCycle = 0
        saveSessions()
    }

    func handleSceneDidBecomeActive() {
        if isRunning {
            syncRemainingTime()
        }
    }

    func requestNotificationPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
    }

    // MARK: - Private Timer Loop
    private func startTickTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.syncRemainingTime()
            }
        }
        if let timer = timer {
            RunLoop.main.add(timer, forMode: .common)
        }
    }

    private func syncRemainingTime() {
        guard isRunning, let endDate = endDate else { return }

        let now = Date()
        let newRemaining = max(0, Int(ceil(endDate.timeIntervalSince(now))))

        if mode == .focus {
            let elapsed = max(0, sessionTotalSeconds - newRemaining)
            activeFocusElapsedSeconds = elapsed
        }

        if newRemaining != remainingSeconds {
            remainingSeconds = newRemaining
        }

        if newRemaining == 0 {
            completeCurrentSession()
        }
    }

    private func completeCurrentSession() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        endDate = nil
        cancelCompletionNotification()

        let finishedMode = mode
        let startedAt = currentSessionStartDate ?? Date().addingTimeInterval(-Double(sessionTotalSeconds))

        if finishedMode == .focus {
            let record = StudySessionRecord(
                startedAt: startedAt,
                completedAt: Date(),
                durationSeconds: sessionTotalSeconds,
                mode: .focus,
                subjectTag: settings.currentSubjectTag
            )
            sessions.insert(record, at: 0)
            saveSessions()
            completedSessionsInCycle += 1
            lastCompletionMessage = "Session complete! +\(DurationFormatter.humanReadable(from: sessionTotalSeconds, includeSeconds: false)) studied."
        } else {
            lastCompletionMessage = "Break finished! Ready for your next study session."
        }

        activeFocusElapsedSeconds = 0
        currentSessionStartDate = nil
        playCompletionAlert()

        // Transition to next mode
        if finishedMode == .focus {
            let perCycle = max(1, settings.sessionsBeforeLongBreak)
            let nextMode: TimerMode = (completedSessionsInCycle % perCycle == 0) ? .longBreak : .shortBreak
            mode = nextMode
            applyDuration(for: nextMode, resetRunning: false)
            if settings.autoStartBreak {
                start()
            }
        } else {
            mode = .focus
            applyDuration(for: .focus, resetRunning: false)
            if settings.autoStartNextFocus {
                start()
            }
        }
    }

    private func applyDuration(for timerMode: TimerMode, resetRunning: Bool) {
        if resetRunning {
            pause()
        }
        let duration = durationSeconds(for: timerMode, using: settings)
        sessionTotalSeconds = duration
        remainingSeconds = duration
    }

    private func durationSeconds(for timerMode: TimerMode, using config: AppSettings) -> Int {
        switch timerMode {
        case .focus: return max(1, config.focusMinutes) * 60
        case .shortBreak: return max(1, config.shortBreakMinutes) * 60
        case .longBreak: return max(1, config.longBreakMinutes) * 60
        }
    }

    private func oldDurationForCurrentMode(previous: AppSettings) -> Int {
        durationSeconds(for: mode, using: previous)
    }

    // MARK: - Audio, Haptics & Local Notification
    private func configureAudioSession() {
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
    }

    private func playCompletionAlert() {
        if settings.hapticsEnabled {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
        if settings.playCompletionSound {
            try? AVAudioSession.sharedInstance().setActive(true)
            AudioServicesPlaySystemSound(1005) // Crisp built-in iOS alert chime
        }
    }

    private func triggerHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        guard settings.hapticsEnabled else { return }
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }

    private func scheduleCompletionNotification(in seconds: Int) {
        cancelCompletionNotification()
        guard seconds > 0 else { return }
        let content = UNMutableNotificationContent()
        content.title = mode == .focus ? "Pomodoro Session Complete!" : "Break Is Over"
        content.body = mode == .focus
            ? "Great job studying! Time for a short break."
            : "Jump back into focus mode."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: TimeInterval(seconds), repeats: false)
        let request = UNNotificationRequest(identifier: "pomodoro_completion", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func cancelCompletionNotification() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["pomodoro_completion"])
    }

    // MARK: - Persistence & Focus Filter Bridge
    private func saveSettings() {
        if let encoded = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(encoded, forKey: settingsKey)
        }
    }

    private func saveSessions() {
        if let encoded = try? JSONEncoder().encode(sessions) {
            UserDefaults.standard.set(encoded, forKey: sessionsKey)
        }
    }

    private func observeFocusFilterChanges() {
        NotificationCenter.default.addObserver(forName: .studyFocusFilterChanged, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in
                guard let self = self else { return }
                let defaults = UserDefaults.standard
                self.isFocusFilterActive = defaults.bool(forKey: FocusFilterBridge.isFocusModeActiveKey)
                if let tag = defaults.string(forKey: FocusFilterBridge.subjectTagKey), !tag.isEmpty {
                    self.settings.currentSubjectTag = tag
                }
                if defaults.bool(forKey: FocusFilterBridge.forceKeepAwakeKey) {
                    self.settings.screenAwakeMode = .alwaysWhenOpen
                }
                if defaults.bool(forKey: FocusFilterBridge.autoStartRequestedKey) && !self.isRunning && self.mode == .focus {
                    self.start()
                }
            }
        }
    }
}
