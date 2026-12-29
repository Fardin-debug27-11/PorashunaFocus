import AppIntents
import Foundation

/// Integrates Porashuna Focus with iOS Focus Mode ("Study" Focus).
/// Note: Apple does not allow third-party apps to silence other apps' notifications directly.
/// Users pair this Focus Filter + a Shortcuts Automation ("When app opens -> Turn Study Focus ON")
/// with Calls allowed under People settings.
@available(iOS 16.0, *)
struct StudyFocusFilter: SetFocusFilterIntent {
    static var title: LocalizedStringResource = "Set Study Mode"
    static var description: IntentDescription? = IntentDescription(
        "Customize Porashuna Focus automatically when your Study Focus turns on."
    )

    @Parameter(title: "Auto-start Focus Session", default: false)
    var autoStartSession: Bool

    @Parameter(title: "Keep Screen Awake", default: true)
    var keepScreenAwake: Bool

    @Parameter(title: "Default Subject", default: "General Study")
    var subjectTag: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(
            title: "Porashuna Study Filter",
            subtitle: keepScreenAwake ? "Screen Awake • Only Calls via Focus" : "Standard Screen Lock"
        )
    }

    func perform() async throws -> some IntentResult {
        await MainActor.run {
            let defaults = UserDefaults.standard
            defaults.set(true, forKey: FocusFilterBridge.isFocusModeActiveKey)
            defaults.set(autoStartSession, forKey: FocusFilterBridge.autoStartRequestedKey)
            defaults.set(keepScreenAwake, forKey: FocusFilterBridge.forceKeepAwakeKey)
            defaults.set(subjectTag, forKey: FocusFilterBridge.subjectTagKey)
            NotificationCenter.default.post(name: .studyFocusFilterChanged, object: nil)
        }
        return .result()
    }
}

enum FocusFilterBridge {
    static let isFocusModeActiveKey = "pf_focus_filter_active"
    static let autoStartRequestedKey = "pf_focus_auto_start"
    static let forceKeepAwakeKey = "pf_focus_keep_awake"
    static let subjectTagKey = "pf_focus_subject"
}

extension Notification.Name {
    static let studyFocusFilterChanged = Notification.Name("studyFocusFilterChanged")
}
