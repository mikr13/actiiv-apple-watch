import Foundation

struct CompletionRecord: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let exerciseID: String
    let completedAt: Date
    let verification: Verification

    enum Verification: String, Codable, Sendable {
        case watchMotion
        case selfConfirmed
    }
}
