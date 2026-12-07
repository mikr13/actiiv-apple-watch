import SwiftUI

struct ScheduleView: View {
    @Bindable var model: ActiivModel

    var body: some View {
        ScrollViewReader { proxy in
            List {
                Section {
                    Picker("Start", selection: $model.activeStartHour) {
                        ForEach(0..<24, id: \.self) { hour in
                            Text(hourLabel(hour)).tag(hour)
                        }
                    }
                    .accessibilityIdentifier("schedule.start")

                    Picker("End", selection: $model.activeEndHour) {
                        ForEach(0..<24, id: \.self) { hour in
                            Text(hourLabel(hour)).tag(hour)
                        }
                    }
                    .accessibilityIdentifier("schedule.end")
                } header: {
                    Text("Reminder window")
                } footer: {
                    Text("No reminders outside this window.")
                }

                Section("Current") {
                    Label(model.scheduleSummary, systemImage: "bell.slash")
                        .accessibilityIdentifier("schedule.summary")
                }

                Section {
                    Toggle("Attention mode", isOn: $model.attentionModeEnabled)
                        .accessibilityIdentifier("schedule.attention-mode")

                    Toggle("Pause while active", isOn: $model.activityGateEnabled)
                        .accessibilityIdentifier("schedule.activity-gate")
                } header: {
                    Text("Smart reminders")
                } footer: {
                    Text("Uses Time Sensitive alerts and recent Watch motion.")
                }
                .id("schedule.smart-reminders")
            }
            .onAppear {
                guard ProcessInfo.processInfo.arguments.contains("--ui-test-smart-settings") else { return }
                DispatchQueue.main.async {
                    proxy.scrollTo("schedule.smart-reminders", anchor: .center)
                }
            }
        }
        .navigationTitle("Awake Hours")
        .accessibilityIdentifier("schedule.screen")
    }

    private func hourLabel(_ hour: Int) -> String {
        let date = Calendar.current.date(from: DateComponents(hour: hour)) ?? Date()
        return date.formatted(date: .omitted, time: .shortened)
    }
}
