import XCTest
@testable import ActiivCore

final class RotationRepDetectorTests: XCTestCase {
    func testCountsCompleteAwayAndReturnCycles() {
        var detector = RotationRepDetector(targetRepetitions: 2)
        calibrate(&detector)

        var final = cycle(&detector, startingAt: 1.0)
        XCTAssertEqual(final.completedRepetitions, 1)
        final = cycle(&detector, startingAt: 2.0)
        XCTAssertEqual(final.phase, .completed)
        XCTAssertEqual(final.completedRepetitions, 2)
    }

    func testLargeAngleWithoutRotationDoesNotCount() {
        var detector = RotationRepDetector(targetRepetitions: 1)
        calibrate(&detector)
        _ = detector.ingest(sample(time: 1, gravity: .init(x: 0.9, y: -0.4, z: 0), rotation: 0.1))
        let snapshot = detector.ingest(sample(time: 1.2, gravity: .init(x: 0, y: -1, z: 0), rotation: 0.1))
        XCTAssertEqual(snapshot.completedRepetitions, 0)
    }

    private func calibrate(_ detector: inout RotationRepDetector) {
        for index in 0...16 {
            _ = detector.ingest(sample(
                time: Double(index) * 0.05,
                gravity: .init(x: 0, y: -1, z: 0),
                rotation: 0.01
            ))
        }
    }

    private func cycle(_ detector: inout RotationRepDetector, startingAt time: TimeInterval) -> RotationRepDetector.Snapshot {
        _ = detector.ingest(sample(time: time, gravity: .init(x: 0.9, y: -0.4, z: 0), rotation: 1.1))
        _ = detector.ingest(sample(time: time + 0.1, gravity: .init(x: 0.98, y: -0.2, z: 0), rotation: 0.8))
        return detector.ingest(sample(time: time + 0.2, gravity: .init(x: 0.05, y: -0.99, z: 0), rotation: 0.4))
    }

    private func sample(time: TimeInterval, gravity: MotionVector, rotation: Double) -> MotionSample {
        MotionSample(timestamp: time, gravity: gravity, rotationRate: rotation)
    }
}
