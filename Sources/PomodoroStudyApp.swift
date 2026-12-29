import SwiftUI

@main
struct PomodoroStudyApp: App {
    @StateObject private var viewModel = StudyTimerViewModel()
    @StateObject private var screenAwakeManager = ScreenAwakeManager()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(viewModel)
                .environmentObject(screenAwakeManager)
                .onAppear {
                    viewModel.requestNotificationPermission()
                    syncScreenAwakeState()
                }
                .onChange(of: scenePhase) { newPhase in
                    switch newPhase {
                    case .active:
                        viewModel.handleSceneDidBecomeActive()
                        syncScreenAwakeState()
                    case .inactive, .background:
                        screenAwakeManager.release()
                    @unknown default:
                        break
                    }
                }
                .onChange(of: viewModel.isRunning) { _ in
                    syncScreenAwakeState()
                }
                .onChange(of: viewModel.settings.screenAwakeMode) { _ in
                    syncScreenAwakeState()
                }
                .onOpenURL { url in
                    // Deep link support for Shortcuts automation: porashunafocus://start
                    guard url.scheme == "porashunafocus" else { return }
                    if url.host == "start" && !viewModel.isRunning {
                        viewModel.switchMode(.focus, autoStart: true)
                    } else if url.host == "focus-active" {
                        viewModel.isFocusFilterActive = true
                    }
                }
        }
    }

    private func syncScreenAwakeState() {
        screenAwakeManager.update(
            mode: viewModel.settings.screenAwakeMode,
            isTimerRunning: viewModel.isRunning,
            isSceneActive: scenePhase == .active
        )
    }
}
