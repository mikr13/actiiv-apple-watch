import SwiftUI

struct HomeView: View {
    let model: ActiivModel

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 10) {
                    HomeStatus(
                        routineEnabled: model.routineEnabled,
                        isOverdue: model.isOverdue,
                        nextReminderAt: model.nextReminderAt,
                        todayCount: model.todayCount
                    )

                    Button(action: model.beginCircuit) {
                        StartButtonLabel()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    .accessibilityIdentifier("home.start-circuit")

                    HStack(spacing: 8) {
                        NavigationLink {
                            IntervalSelectionView(
                                selectedMinutes: model.intervalMinutes,
                                onSelect: model.setInterval
                            )
                        } label: {
                            Label("\(model.intervalMinutes)m", systemImage: "timer")
                        }
                        .accessibilityLabel("Reminder interval")
                        .accessibilityValue("\(model.intervalMinutes) minutes")
                        .accessibilityIdentifier("home.interval")

                        NavigationLink {
                            ScheduleView(model: model)
                        } label: {
                            Label("Hours", systemImage: "moon.zzz")
                        }
                        .accessibilityLabel("Awake hours, \(model.scheduleSummary)")
                        .accessibilityIdentifier("home.schedule")
                    }

                    Group {
                        if model.routineEnabled {
                            Button("Pause reminders", role: .destructive) {
                                model.disableRoutine()
                            }
                        } else {
                            Button("Enable reminders", systemImage: "bell.badge") {
                                Task { await model.enableRoutine() }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                    .font(.caption)
                    .padding(.top, 4)
                    .id("home.secondary-actions")
                }
                .padding(.horizontal, 8)
            }
            .onAppear {
                guard ProcessInfo.processInfo.arguments.contains("--ui-test-scroll-actions") else { return }
                DispatchQueue.main.async {
                    proxy.scrollTo("home.secondary-actions", anchor: .bottom)
                }
            }
        }
        .navigationTitle("")
        .accessibilityIdentifier("home.screen")
    }
}

private struct IntervalSelectionView: View {
    @Environment(\.dismiss) private var dismiss
    let selectedMinutes: Int
    let onSelect: (Int) -> Void

    var body: some View {
        List([25, 45, 60, 120], id: \.self) { minutes in
            Button {
                onSelect(minutes)
                dismiss()
            } label: {
                HStack {
                    Text("\(minutes) minutes")
                    if selectedMinutes == minutes {
                        Image(systemName: "checkmark")
                            .foregroundStyle(.green)
                    }
                }
            }
            .accessibilityAddTraits(selectedMinutes == minutes ? .isSelected : [])
        }
        .navigationTitle("Interval")
    }
}

private struct HomeStatus: View {
    let routineEnabled: Bool
    let isOverdue: Bool
    let nextReminderAt: Date?
    let todayCount: Int

    var body: some View {
        VStack(spacing: 3) {
            HStack(spacing: 6) {
                Image(systemName: isOverdue ? "figure.run.circle.fill" : "figure.walk.circle.fill")
                    .font(.title3)
                    .foregroundStyle(isOverdue ? .orange : .green)
                    .accessibilityHidden(true)

                Text(statusTitle)
                    .font(.headline)
            }

            if todayCount > 0 {
                Text("\(todayCount) completed")
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var statusTitle: String {
        if isOverdue { return "Movement due" }
        guard routineEnabled else { return "Ready" }
        guard let nextReminderAt else { return "Reminders on" }
        return "Next \(nextReminderAt.formatted(date: .omitted, time: .shortened))"
    }
}

private struct StartButtonLabel: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 8) {
            Text("Start")
            Image(systemName: "figure.walk.motion")
                .symbolEffect(
                    .pulse,
                    options: .repeating.speed(0.55),
                    isActive: !reduceMotion
                )
                .accessibilityHidden(true)
        }
        .font(.headline)
        .frame(maxWidth: .infinity)
    }
}
