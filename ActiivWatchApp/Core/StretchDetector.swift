import Foundation

public struct StretchDetector: Sendable {
    public enum Phase: Equatable, Sendable {
        case calibrating
        case ready
        case reaching
        case holding
        case completed
    }

    public struct Snapshot: Equatable, Sendable {
        public let phase: Phase
        public let progress: Double
        public let angle: Double

        public init(phase: Phase, progress: Double, angle: Double) {
            self.phase = phase
            self.progress = progress
            self.angle = angle
        }

        public static let initial = Snapshot(phase: .calibrating, progress: 0, angle: 0)
    }

    public struct Configuration: Equatable, Sendable {
        public var calibrationDuration: TimeInterval = 0.8
        public var minimumCalibrationSamples = 12
        public var movementAngle = 52.0
        public var holdAngle = 62.0
        public var resetAngle = 38.0
        public var minimumRotationRate = 0.45
        public var holdDuration: TimeInterval = 1.5

        public init() {}
    }

    private let configuration: Configuration
    private var phase: Phase = .calibrating
    private var calibrationStart: TimeInterval?
    private var calibrationSamples: [MotionVector] = []
    private var baselineGravity: MotionVector?
    private var sawIntentionalMotion = false
    private var holdStart: TimeInterval?

    public init(configuration: Configuration = Configuration()) {
        self.configuration = configuration
    }

    public mutating func reset() {
        phase = .calibrating
        calibrationStart = nil
        calibrationSamples.removeAll(keepingCapacity: true)
        baselineGravity = nil
        sawIntentionalMotion = false
        holdStart = nil
    }

    public mutating func ingest(_ sample: MotionSample) -> Snapshot {
        if phase == .completed {
            return Snapshot(phase: .completed, progress: 1, angle: currentAngle(for: sample))
        }

        if phase == .calibrating {
            return calibrate(with: sample)
        }

        let angle = currentAngle(for: sample)
        sawIntentionalMotion = sawIntentionalMotion || sample.rotationRate >= configuration.minimumRotationRate

        switch phase {
        case .ready:
            if angle >= configuration.movementAngle, sawIntentionalMotion {
                phase = .reaching
            }
        case .reaching:
            if angle >= configuration.holdAngle {
                phase = .holding
                holdStart = sample.timestamp
            } else if angle < configuration.resetAngle {
                phase = .ready
                sawIntentionalMotion = false
            }
        case .holding:
            guard angle >= configuration.movementAngle else {
                phase = .reaching
                holdStart = nil
                return Snapshot(phase: phase, progress: 0, angle: angle)
            }

            let elapsed = sample.timestamp - (holdStart ?? sample.timestamp)
            let progress = min(1, max(0, elapsed / configuration.holdDuration))
            if progress >= 1 {
                phase = .completed
            }
            return Snapshot(phase: phase, progress: progress, angle: angle)
        case .calibrating, .completed:
            break
        }

        return Snapshot(phase: phase, progress: 0, angle: angle)
    }

    private mutating func calibrate(with sample: MotionSample) -> Snapshot {
        if calibrationStart == nil {
            calibrationStart = sample.timestamp
        }
        calibrationSamples.append(sample.gravity)

        let elapsed = sample.timestamp - (calibrationStart ?? sample.timestamp)
        guard elapsed >= configuration.calibrationDuration,
              calibrationSamples.count >= configuration.minimumCalibrationSamples else {
            let progress = min(1, elapsed / configuration.calibrationDuration)
            return Snapshot(phase: .calibrating, progress: progress, angle: 0)
        }

        let count = Double(calibrationSamples.count)
        baselineGravity = MotionVector(
            x: calibrationSamples.reduce(0) { $0 + $1.x } / count,
            y: calibrationSamples.reduce(0) { $0 + $1.y } / count,
            z: calibrationSamples.reduce(0) { $0 + $1.z } / count
        )
        phase = .ready
        return Snapshot(phase: .ready, progress: 0, angle: 0)
    }

    private func currentAngle(for sample: MotionSample) -> Double {
        guard let baselineGravity else { return 0 }
        return baselineGravity.angle(to: sample.gravity)
    }
}
