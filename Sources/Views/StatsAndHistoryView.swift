import Charts
import SwiftUI

struct StatsAndHistoryView: View {
    @EnvironmentObject private var viewModel: StudyTimerViewModel

    var body: some View {
        NavigationStack {
            List {
                Section("Today's Summary") {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Total Study Time")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text(DurationFormatter.humanReadable(from: viewModel.todayTotalStudySeconds, includeSeconds: true))
                                    .font(.title2.bold().monospacedDigit())
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("Sessions")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                Text("\(viewModel.todaySessionsCount) / \(viewModel.settings.dailySessionGoal)")
                                    .font(.title2.bold().monospacedDigit())
                                    .foregroundStyle(.green)
                            }
                        }

                        ProgressView(value: viewModel.dailyGoalProgress)
                            .tint(viewModel.mode.accentColor)

                        HStack {
                            Text("All-time: \(DurationFormatter.humanReadable(from: viewModel.allTimeStudySeconds, includeSeconds: false))")
                            Spacer()
                            Text("\(viewModel.allTimeSessionsCount) sessions • \(viewModel.currentStreakDays)d streak")
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }

                Section("Last 7 Days (Minutes)") {
                    Chart(viewModel.lastSevenDaysSummary) { day in
                        BarMark(
                            x: .value("Day", day.dayLabel),
                            y: .value("Minutes", Double(day.totalSeconds) / 60.0)
                        )
                        .foregroundStyle(viewModel.mode.accentColor.gradient)
                        .cornerRadius(6)
                    }
                    .frame(height: 180)
                    .padding(.vertical, 8)
                }

                if !viewModel.subjectBreakdown.isEmpty {
                    Section("By Subject") {
                        ForEach(viewModel.subjectBreakdown) { item in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.subject)
                                        .font(.subheadline.weight(.semibold))
                                    Text("\(item.sessionsCount) session\(item.sessionsCount == 1 ? "" : "s")")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(DurationFormatter.humanReadable(from: item.totalSeconds, includeSeconds: false))
                                    .font(.subheadline.weight(.bold).monospacedDigit())
                                    .foregroundStyle(viewModel.mode.accentColor)
                            }
                        }
                    }
                }

                Section("Completed Sessions") {
                    if viewModel.sessions.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "book.closed")
                                .font(.largeTitle)
                                .foregroundStyle(.secondary)
                            Text("No Sessions Yet")
                                .font(.headline)
                            Text("Complete a Pomodoro focus session to track your study progress here.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                    } else {
                        ForEach(viewModel.sessions.prefix(30)) { session in
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(session.subjectTag)
                                        .font(.subheadline.weight(.semibold))
                                    Text(session.completedAt, format: .dateTime.month().day().hour().minute())
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text(DurationFormatter.humanReadable(from: session.durationSeconds, includeSeconds: false))
                                    .font(.subheadline.weight(.bold).monospacedDigit())
                                    .foregroundStyle(viewModel.mode.accentColor)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Progress")
        }
    }
}
