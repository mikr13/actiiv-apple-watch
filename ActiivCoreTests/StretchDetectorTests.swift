import XCTest
@testable import ActiivCore

final class StretchDetectorTests: XCTestCase {
    func testSmallMotionDoesNotComplete() {
        var detector = StretchDetector()
        calibrate(&detector)

        for index in 0..<80 {
            let snapshot = detector.ingest(sample(
                time: 1 + (Double(index) * 0.05),
                gravity: MotionVector(x: 0.12, y: -0.99, z: 0),
                rotation: 0.2
            ))
            XCTAssertNotEqual(snapshot.phase, .completed)
        }
    }

    func testOverheadArcAndHoldCompletes() {
        var detector = StretchDetector()
        calibrate(&detector)

        _ = detector.ingest(sample(
            time: 1.0,
            gravity: MotionVector(x: 0.85, y: -0.52, z: 0),
            rotation: 1.1
        ))
        _ = detector.ingest(sample(
            time: 1.1,
            gravity: MotionVector(x: 0.94, y: -0.34, z: 0),
            rotation: 0.8
        ))

        var final = StretchDetector.Snapshot.initial
        for index in 0...35 {
            final = detector.ingest(sample(
                time: 1.15 + (Double(index) * 0.05),
                gravity: MotionVector(x: 0.97, y: -0.24, z: 0),
                rotation: 0.05
            ))
        }

        XCTAssertEqual(final.phase, .completed)
        XCTAssertEqual(final.progress, 1)
    }

    func testDroppingArmResetsHoldProgress() {
        var detector = StretchDetector()
        calibrate(&detector)

        _ = detector.ingest(sample(time: 1.0, gravity: .init(x: 0.9, y: -0.43, z: 0), rotation: 1.0))
        _ = detector.ingest(sample(time: 1.1, gravity: .init(x: 0.97, y: -0.24, z: 0), rotation: 0.7))
        _ = detector.ingest(sample(time: 1.7, gravity: .init(x: 0.97, y: -0.24, z: 0), rotation: 0.05))
        let dropped = detector.ingest(sample(time: 1.8, gravity: .init(x: 0.5, y: -0.86, z: 0), rotation: 0.2))

        XCTAssertEqual(dropped.phase, .reaching)
        XCTAssertEqual(dropped.progress, 0)
    }

    private func calibrate(_ detector: inout StretchDetector) {
        for index in 0...20 {
            _ = detector.ingest(sample(
                time: Double(index) * 0.05,
                gravity: MotionVector(x: 0, y: -1, z: 0),
                rotation: 0.01
            ))
        }
    }

    private func sample(
        time: TimeInterval,
        gravity: MotionVector,
        rotation: Double
    ) -> MotionSample {
        MotionSample(timestamp: time, gravity: gravity, rotationRate: rotation)
    }
}
