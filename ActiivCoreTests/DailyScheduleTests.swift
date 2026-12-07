import XCTest
@testable import ActiivCore

final class DailyScheduleTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }

    func testReminderStaysInsideDaytimeWindow() {
        let schedule = DailySchedule(startHour: 9, endHour: 21)
        let next = schedule.nextReminder(after: date(hour: 10), intervalMinutes: 60, calendar: calendar)
        XCTAssertEqual(calendar.component(.hour, from: next), 11)
    }

    func testEveningReminderMovesToNextMorning() {
        let schedule = DailySchedule(startHour: 9, endHour: 21)
        let next = schedule.nextReminder(after: date(hour: 20, minute: 30), intervalMinutes: 60, calendar: calendar)
        XCTAssertEqual(calendar.component(.day, from: next), 2)
        XCTAssertEqual(calendar.component(.hour, from: next), 9)
        XCTAssertEqual(calendar.component(.minute, from: next), 0)
    }

    func testEarlyReminderMovesToSameMorning() {
        let schedule = DailySchedule(startHour: 9, endHour: 21)
        let next = schedule.nextReminder(after: date(hour: 6), intervalMinutes: 60, calendar: calendar)
        XCTAssertEqual(calendar.component(.day, from: next), 1)
        XCTAssertEqual(calendar.component(.hour, from: next), 9)
    }

    func testEndHourIsQuiet() {
        let schedule = DailySchedule(startHour: 9, endHour: 21)
        XCTAssertFalse(schedule.contains(date(hour: 21), calendar: calendar))
    }

    func testWrappedActiveWindowIsSupported() {
        let schedule = DailySchedule(startHour: 20, endHour: 6)
        XCTAssertTrue(schedule.contains(date(hour: 22), calendar: calendar))
        XCTAssertTrue(schedule.contains(date(hour: 4), calendar: calendar))
        XCTAssertFalse(schedule.contains(date(hour: 12), calendar: calendar))
    }

    func testReminderQueueContinuesAcrossQuietHours() {
        let schedule = DailySchedule(startHour: 9, endHour: 12)
        let reminders = schedule.reminderDates(
            after: date(hour: 10),
            intervalMinutes: 60,
            limit: 4,
            calendar: calendar
        )

        XCTAssertEqual(reminders.map { calendar.component(.day, from: $0) }, [1, 2, 2, 2])
        XCTAssertEqual(reminders.map { calendar.component(.hour, from: $0) }, [11, 9, 10, 11])
    }

    func testTwoHourIntervalIsSupported() {
        let schedule = DailySchedule(startHour: 9, endHour: 21)
        let next = schedule.nextReminder(after: date(hour: 10), intervalMinutes: 120, calendar: calendar)
        XCTAssertEqual(calendar.component(.hour, from: next), 12)
    }

    func testEveryQueuedReminderIsInsideActiveWindow() {
        let schedule = DailySchedule(startHour: 9, endHour: 21)
        let reminders = schedule.reminderDates(
            after: date(hour: 20, minute: 30),
            intervalMinutes: 30,
            limit: 60,
            calendar: calendar
        )

        XCTAssertEqual(reminders.count, 60)
        XCTAssertTrue(reminders.allSatisfy { schedule.contains($0, calendar: calendar) })
    }

    private func date(hour: Int, minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 1, day: 1, hour: hour, minute: minute))!
    }
}
