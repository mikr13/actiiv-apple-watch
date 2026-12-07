import Foundation
import UserNotifications

struct ReminderScheduler {
    static let reminderIdentifier = "actiiv.stretch.reminder"
    static let categoryIdentifier = "ACTIIV_MOVEMENT_DUE"
    static let startActionIdentifier = "ACTIIV_START"
    static let snoozeActionIdentifier = "ACTIIV_SNOOZE"
    static let activeActionIdentifier = "ACTIIV_ALREADY_ACTIVE"
    static let maximumPendingReminders = 60

    private let center = UNUserNotificationCenter.current()

    func requestAuthorization() async throws -> Bool {
        try await center.requestAuthorization(options: [.alert, .sound])
    }

    func authorizationStatus() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    func registerCategories() {
        let start = UNNotificationAction(
            identifier: Self.startActionIdentifier,
            title: "Start",
            options: [.foreground]
        )
        let snooze = UNNotificationAction(
            identifier: Self.snoozeActionIdentifier,
            title: "Snooze 10 min"
        )
        let active = UNNotificationAction(
            identifier: Self.activeActionIdentifier,
            title: "Already active"
        )
        center.setNotificationCategories([
            UNNotificationCategory(
                identifier: Self.categoryIdentifier,
                actions: [start, snooze, active],
                intentIdentifiers: []
            )
        ])
    }

    func schedule(at dates: [Date], schedule: DailySchedule, attentionMode: Bool) async throws {
        await cancel()
        let moments = ReminderPlan.moments(for: dates, within: schedule)
        for moment in moments.prefix(Self.maximumPendingReminders) {
            try await center.add(request(for: moment, attentionMode: attentionMode))
        }
    }

    func snooze(from date: Date = Date(), attentionMode: Bool) async throws {
        let due = date.addingTimeInterval(10 * 60)
        for stage in ReminderMoment.Stage.allCases {
            let moment = ReminderMoment(
                occurrence: 999,
                stage: stage,
                date: due.addingTimeInterval(TimeInterval(stage.minuteOffset * 60))
            )
            try await center.add(request(for: moment, attentionMode: attentionMode))
        }
    }

    func cancelOccurrence(_ occurrence: Int) {
        let identifiers = ReminderMoment.Stage.allCases.map {
            identifier(occurrence: occurrence, stage: $0)
        }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
        center.removeDeliveredNotifications(withIdentifiers: identifiers)
    }

    func occurrence(from identifier: String) -> Int? {
        let parts = identifier.split(separator: ".")
        guard parts.count >= 5 else { return nil }
        return Int(parts[3])
    }

    private func request(
        for moment: ReminderMoment,
        attentionMode: Bool
    ) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = moment.stage == .due ? "Time to move" : "Movement still due"
        content.body = moment.stage == .due ? "Start a quick circuit." : "A short reset is waiting."
        content.sound = .default
        content.categoryIdentifier = Self.categoryIdentifier
        if attentionMode {
            content.interruptionLevel = .timeSensitive
        }

        let interval = max(1, moment.date.timeIntervalSinceNow)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        return UNNotificationRequest(
            identifier: identifier(occurrence: moment.occurrence, stage: moment.stage),
            content: content,
            trigger: trigger
        )
    }

    func cancel() async {
        let requests = await center.pendingNotificationRequests()
        let identifiers = requests.map(\.identifier).filter {
            $0.hasPrefix(Self.reminderIdentifier)
        }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
        center.removeAllDeliveredNotifications()
    }

    private func identifier(occurrence: Int, stage: ReminderMoment.Stage) -> String {
        "\(Self.reminderIdentifier).\(occurrence).\(stage.rawValue)"
    }
}
