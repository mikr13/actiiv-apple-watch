import CoreMotion
import Foundation

struct ActivityGate {
    private let activityManager = CMMotionActivityManager()
    private let pedometer = CMPedometer()

    func recentEvidence(now: Date = Date()) async -> ActivityEvidence? {
#if targetEnvironment(simulator)
        return nil
#else
        let start = now.addingTimeInterval(-10 * 60)
        async let activity = latestActivity(from: start, to: now)
        async let steps = recentSteps(from: start, to: now)
        guard let motion = await activity else { return nil }
        return ActivityEvidence(
            kind: motion.kind,
            confidence: motion.confidence,
            recentSteps: await steps
        )
#endif
    }

    private func latestActivity(from start: Date, to end: Date) async -> (kind: ActivityKind, confidence: ActivityConfidence)? {
        guard CMMotionActivityManager.isActivityAvailable() else { return nil }
        return await withCheckedContinuation { continuation in
            activityManager.queryActivityStarting(from: start, to: end, to: .main) { activities, _ in
                guard let activity = activities?.last else {
                    continuation.resume(returning: nil)
                    return
                }
                continuation.resume(returning: (
                    kind: kind(for: activity),
                    confidence: confidence(for: activity.confidence)
                ))
            }
        }
    }

    private func recentSteps(from start: Date, to end: Date) async -> Int {
        guard CMPedometer.isStepCountingAvailable() else { return 0 }
        return await withCheckedContinuation { continuation in
            pedometer.queryPedometerData(from: start, to: end) { data, _ in
                continuation.resume(returning: data?.numberOfSteps.intValue ?? 0)
            }
        }
    }

    private func kind(for activity: CMMotionActivity) -> ActivityKind {
        if activity.automotive { return .automotive }
        if activity.cycling { return .cycling }
        if activity.running { return .running }
        if activity.walking { return .walking }
        if activity.stationary { return .stationary }
        return .unknown
    }

    private func confidence(for confidence: CMMotionActivityConfidence) -> ActivityConfidence {
        switch confidence {
        case .high: .high
        case .medium: .medium
        default: .low
        }
    }
}
