import Foundation
import UserNotifications
#if os(watchOS)
import WatchKit
#endif

extension Notification.Name {
    static let actiivStartCircuit = Notification.Name("actiiv.start-circuit")
    static let actiivReminderHandled = Notification.Name("actiiv.reminder-handled")
}

#if os(watchOS)
final class AppDelegate: NSObject, WKApplicationDelegate, UNUserNotificationCenterDelegate {
    func applicationDidFinishLaunching() {
        ReminderScheduler().registerCategories()
        UNUserNotificationCenter.current().delegate = self
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let scheduler = ReminderScheduler()
        let identifier = response.notification.request.identifier
        let occurrence = scheduler.occurrence(from: identifier) ?? 0

        switch response.actionIdentifier {
        case ReminderScheduler.startActionIdentifier,
             UNNotificationDefaultActionIdentifier:
            scheduler.cancelOccurrence(occurrence)
            NotificationCenter.default.post(name: .actiivStartCircuit, object: nil)
        case ReminderScheduler.snoozeActionIdentifier:
            scheduler.cancelOccurrence(occurrence)
            Task {
                let attentionMode = CompletionStore().attentionModeEnabled
                try? await scheduler.snooze(attentionMode: attentionMode)
            }
        case ReminderScheduler.activeActionIdentifier:
            scheduler.cancelOccurrence(occurrence)
            NotificationCenter.default.post(name: .actiivReminderHandled, object: nil)
        default:
            break
        }
        completionHandler()
    }

    func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
        for task in backgroundTasks {
            guard let refreshTask = task as? WKApplicationRefreshBackgroundTask else {
                task.setTaskCompletedWithSnapshot(false)
                continue
            }
            Task {
                await handleActivityGate()
                refreshTask.setTaskCompletedWithSnapshot(false)
            }
        }
    }

    private func handleActivityGate() async {
        let store = CompletionStore()
        guard store.routineEnabled, store.activityGateEnabled else { return }

        let now = Date()
        guard let current = store.plannedReminderDates.enumerated().first(where: {
            $0.element >= now.addingTimeInterval(-2 * 60)
        }) else { return }

        let evidence = await ActivityGate().recentEvidence()
        switch ActivityGateDecision.evaluate(evidence) {
        case .remind:
            break
        case .skipActive:
            ReminderScheduler().cancelOccurrence(current.offset)
        case .deferDriving:
            ReminderScheduler().cancelOccurrence(current.offset)
            try? await ReminderScheduler().snooze(
                from: Date().addingTimeInterval(20 * 60),
                attentionMode: store.attentionModeEnabled
            )
        }

        let nextDate = store.plannedReminderDates.dropFirst(current.offset + 1).first
        BackgroundRefreshScheduler.scheduleActivityCheck(before: nextDate)
    }
}
#endif

enum BackgroundRefreshScheduler {
    static func scheduleActivityCheck(before date: Date?) {
#if os(watchOS)
        guard let date else { return }
        let preferredDate = max(Date().addingTimeInterval(1), date.addingTimeInterval(-60))
        WKApplication.shared().scheduleBackgroundRefresh(
            withPreferredDate: preferredDate,
            userInfo: nil
        ) { _ in }
#endif
    }
}
