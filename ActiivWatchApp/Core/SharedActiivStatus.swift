import Foundation

public struct SharedActiivStatus: Equatable, Sendable {
    public static let routineEnabledKey = "actiiv.shared.routine-enabled"
    public static let nextReminderKey = "actiiv.shared.next-reminder"

    public let routineEnabled: Bool
    public let nextReminderAt: Date?

    public init(routineEnabled: Bool, nextReminderAt: Date?) {
        self.routineEnabled = routineEnabled
        self.nextReminderAt = nextReminderAt
    }

    public var isOverdue: Bool {
        routineEnabled && (nextReminderAt.map { $0 <= Date() } ?? false)
    }

    public static func load(from defaults: UserDefaults) -> SharedActiivStatus {
        SharedActiivStatus(
            routineEnabled: defaults.bool(forKey: routineEnabledKey),
            nextReminderAt: defaults.object(forKey: nextReminderKey) as? Date
        )
    }

    public func save(to defaults: UserDefaults) {
        defaults.set(routineEnabled, forKey: Self.routineEnabledKey)
        defaults.set(nextReminderAt, forKey: Self.nextReminderKey)
    }
}
