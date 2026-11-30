import Foundation

public struct RotationRepDetector: Sendable {
    public enum Phase: Equatable, Sendable {
        case calibrating
        case ready
        case movingAway
        case returning
        case completed
    }

    public struct Snapshot: Equatable, Sendable {
        public let phase: Phase
        public let completedRepetitions: Int
        public let targetRepetitions: Int
        public let calibrationProgress: Double

        public var progress: Double {
            guard targetRepetitions > 0 else { return 1 }
            return min(1, Double(completedRepetitions) / Double(targetRepetitions))
        }

        public static func initial(targetRepetitions: Int) -> Snapshot {
            Snapshot(
                phase: .calibrating,
                completedRepetitions: 0,
                targetRepetitions: max(1, targetRepetitions),
                calibrationProgress: 0
            )
        }
    }

    public struct Configuration: Equatable, Sendable {
        public var calibrationDuration: TimeInterval = 0.7
        public var minimumCalibrationSamples = 10
        public var awayAngle = 48.0
        public var returnAngle = 22.0
        public var minimumRotationRate = 0.55

        public init() {}
    }

    private let targetRepetitions: Int
    private let configuration: Configuration
    private var phase: Phase = .calibrating
    private var calibrationStart: TimeInterval?
    private var calibrationSamples: [MotionVector] = []
    private var baselineGravity: MotionVector?
    private var completedRepetitions = 0
    private var sawRotation = false

    public init(targetRepetitions: Int, configuration: Configuration = Configuration()) {
        self.targetRepetitions = max(1, targetRepetitions)
        self.configuration = configuration
    }

    public mutating func reset() {
        phase = .calibrating
        calibrationStart = nil
        calibrationSamples.removeAll(keepingCapacity: true)
        baselineGravity = nil
        completedRepetitions = 0
        sawRotation = false
    }

    public mutating func ingest(_ sample: MotionSample) -> Snapshot {
        if phase == .completed { return snapshot() }
        if phase == .calibrating { return calibrate(with: sample) }

        let angle = baselineGravity?.angle(to: sample.gravity) ?? 0
        sawRotation = sawRotation || sample.rotationRate >= configuration.minimumRotationRate

        switch phase {
        case .ready:
            if angle >= configuration.awayAngle, sawRotation {
                phase = .movingAway
            }
        case .movingAway:
            phase = .returning
        case .returning:
            if angle <= configuration.returnAngle {
                completedRepetitions += 1
                sawRotation = false
                phase = completedRepetitions >= targetRepetitions ? .completed : .ready
            }
        case .calibrating, .completed:
            break
        }
        return snapshot()
    }

    private mutating func calibrate(with sample: MotionSample) -> Snapshot {
        if calibrationStart == nil { calibrationStart = sample.timestamp }
        calibrationSamples.append(sample.gravity)
        let elapsed = sample.timestamp - (calibrationStart ?? sample.timestamp)
        guard elapsed >= configuration.calibrationDuration,
              calibrationSamples.count >= configuration.minimumCalibrationSamples else {
            return snapshot(calibrationProgress: min(1, elapsed / configuration.calibrationDuration))
        }

        let count = Double(calibrationSamples.count)
        baselineGravity = MotionVector(
            x: calibrationSamples.reduce(0) { $0 + $1.x } / count,
            y: calibrationSamples.reduce(0) { $0 + $1.y } / count,
            z: calibrationSamples.reduce(0) { $0 + $1.z } / count
        )
        phase = .ready
        return snapshot()
    }

    private func snapshot(calibrationProgress: Double = 0) -> Snapshot {
        Snapshot(
            phase: phase,
            completedRepetitions: completedRepetitions,
            targetRepetitions: targetRepetitions,
            calibrationProgress: calibrationProgress
        )
    }
}
