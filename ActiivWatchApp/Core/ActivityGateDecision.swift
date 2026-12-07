import Foundation

public enum ActivityKind: String, Codable, Equatable, Sendable {
    case stationary
    case walking
    case running
    case cycling
    case automotive
    case unknown
}

public enum ActivityConfidence: Int, Codable, Equatable, Sendable {
    case low
    case medium
    case high
}

public struct ActivityEvidence: Equatable, Sendable {
    public let kind: ActivityKind
    public let confidence: ActivityConfidence
    public let recentSteps: Int

    public init(kind: ActivityKind, confidence: ActivityConfidence, recentSteps: Int) {
        self.kind = kind
        self.confidence = confidence
        self.recentSteps = recentSteps
    }
}

public enum ActivityGateDecision: Equatable, Sendable {
    case remind
    case skipActive
    case deferDriving(minutes: Int)

    public static func evaluate(
        _ evidence: ActivityEvidence?,
        activeStepThreshold: Int = 100
    ) -> ActivityGateDecision {
        guard let evidence else { return .remind }

        if evidence.kind == .automotive, evidence.confidence != .low {
            return .deferDriving(minutes: 30)
        }

        if [.walking, .running, .cycling].contains(evidence.kind),
           evidence.confidence != .low {
            return .skipActive
        }

        if evidence.recentSteps >= activeStepThreshold {
            return .skipActive
        }

        return .remind
    }
}
