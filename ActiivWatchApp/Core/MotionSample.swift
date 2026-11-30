import Foundation

public struct MotionVector: Equatable, Sendable {
    public let x: Double
    public let y: Double
    public let z: Double

    public init(x: Double, y: Double, z: Double) {
        self.x = x
        self.y = y
        self.z = z
    }

    public var magnitude: Double {
        sqrt((x * x) + (y * y) + (z * z))
    }

    public func angle(to other: MotionVector) -> Double {
        let denominator = magnitude * other.magnitude
        guard denominator > 0.000_001 else { return 0 }
        let cosine = min(1, max(-1, ((x * other.x) + (y * other.y) + (z * other.z)) / denominator))
        return acos(cosine) * 180 / .pi
    }
}

public struct MotionSample: Equatable, Sendable {
    public let timestamp: TimeInterval
    public let gravity: MotionVector
    public let rotationRate: Double

    public init(timestamp: TimeInterval, gravity: MotionVector, rotationRate: Double) {
        self.timestamp = timestamp
        self.gravity = gravity
        self.rotationRate = rotationRate
    }
}
