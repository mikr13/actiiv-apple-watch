import Foundation

public struct ReminderMoment: Equatable, Sendable {
    public enum Stage: Int, CaseIterable, Sendable {
        case due
        case followUpOne
        case followUpTwo

        public var minuteOffset: Int {
            switch self {
            case .due: 0
            case .followUpOne: 2
            case .followUpTwo: 5
            }
        }
    }

    public let occurrence: Int
    public let stage: Stage
    public let date: Date

    public init(occurrence: Int, stage: Stage, date: Date) {
        self.occurrence = occurrence
        self.stage = stage
        self.date = date
    }
}

public enum ReminderPlan {
    public static let maximumOccurrences = 20

    public static func moments(
        for dates: [Date],
        within schedule: DailySchedule,
        calendar: Calendar = .current
    ) -> [ReminderMoment] {
        dates.prefix(maximumOccurrences).enumerated().flatMap { occurrence, date in
            ReminderMoment.Stage.allCases.compactMap { stage in
                guard let momentDate = calendar.date(
                    byAdding: .minute,
                    value: stage.minuteOffset,
                    to: date
                ), schedule.contains(momentDate, calendar: calendar) else {
                    return nil
                }
                return ReminderMoment(occurrence: occurrence, stage: stage, date: momentDate)
            }
        }
    }
}
