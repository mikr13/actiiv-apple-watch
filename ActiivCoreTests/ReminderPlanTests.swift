import XCTest
@testable import ActiivCore

final class ReminderPlanTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    func testAddsTwoFollowUpsPerOccurrence() {
        let date = calendar.date(from: DateComponents(year: 2026, month: 1, day: 1, hour: 10))!
        let moments = ReminderPlan.moments(
            for: [date],
            within: DailySchedule(startHour: 9, endHour: 21),
            calendar: calendar
        )
        XCTAssertEqual(moments.map(\.stage), [.due, .followUpOne, .followUpTwo])
        XCTAssertEqual(moments.map { calendar.component(.minute, from: $0.date) }, [0, 2, 5])
    }

    func testFollowUpsDoNotEnterQuietHours() {
        let date = calendar.date(from: DateComponents(year: 2026, month: 1, day: 1, hour: 20, minute: 58))!
        let moments = ReminderPlan.moments(
            for: [date],
            within: DailySchedule(startHour: 9, endHour: 21),
            calendar: calendar
        )
        XCTAssertEqual(moments.map(\.stage), [.due])
    }

    func testCapsOccurrencesToPendingNotificationBudget() {
        let start = calendar.date(from: DateComponents(year: 2026, month: 1, day: 1, hour: 10))!
        let dates = (0..<30).map { start.addingTimeInterval(TimeInterval($0 * 10 * 60)) }
        let moments = ReminderPlan.moments(
            for: dates,
            within: DailySchedule(startHour: 0, endHour: 0),
            calendar: calendar
        )
        XCTAssertEqual(Set(moments.map(\.occurrence)).count, 20)
        XCTAssertEqual(moments.count, 60)
    }
}
