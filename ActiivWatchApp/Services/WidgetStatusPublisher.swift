import Foundation
import WidgetKit

enum WidgetStatusPublisher {
    static func publish(routineEnabled: Bool, nextReminderAt: Date?) {
        guard let defaults = sharedDefaults else { return }
        SharedActiivStatus(
            routineEnabled: routineEnabled,
            nextReminderAt: nextReminderAt
        ).save(to: defaults)
        WidgetCenter.shared.reloadAllTimelines()
    }

    private static var sharedDefaults: UserDefaults? {
        guard let identifier = Bundle.main.object(
            forInfoDictionaryKey: "ActiivAppGroupIdentifier"
        ) as? String else { return nil }
        return UserDefaults(suiteName: identifier)
    }
}
