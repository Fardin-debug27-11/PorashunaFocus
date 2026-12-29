import SwiftUI

struct FocusSetupGuideView: View {
    @EnvironmentObject private var viewModel: StudyTimerViewModel

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 10) {
                            Image(systemName: "phone.fill")
                                .font(.title2)
                                .foregroundStyle(.white)
                                .padding(10)
                                .background(Color.green, in: Circle())
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Calls Allowed • All Other Apps Silent")
                                    .font(.headline)
                                Text("Automatic when Porashuna Focus opens")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Text("Apple iOS does not allow any third-party app to directly mute other apps' notifications via code. Use Apple's official Focus Mode + Shortcuts Automation below (takes 1 minute, works automatically forever).")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 6)
                }

                Section("Step-by-Step Setup (1 Minute)") {
                    GuideStepRow(
                        number: 1,
                        title: "Create a \"Study\" Focus",
                        detail: "Settings → Focus → tap + → Custom → name it \"Study\"."
                    )
                    GuideStepRow(
                        number: 2,
                        title: "Allow ONLY Phone Calls",
                        detail: "Inside \"Study\" Focus → People → Allow Notifications From → select \"Everyone\" under Allow Calls From (enable \"Allow Repeated Calls\" too)."
                    )
                    GuideStepRow(
                        number: 3,
                        title: "Silence All Other Apps",
                        detail: "Inside \"Study\" Focus → Apps → leave Allowed Apps empty (or only add Porashuna Focus)."
                    )
                    GuideStepRow(
                        number: 4,
                        title: "Attach App Focus Filter (Built-in)",
                        detail: "Scroll down inside \"Study\" Focus → Focus Filters → Add Filter → choose Porashuna Focus."
                    )
                    GuideStepRow(
                        number: 5,
                        title: "Auto-Enable When App Opens",
                        detail: "Open Shortcuts app → Automation → + → App → select Porashuna Focus → check \"Is Opened\" & \"Run Immediately\" → Action: Set Focus \"Study\" → On. Repeat for \"Is Closed\" → Turn \"Study\" Off."
                    )
                }

                Section {
                    Toggle("I have completed this setup", isOn: $viewModel.settings.focusSetupCompleted)

                    Button {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Open iPhone Settings", systemImage: "gear")
                    }

                    Button {
                        if let url = URL(string: "shortcuts://") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Open Shortcuts App", systemImage: "square.stack.3d.up.fill")
                    }
                }
            }
            .navigationTitle("Focus Guard")
        }
    }
}

struct GuideStepRow: View {
    let number: Int
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.caption.bold())
                .foregroundStyle(.white)
                .frame(width: 24, height: 24)
                .background(Color.indigo, in: Circle())
                .padding(.top, 2)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}
