import CoreMotion
import Foundation

enum MotionTrackingError: LocalizedError {
    case unavailable

    var errorDescription: String? {
        switch self {
        case .unavailable:
            "Motion sensing is unavailable. Try again on a physical Apple Watch."
        }
    }
}

@MainActor
final class MotionTracker {
    private let manager = CMMotionManager()

    func start(onSample: @escaping @MainActor (MotionSample) -> Void) throws {
        guard manager.isDeviceMotionAvailable else {
            throw MotionTrackingError.unavailable
        }

        manager.deviceMotionUpdateInterval = 1 / 20
        manager.startDeviceMotionUpdates(to: .main) { motion, _ in
            guard let motion else { return }
            let rotation = motion.rotationRate
            let sample = MotionSample(
                timestamp: motion.timestamp,
                gravity: MotionVector(
                    x: motion.gravity.x,
                    y: motion.gravity.y,
                    z: motion.gravity.z
                ),
                rotationRate: sqrt(
                    (rotation.x * rotation.x) +
                    (rotation.y * rotation.y) +
                    (rotation.z * rotation.z)
                )
            )
            onSample(sample)
        }
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
    }
}
