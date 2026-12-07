import XCTest
@testable import ActiivCore

final class ActivityGateDecisionTests: XCTestCase {
    func testUnknownEvidenceKeepsReminder() {
        XCTAssertEqual(ActivityGateDecision.evaluate(nil), .remind)
    }

    func testWalkingSkipsReminder() {
        let evidence = ActivityEvidence(kind: .walking, confidence: .medium, recentSteps: 5)
        XCTAssertEqual(ActivityGateDecision.evaluate(evidence), .skipActive)
    }

    func testDrivingDefersReminder() {
        let evidence = ActivityEvidence(kind: .automotive, confidence: .high, recentSteps: 0)
        XCTAssertEqual(ActivityGateDecision.evaluate(evidence), .deferDriving(minutes: 30))
    }

    func testRecentStepsSkipStationaryClassification() {
        let evidence = ActivityEvidence(kind: .stationary, confidence: .high, recentSteps: 100)
        XCTAssertEqual(ActivityGateDecision.evaluate(evidence), .skipActive)
    }

    func testLowConfidenceActivityDoesNotSuppressReminder() {
        let evidence = ActivityEvidence(kind: .cycling, confidence: .low, recentSteps: 0)
        XCTAssertEqual(ActivityGateDecision.evaluate(evidence), .remind)
    }
}
