import Foundation

public struct DailySchedule: Equatable, Sendable {
    public let startHour: Int
    public let endHour: Int

    public init(startHour: Int, endHour: Int) {
        self.startHour = min(23, max(0, startHour))
        self.endHour = min(23, max(0, endHour))
    }

    public func contains(_ date: Date, calendar: Calendar = .current) -> Bool {
        let hour = calendar.component(.hour, from: date)
        if startHour == endHour { return true }
        if startHour < endHour {
            return hour >= startHour && hour < endHour
        }
        return hour >= startHour || hour < endHour
    }

    public func nextReminder(
        after date: Date,
        intervalMinutes: Int,
        calendar: Calendar = .current
    ) -> Date {
        let candidate = calendar.date(
            byAdding: .minute,
            value: max(1, intervalMinutes),
            to: date
        ) ?? date.addingTimeInterval(TimeInterval(max(1, intervalMinutes) * 60))

        guard !contains(candidate, calendar: calendar) else { return candidate }

        let startToday = calendar.date(
            bySettingHour: startHour,
            minute: 0,
            second: 0,
            of: candidate
        ) ?? candidate

        if candidate < startToday { return startToday }
        return calendar.date(byAdding: .day, value: 1, to: startToday) ?? startToday.addingTimeInterval(86_400)
    }

    public func reminderDates(
        after date: Date,
        intervalMinutes: Int,
        limit: Int,
        calendar: Calendar = .current
    ) -> [Date] {
        guard limit > 0 else { return [] }

        var dates: [Date] = []
        var cursor = date
        for _ in 0..<limit {
            let next = nextReminder(
                after: cursor,
                intervalMinutes: intervalMinutes,
                calendar: calendar
            )
            dates.append(next)
            cursor = next
        }
        return dates
    }
}
