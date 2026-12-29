import SwiftUI
import UIKit

/// Manages keeping the iPhone screen awake while the study app is open or running.
@MainActor
final class ScreenAwakeManager: ObservableObject {
    @Published private(set) var isScreenKeptAwake: Bool = false

    func update(mode: ScreenAwakeMode, isTimerRunning: Bool, isSceneActive: Bool) {
        let shouldKeepAwake: Bool
        if !isSceneActive {
            shouldKeepAwake = false
        } else {
            switch mode {
            case .alwaysWhenOpen:
                shouldKeepAwake = true
            case .onlyDuringTimer:
                shouldKeepAwake = isTimerRunning
            case .off:
                shouldKeepAwake = false
            }
        }

        if UIApplication.shared.isIdleTimerDisabled != shouldKeepAwake {
            UIApplication.shared.isIdleTimerDisabled = shouldKeepAwake
        }
        isScreenKeptAwake = shouldKeepAwake
    }

    func release() {
        UIApplication.shared.isIdleTimerDisabled = false
        isScreenKeptAwake = false
    }
}
