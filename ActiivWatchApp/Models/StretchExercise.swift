import Foundation

struct StretchExercise: Identifiable, Equatable, Sendable {
    enum Motion: Equatable, Sendable {
        case neckTurns
        case neckSideBends
        case shoulderCircles
        case overheadReach
        case seatedTwists
        case chairSquats
        case seatedSitUps

        var duration: TimeInterval {
            switch self {
            case .shoulderCircles: 2.4
            case .overheadReach, .chairSquats, .seatedSitUps: 3.0
            default: 2.6
            }
        }

        var previewPhase: Double {
            switch self {
            case .neckTurns, .neckSideBends, .seatedTwists: 0.25
            case .shoulderCircles: 0.12
            case .overheadReach, .chairSquats, .seatedSitUps: 0.5
            }
        }
    }

    enum Verification: Equatable, Sendable {
        case manual
        case overheadHold
        case armCircles(repetitions: Int)

        var label: String {
            switch self {
            case .manual: "Manual check"
            case .overheadHold, .armCircles: "Watch verified"
            }
        }
    }

    let id: String
    let title: String
    let cue: String
    let motion: Motion
    let steps: [String]
    let verificationNote: String
    let verification: Verification

    static let neckTurns = StretchExercise(
        id: "neck-turns",
        title: "Neck Turns",
        cue: "3× each side",
        motion: .neckTurns,
        steps: [
            "Sit tall and relax your shoulders.",
            "Turn only as far as comfortable; do not force the movement.",
            "Complete three slow turns to each side."
        ],
        verificationNote: "Head motion is not measured. Confirm this one yourself.",
        verification: .manual
    )

    static let neckSideBends = StretchExercise(
        id: "neck-side-bends",
        title: "Neck Side Bends",
        cue: "Hold 5 sec ×2",
        motion: .neckSideBends,
        steps: [
            "Keep both shoulders relaxed and level.",
            "Hold each side for a slow count of five.",
            "Repeat twice on each side."
        ],
        verificationNote: "Neck motion is not measured. Confirm this one yourself.",
        verification: .manual
    )

    static let armCircles = StretchExercise(
        id: "arm-circles",
        title: "Shoulder Circles",
        cue: "5 slow circles",
        motion: .shoulderCircles,
        steps: [
            "Rest your watch wrist briefly for calibration.",
            "Extend the watch arm comfortably.",
            "Make five slow, complete circles."
        ],
        verificationNote: "Actiiv counts your watch wrist’s circles, not your shoulder form.",
        verification: .armCircles(repetitions: 5)
    )

    static let overheadReach = StretchExercise(
        id: "overhead-reach",
        title: "Overhead Reach",
        cue: "Reach & hold",
        motion: .overheadReach,
        steps: [
            "Rest your watch wrist on your lap for calibration.",
            "Interlock your fingers with palms facing away.",
            "Raise both hands above your head and hold steady."
        ],
        verificationNote: "Actiiv verifies your watch wrist’s reach and hold.",
        verification: .overheadHold
    )

    static let torsoTwists = StretchExercise(
        id: "torso-twists",
        title: "Seated Back Twists",
        cue: "3× each side",
        motion: .seatedTwists,
        steps: [
            "Keep both feet flat and sit tall.",
            "Rotate from your upper back without forcing the range.",
            "Pause briefly on each side."
        ],
        verificationNote: "Back rotation is not measured. Confirm this one yourself.",
        verification: .manual
    )

    static let seatedSitUps = StretchExercise(
        id: "seated-sit-ups",
        title: "Seated Sit-Ups",
        cue: "5 controlled reps",
        motion: .seatedSitUps,
        steps: [
            "Use a stable chair without wheels if possible.",
            "Brace your core and keep the movement small and controlled.",
            "Stop if you feel pain or dizziness."
        ],
        verificationNote: "This movement is self-confirmed.",
        verification: .manual
    )

    static let chairSquats = StretchExercise(
        id: "chair-squats",
        title: "Chair Squats",
        cue: "5 slow reps",
        motion: .chairSquats,
        steps: [
            "Use a stable chair without wheels.",
            "Sit back until you lightly touch the chair, then stand tall.",
            "Keep your knees comfortable and stop if you feel pain."
        ],
        verificationNote: "Leg position is not measured. Confirm this one yourself.",
        verification: .manual
    )

    static let hourlyCircuit: [StretchExercise] = [
        .neckTurns,
        .neckSideBends,
        .armCircles,
        .overheadReach,
        .torsoTwists,
        .chairSquats,
        .seatedSitUps
    ]
}
