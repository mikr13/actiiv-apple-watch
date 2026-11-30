import Foundation

struct CompletionStore {
    private enum Key {
        static let completions = "actiiv.completions"
        static let routineEnabled = "actiiv.routine-enabled"
        static let intervalMinutes = "actiiv.interval-minutes"
        static let nextReminderAt = "actiiv.next-reminder-at"
        static let activeStartHour = "actiiv.active-start-hour"
        static let activeEndHour = "actiiv.active-end-hour"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var completions: [CompletionRecord] {
        get {
            guard let data = defaults.data(forKey: Key.completions) else { return [] }
            return (try? JSONDecoder().decode([CompletionRecord].self, from: data)) ?? []
        }
        nonmutating set {
            let bounded = Array(newValue.sorted { $0.completedAt > $1.completedAt }.prefix(100))
            defaults.set(try? JSONEncoder().encode(bounded), forKey: Key.completions)
        }
    }

    var routineEnabled: Bool {
        get { defaults.bool(forKey: Key.routineEnabled) }
        nonmutating set { defaults.set(newValue, forKey: Key.routineEnabled) }
    }

    var intervalMinutes: Int {
        get {
            let value = defaults.integer(forKey: Key.intervalMinutes)
            return value == 0 ? 60 : value
        }
        nonmutating set { defaults.set(newValue, forKey: Key.intervalMinutes) }
    }

    var nextReminderAt: Date? {
        get { defaults.object(forKey: Key.nextReminderAt) as? Date }
        nonmutating set { defaults.set(newValue, forKey: Key.nextReminderAt) }
    }

    var activeStartHour: Int {
        get {
            guard defaults.object(forKey: Key.activeStartHour) != nil else { return 9 }
            return defaults.integer(forKey: Key.activeStartHour)
        }
        nonmutating set { defaults.set(newValue, forKey: Key.activeStartHour) }
    }

    var activeEndHour: Int {
        get {
            guard defaults.object(forKey: Key.activeEndHour) != nil else { return 21 }
            return defaults.integer(forKey: Key.activeEndHour)
        }
        nonmutating set { defaults.set(newValue, forKey: Key.activeEndHour) }
    }
}
