import Foundation
import UserNotifications

struct ReminderScheduler {
    static let reminderIdentifier = "actiiv.stretch.reminder"
    static let maximumPendingReminders = 60

    private let center = UNUserNotificationCenter.current()

    func requestAuthorization() async throws -> Bool {
        try await center.requestAuthorization(options: [.alert, .sound])
    }

    func authorizationStatus() async -> UNAuthorizationStatus {
        await center.notificationSettings().authorizationStatus
    }

    func schedule(at dates: [Date]) async throws {
        cancel()

        for (index, date) in dates.prefix(Self.maximumPendingReminders).enumerated() {
            try await center.add(request(at: date, index: index))
        }
    }

    private func request(at date: Date, index: Int) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = "Time to move"
        content.body = "A quick movement circuit is ready."
        content.sound = .default

        let interval = max(1, date.timeIntervalSinceNow)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        return UNNotificationRequest(
            identifier: "\(Self.reminderIdentifier).\(index)",
            content: content,
            trigger: trigger
        )
    }

    func cancel() {
        let identifiers = [Self.reminderIdentifier] + (0..<Self.maximumPendingReminders).map {
            "\(Self.reminderIdentifier).\($0)"
        }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)
    }
}
