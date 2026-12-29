import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var viewModel: StudyTimerViewModel

    var body: some View {
        TabView {
            ContentView()
                .tabItem {
                    Label("Timer", systemImage: "timer")
                }

            StatsAndHistoryView()
                .tabItem {
                    Label("Progress", systemImage: "chart.bar.fill")
                }

            FocusSetupGuideView()
                .tabItem {
                    Label("Focus Guard", systemImage: "moon.circle.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(viewModel.mode.accentColor)
    }
}

struct ContentView: View {
    @EnvironmentObject private var viewModel: StudyTimerViewModel
    @EnvironmentObject private var screenAwakeManager: ScreenAwakeManager
    @State private var showFocusSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    statusBar
                    modePicker
                    PomodoroGraphicCanvas(
                        style: viewModel.settings.selectedGraphic,
                        progress: viewModel.progress,
                        accentColor: viewModel.mode.accentColor,
                        isRunning: viewModel.isRunning,
                        timeText: DurationFormatter.clockString(from: viewModel.remainingSeconds),
                        subtitleText: viewModel.isRunning ? "In Progress" : viewModel.mode.title
                    )
                    .padding(.vertical, 6)

                    cycleDotsRow
                    primaryControls
                    studyMetricsCards
                    graphicStyleSelector

                    if let message = viewModel.lastCompletionMessage {
                        Text(message)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(viewModel.mode.accentColor)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .frame(maxWidth: .infinity)
                            .background(viewModel.mode.accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .navigationTitle("Porashuna Focus")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    HStack(spacing: 6) {
                        Image(systemName: "book.fill")
                            .foregroundStyle(viewModel.mode.accentColor)
                        Text(viewModel.settings.currentSubjectTag)
                            .font(.subheadline.weight(.medium))
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showFocusSheet = true
                    } label: {
                        Image(systemName: "phone.badge.waveform.fill")
                            .foregroundStyle(viewModel.isFocusFilterActive ? .green : .secondary)
                    }
                }
            }
            .sheet(isPresented: $showFocusSheet) {
                NavigationStack {
                    FocusSetupGuideView()
                        .toolbar {
                            ToolbarItem(placement: .navigationBarTrailing) {
                                Button("Done") { showFocusSheet = false }
                            }
                        }
                }
            }
        }
    }

    // MARK: - Subviews

    private var statusBar: some View {
        HStack(spacing: 10) {
            StatusPill(
                icon: screenAwakeManager.isScreenKeptAwake ? "sun.max.fill" : "moon.zzz",
                text: screenAwakeManager.isScreenKeptAwake ? "Screen On" : "Auto-Lock",
                tint: screenAwakeManager.isScreenKeptAwake ? .orange : .secondary
            )

            Button {
                showFocusSheet = true
            } label: {
                StatusPill(
                    icon: "bell.slash.fill",
                    text: viewModel.isFocusFilterActive ? "Calls Only Active" : "Setup Calls Only",
                    tint: viewModel.isFocusFilterActive ? .green : .indigo
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var modePicker: some View {
        Picker("Mode", selection: Binding(
            get: { viewModel.mode },
            set: { viewModel.switchMode($0) }
        )) {
            ForEach(TimerMode.allCases) { timerMode in
                Text(timerMode.shortTitle).tag(timerMode)
            }
        }
        .pickerStyle(.segmented)
    }

    private var cycleDotsRow: some View {
        VStack(spacing: 6) {
            HStack(spacing: 10) {
                let total = max(1, viewModel.settings.sessionsBeforeLongBreak)
                ForEach(0..<total, id: \.self) { index in
                    let filled = index < viewModel.currentCycleSlot
                    Circle()
                        .fill(filled ? viewModel.mode.accentColor : viewModel.mode.accentColor.opacity(0.2))
                        .frame(width: 12, height: 12)
                        .scaleEffect(filled ? 1.05 : 1.0)
                }
            }
            Text("Session \(viewModel.currentCycleSlot + 1) of \(viewModel.settings.sessionsBeforeLongBreak) before long break")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private var primaryControls: some View {
        HStack(spacing: 18) {
            Button {
                viewModel.resetCurrentSession()
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.title3.weight(.semibold))
                    .frame(width: 54, height: 54)
                    .background(Color(.secondarySystemBackground), in: Circle())
                    .foregroundStyle(.primary)
            }
            .accessibilityLabel("Reset timer")

            Button {
                viewModel.toggleStartPause()
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: viewModel.isRunning ? "pause.fill" : "play.fill")
                        .font(.title3.weight(.bold))
                    Text(viewModel.isRunning ? "Pause" : "Start Study")
                        .font(.headline)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: 200)
                .frame(height: 58)
                .background(viewModel.mode.accentColor, in: Capsule())
                .shadow(color: viewModel.mode.accentColor.opacity(0.35), radius: 10, y: 5)
            }

            Button {
                viewModel.skipToNextMode()
            } label: {
                Image(systemName: "forward.end.fill")
                    .font(.title3.weight(.semibold))
                    .frame(width: 54, height: 54)
                    .background(Color(.secondarySystemBackground), in: Circle())
                    .foregroundStyle(.primary)
            }
            .accessibilityLabel("Skip session")
        }
    }

    private var studyMetricsCards: some View {
        HStack(spacing: 12) {
            MetricCard(
                title: "Studied Today",
                value: DurationFormatter.humanReadable(from: viewModel.todayTotalStudySeconds, includeSeconds: true),
                subtitle: "All-time: \(DurationFormatter.humanReadable(from: viewModel.allTimeStudySeconds, includeSeconds: false))",
                icon: "clock.fill",
                tint: viewModel.mode.accentColor
            )

            MetricCard(
                title: "Sessions Done",
                value: "\(viewModel.todaySessionsCount)",
                subtitle: "Goal: \(viewModel.todaySessionsCount)/\(viewModel.settings.dailySessionGoal) • \(viewModel.currentStreakDays)d streak",
                icon: "checkmark.seal.fill",
                tint: .green
            )
        }
    }

    private var graphicStyleSelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Pomodoro Graphic")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(PomodoroGraphicStyle.allCases) { style in
                        let isSelected = viewModel.settings.selectedGraphic == style
                        Button {
                            withAnimation(.spring(response: 0.35)) {
                                viewModel.settings.selectedGraphic = style
                            }
                        } label: {
                            VStack(spacing: 6) {
                                Image(systemName: style.icon)
                                    .font(.title3)
                                Text(style.title)
                                    .font(.caption2.weight(.semibold))
                            }
                            .frame(width: 72)
                            .padding(.vertical, 12)
                            .background(
                                isSelected ? viewModel.mode.accentColor.opacity(0.14) : Color(.secondarySystemBackground),
                                in: RoundedRectangle(cornerRadius: 14)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(isSelected ? viewModel.mode.accentColor : Color.clear, lineWidth: 1.5)
                            )
                            .foregroundStyle(isSelected ? viewModel.mode.accentColor : .primary)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

struct StatusPill: View {
    let icon: String
    let text: String
    let tint: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption.weight(.bold))
            Text(text)
                .font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(tint.opacity(0.12), in: Capsule())
        .foregroundStyle(tint)
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let subtitle: String
    let icon: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            Text(value)
                .font(.title3.bold().monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(subtitle)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}
