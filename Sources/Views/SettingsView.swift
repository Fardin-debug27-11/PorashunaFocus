import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var viewModel: StudyTimerViewModel
    @State private var showResetAlert = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Quick Study Presets") {
                    ForEach(StudyPreset.defaults) { preset in
                        Button {
                            viewModel.applyPreset(preset)
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(preset.name)
                                        .foregroundStyle(.primary)
                                    Text("\(preset.focusMinutes)m focus • \(preset.shortBreakMinutes)m short • \(preset.longBreakMinutes)m long")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if viewModel.settings.focusMinutes == preset.focusMinutes &&
                                    viewModel.settings.shortBreakMinutes == preset.shortBreakMinutes {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(viewModel.mode.accentColor)
                                }
                            }
                        }
                    }
                }

                Section("Custom Durations") {
                    Stepper("Focus: \(viewModel.settings.focusMinutes) min", value: $viewModel.settings.focusMinutes, in: 1...180)
                    Stepper("Short Break: \(viewModel.settings.shortBreakMinutes) min", value: $viewModel.settings.shortBreakMinutes, in: 1...60)
                    Stepper("Long Break: \(viewModel.settings.longBreakMinutes) min", value: $viewModel.settings.longBreakMinutes, in: 5...90)
                    Stepper("Sessions before Long Break: \(viewModel.settings.sessionsBeforeLongBreak)", value: $viewModel.settings.sessionsBeforeLongBreak, in: 2...8)
                    Stepper("Daily Session Goal: \(viewModel.settings.dailySessionGoal)", value: $viewModel.settings.dailySessionGoal, in: 1...20)
                }

                Section("Current Subject Tag") {
                    TextField("e.g., Math, Physics, BCS Prep", text: $viewModel.settings.currentSubjectTag)
                }

                Section("Screen Awake (Never Sleep)") {
                    Picker("Keep Screen On", selection: $viewModel.settings.screenAwakeMode) {
                        ForEach(ScreenAwakeMode.allCases) { mode in
                            Text(mode.title).tag(mode)
                        }
                    }
                    Text(viewModel.settings.screenAwakeMode.subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Section("Pomodoro Graphic") {
                    Picker("Theme", selection: $viewModel.settings.selectedGraphic) {
                        ForEach(PomodoroGraphicStyle.allCases) { style in
                            Label(style.title, systemImage: style.icon).tag(style)
                        }
                    }
                }

                Section("Flow & Alerts") {
                    Toggle("Auto-start Breaks", isOn: $viewModel.settings.autoStartBreak)
                    Toggle("Auto-start Next Focus", isOn: $viewModel.settings.autoStartNextFocus)
                    Toggle("Completion Sound", isOn: $viewModel.settings.playCompletionSound)
                    Toggle("Haptic Feedback", isOn: $viewModel.settings.hapticsEnabled)
                }

                Section {
                    Button("Clear Study History", role: .destructive) {
                        showResetAlert = true
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("Clear all study sessions?", isPresented: $showResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Clear", role: .destructive) {
                    viewModel.clearAllHistory()
                }
            } message: {
                Text("This removes all saved session history and resets your daily totals.")
            }
        }
    }
}
