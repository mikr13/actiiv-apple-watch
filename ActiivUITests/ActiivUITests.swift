import XCTest

final class ActiivUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
    }

    func testCompletesEntireMovementCircuit() {
        launch("--ui-test-circuit")

        assertExercise("Neck Turns")
        attachScreenshot(named: "01-neck-turns")
        tap("exercise.mark-done")
        assertExercise("Neck Side Bends")
        attachScreenshot(named: "02-neck-side-bends")
        tap("exercise.mark-done")
        assertExercise("Shoulder Circles")
        attachScreenshot(named: "03-arm-shoulder-circles")
        tap("exercise.simulate-sensor")
        assertExercise("Overhead Reach")
        attachScreenshot(named: "04-overhead-reach")
        tap("exercise.simulate-sensor")
        assertExercise("Seated Back Twists")
        attachScreenshot(named: "05-seated-back-twists")
        tap("exercise.mark-done")
        assertExercise("Chair Squats")
        attachScreenshot(named: "06-chair-squats")
        tap("exercise.mark-done")
        assertExercise("Seated Sit-Ups")
        attachScreenshot(named: "07-seated-sit-ups")
        tap("exercise.mark-done")

        XCTAssertTrue(app.staticTexts["completion.title"].waitForExistence(timeout: 2))
        attachScreenshot(named: "08-circuit-complete")
    }

    func testOpensQuietHoursSchedule() {
        launch()
        attachScreenshot(named: "00-home")

        let scheduleLink = app.buttons["home.schedule"]
        if !scheduleLink.isHittable {
            app.swipeUp()
        }
        XCTAssertTrue(scheduleLink.waitForExistence(timeout: 2))
        scheduleLink.tap()

        XCTAssertTrue(app.navigationBars["Awake Hours"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.buttons["schedule.start"].exists)
        XCTAssertTrue(app.buttons["schedule.end"].exists)
        XCTAssertTrue(app.staticTexts["schedule.summary"].exists)
        attachScreenshot(named: "awake-hours")
    }

    func testShowsExerciseGuidance() {
        launch("--ui-test-circuit")

        tap("exercise.how-to")

        XCTAssertTrue(app.buttons["guidance.done"].waitForExistence(timeout: 2))
        attachScreenshot(named: "exercise-how-to")
    }

    func testShowsSmartReminderSettings() {
        launch("--ui-test-schedule")
        app.swipeUp()

        XCTAssertTrue(app.switches["schedule.attention-mode"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.switches["schedule.activity-gate"].exists)
        attachScreenshot(named: "smart-reminder-settings")
    }

    func testSelectsTwoHourReminderInterval() {
        launch()
        tap("home.interval")

        let twoHours = app.buttons["120 minutes"]
        XCTAssertTrue(twoHours.waitForExistence(timeout: 2))
        twoHours.tap()

        XCTAssertEqual(app.buttons["home.interval"].value as? String, "120 minutes")
        attachScreenshot(named: "interval-120-minutes")
    }

    private func launch(_ fixture: String? = nil) {
        app.launchArguments = ["--ui-testing"]
        if let fixture {
            app.launchArguments.append(fixture)
        }
        app.launch()
    }

    private func assertExercise(_ title: String) {
        let titleElement = app.staticTexts[title].firstMatch
        XCTAssertTrue(titleElement.waitForExistence(timeout: 2))
    }

    private func tap(_ identifier: String) {
        let button = app.buttons[identifier]
        if !button.isHittable {
            app.swipeUp()
        }
        XCTAssertTrue(button.waitForExistence(timeout: 2))
        button.tap()
    }

    private func attachScreenshot(named name: String) {
        XCTContext.runActivity(named: name) { activity in
            let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
            attachment.name = name
            attachment.lifetime = .keepAlways
            activity.add(attachment)
        }
    }
}
