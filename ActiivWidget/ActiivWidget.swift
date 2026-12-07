import SwiftUI
import WidgetKit

@main
struct ActiivWidget: Widget {
    let kind = "ActiivMovementStatus"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ActiivTimelineProvider()) { entry in
            ActiivWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    entry.status.isOverdue ? Color.red : Color.clear
                }
        }
        .configurationDisplayName("Movement")
        .description("See when your next movement break is due.")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

struct ActiivTimelineEntry: TimelineEntry {
    let date: Date
    let status: SharedActiivStatus
}

struct ActiivTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> ActiivTimelineEntry {
        ActiivTimelineEntry(
            date: Date(),
            status: SharedActiivStatus(routineEnabled: true, nextReminderAt: Date().addingTimeInterval(1800))
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (ActiivTimelineEntry) -> Void) {
        completion(ActiivTimelineEntry(date: Date(), status: loadStatus()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ActiivTimelineEntry>) -> Void) {
        let status = loadStatus()
        var entries = [ActiivTimelineEntry(date: Date(), status: status)]
        if let due = status.nextReminderAt, due > Date() {
            entries.append(ActiivTimelineEntry(date: due, status: status))
        }
        completion(Timeline(entries: entries, policy: .never))
    }

    private func loadStatus() -> SharedActiivStatus {
        guard let identifier = Bundle.main.object(
            forInfoDictionaryKey: "ActiivAppGroupIdentifier"
        ) as? String,
        let defaults = UserDefaults(suiteName: identifier) else {
            return SharedActiivStatus(routineEnabled: false, nextReminderAt: nil)
        }
        return SharedActiivStatus.load(from: defaults)
    }
}

private struct ActiivWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: ActiivTimelineEntry

    var body: some View {
        switch family {
        case .accessoryCircular:
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: entry.status.isOverdue ? "figure.run" : "figure.walk")
                    .font(.title3)
            }
            .accessibilityLabel(statusLabel)
        case .accessoryInline:
            Label(statusLabel, systemImage: entry.status.isOverdue ? "exclamationmark.circle.fill" : "figure.walk")
        default:
            HStack(spacing: 6) {
                Image(systemName: entry.status.isOverdue ? "exclamationmark.circle.fill" : "figure.walk")
                    .font(.headline)
                VStack(alignment: .leading, spacing: 1) {
                    Text(entry.status.isOverdue ? "MOVE NOW" : "Next move")
                        .font(.caption.weight(.semibold))
                    if !entry.status.isOverdue, let due = entry.status.nextReminderAt {
                        Text(due, style: .time)
                            .font(.caption2.monospacedDigit())
                    }
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(statusLabel)
        }
    }

    private var statusLabel: String {
        if entry.status.isOverdue { return "Movement overdue" }
        guard entry.status.routineEnabled else { return "Movement reminders paused" }
        guard let due = entry.status.nextReminderAt else { return "Movement reminders on" }
        return "Next movement at \(due.formatted(date: .omitted, time: .shortened))"
    }
}
