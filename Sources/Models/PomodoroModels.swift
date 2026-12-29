import Foundation
import SwiftUI

// MARK: - Timer Mode

enum TimerMode: String, CaseIterable, Identifiable, Codable {
    case focus
    case shortBreak
    case longBreak

    var id: String { rawValue }

    var title: String {
        switch self {
        case .focus: return "Study Focus"
        case .shortBreak: return "Short Break"
        case .longBreak: return "Long Break"
        }
    }

    var shortTitle: String {
        switch self {
        case .focus: return "Focus"
        case .shortBreak: return "Short"
        case .longBreak: return "Long"
        }
    }

    var accentColor: Color {
        switch self {
        case .focus: return Color(red: 0.90, green: 0.30, blue: 0.24)     // Warm Tomato Red
        case .shortBreak: return Color(red: 0.18, green: 0.65, blue: 0.45) // Calm Sage Green
        case .longBreak: return Color(red: 0.25, green: 0.48, blue: 0.85)  // Deep Focus Blue
        }
    }

    var systemImage: String {
        switch self {
        case .focus: return "flame.fill"
        case .shortBreak: return "cup.and.saucer.fill"
        case .longBreak: return "moon.stars.fill"
        }
    }
}

// MARK: - Pomodoro Graphic Themes

enum PomodoroGraphicStyle: String, CaseIterable, Identifiable, Codable {
    case tomato
    case sprout
    case hourglass
    case candle
    case orbit

    var id: String { rawValue }

    var title: String {
        switch self {
        case .tomato: return "Tomato"
        case .sprout: return "Plant"
        case .hourglass: return "Hourglass"
        case .candle: return "Candle"
        case .orbit: return "Orbit"
        }
    }

    var icon: String {
        switch self {
        case .tomato: return "circle.inset.filled"
        case .sprout: return "leaf.fill"
        case .hourglass: return "hourglass"
        case .candle: return "flame.fill"
        case .orbit: return "sparkles"
        }
    }
}

// MARK: - Screen Awake Mode

enum ScreenAwakeMode: String, CaseIterable, Identifiable, Codable {
    case alwaysWhenOpen
    case onlyDuringTimer
    case off

    var id: String { rawValue }

    var title: String {
        switch self {
        case .alwaysWhenOpen: return "Always On (App Open)"
        case .onlyDuringTimer: return "While Timer Runs"
        case .off: return "Off"
        }
    }

    var subtitle: String {
        switch self {
        case .alwaysWhenOpen: return "Screen stays awake anytime this app is visible."
        case .onlyDuringTimer: return "Screen stays awake only while a session is active."
        case .off: return "Follows your iPhone Auto-Lock setting."
        }
    }
}

// MARK: - Study Preset

struct StudyPreset: Identifiable {
    let id = UUID()
    let name: String
    let focusMinutes: Int
    let shortBreakMinutes: Int
    let longBreakMinutes: Int
    let sessionsBeforeLong: Int

    static let defaults: [StudyPreset] = [
        StudyPreset(name: "Classic 25/5", focusMinutes: 25, shortBreakMinutes: 5, longBreakMinutes: 15, sessionsBeforeLong: 4),
        StudyPreset(name: "Deep Study 50/10", focusMinutes: 50, shortBreakMinutes: 10, longBreakMinutes: 20, sessionsBeforeLong: 3),
        StudyPreset(name: "Quick 15/3", focusMinutes: 15, shortBreakMinutes: 3, longBreakMinutes: 10, sessionsBeforeLong: 4),
        StudyPreset(name: "Marathon 90/20", focusMinutes: 90, shortBreakMinutes: 20, longBreakMinutes: 30, sessionsBeforeLong: 2)
    ]
}

// MARK: - Persisted Models

struct StudySessionRecord: Identifiable, Codable {
    let id: UUID
    let startedAt: Date
    let completedAt: Date
    let durationSeconds: Int
    let mode: TimerMode
    let subjectTag: String

    init(
        id: UUID = UUID(),
        startedAt: Date,
        completedAt: Date = Date(),
        durationSeconds: Int,
        mode: TimerMode = .focus,
        subjectTag: String = "General Study"
    ) {
        self.id = id
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.durationSeconds = durationSeconds
        self.mode = mode
        self.subjectTag = subjectTag
    }
}

struct AppSettings: Codable {
    var focusMinutes: Int = 25
    var shortBreakMinutes: Int = 5
    var longBreakMinutes: Int = 15
    var sessionsBeforeLongBreak: Int = 4
    var dailySessionGoal: Int = 6
    var selectedGraphic: PomodoroGraphicStyle = .tomato
    var screenAwakeMode: ScreenAwakeMode = .alwaysWhenOpen
    var autoStartBreak: Bool = false
    var autoStartNextFocus: Bool = false
    var playCompletionSound: Bool = true
    var hapticsEnabled: Bool = true
    var currentSubjectTag: String = "General Study"
    var focusSetupCompleted: Bool = false
}

struct DailyStudySummary: Identifiable {
    let id: String
    let date: Date
    let dayLabel: String
    let totalSeconds: Int
    let sessionsCount: Int
}

struct SubjectStudySummary: Identifiable {
    let id: String
    let subject: String
    let totalSeconds: Int
    let sessionsCount: Int
}

// MARK: - Formatting Helpers

enum DurationFormatter {
    static func clockString(from totalSeconds: Int) -> String {
        let clamped = max(0, totalSeconds)
        let hours = clamped / 3600
        let minutes = (clamped % 3600) / 60
        let seconds = clamped % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    static func humanReadable(from totalSeconds: Int, includeSeconds: Bool = true) -> String {
        let clamped = max(0, totalSeconds)
        let hours = clamped / 3600
        let minutes = (clamped % 3600) / 60
        let seconds = clamped % 60

        if hours > 0 {
            if includeSeconds && minutes == 0 && seconds > 0 {
                return "\(hours)h \(seconds)s"
            }
            return "\(hours)h \(minutes)m"
        }
        if minutes > 0 {
            return includeSeconds ? "\(minutes)m \(seconds)s" : "\(minutes)m"
        }
        return "\(seconds)s"
    }
}
