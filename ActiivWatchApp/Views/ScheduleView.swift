import SwiftUI

struct ScheduleView: View {
    @Bindable var model: ActiivModel

    var body: some View {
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
        }
        .navigationTitle("Awake Hours")
        .accessibilityIdentifier("schedule.screen")
    }

    private func hourLabel(_ hour: Int) -> String {
        let date = Calendar.current.date(from: DateComponents(hour: hour)) ?? Date()
        return date.formatted(date: .omitted, time: .shortened)
    }
}
