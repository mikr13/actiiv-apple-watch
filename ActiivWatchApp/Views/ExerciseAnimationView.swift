import SwiftUI

struct ExerciseAnimationView: View {
    let motion: StretchExercise.Motion
    var height: CGFloat = 84

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18)
                .fill(.orange.opacity(0.08))

            TimelineView(
                .animation(
                    minimumInterval: 1.0 / 20.0,
                    paused: shouldPause
                )
            ) { context in
                ExerciseFigure(
                    motion: motion,
                    phase: shouldPause ? motion.previewPhase : phase(at: context.date)
                )
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }

    private var shouldPause: Bool {
        reduceMotion
            || scenePhase != .active
            || ProcessInfo.processInfo.arguments.contains("--ui-test-static-animation")
    }

    private func phase(at date: Date) -> Double {
        let elapsed = date.timeIntervalSinceReferenceDate
        return elapsed.truncatingRemainder(dividingBy: motion.duration) / motion.duration
    }
}

private struct ExerciseFigure: View {
    let motion: StretchExercise.Motion
    let phase: Double

    var body: some View {
        Canvas { context, size in
            var artist = FigureArtist(context: context, size: size)
            artist.draw(motion: motion, phase: phase)
        }
    }
}

private struct FigureArtist {
    private var context: GraphicsContext
    private let size: CGSize
    private let origin: CGPoint
    private let side: CGFloat
    private let figure = Color.orange
    private let furniture = Color.secondary.opacity(0.45)

    init(context: GraphicsContext, size: CGSize) {
        self.context = context
        self.size = size
        side = min(size.width, size.height)
        origin = CGPoint(
            x: (size.width - side) / 2,
            y: (size.height - side) / 2
        )
    }

    mutating func draw(motion: StretchExercise.Motion, phase: Double) {
        let wave = CGFloat(sin(phase * .pi * 2))

        switch motion {
        case .neckTurns:
            drawFrontChair()
            drawFrontBody(headCenter: point(0.5, 0.22))
            let noseEnd = point(0.5 + (0.11 * wave), 0.22)
            line([point(0.5, 0.22), noseEnd], color: figure, width: 0.032)
        case .neckSideBends:
            drawFrontChair()
            let head = point(0.5 + (0.1 * wave), 0.22 + (0.018 * abs(wave)))
            drawFrontBody(headCenter: head)
        case .shoulderCircles:
            drawFrontChair()
            drawFrontBody(headCenter: point(0.5, 0.22), drawsArms: false)
            drawCirclingArms(phase: phase)
        case .overheadReach:
            drawFrontChair()
            drawFrontBody(headCenter: point(0.5, 0.22), drawsArms: false)
            drawOverheadArms(phase: phase)
        case .seatedTwists:
            drawFrontChair()
            drawTwistingBody(wave: wave)
        case .chairSquats:
            drawChairSquat(phase: phase)
        case .seatedSitUps:
            drawSideSitUp(phase: phase)
        }
    }

    private mutating func drawFrontChair() {
        line([point(0.28, 0.72), point(0.72, 0.72)], color: furniture, width: 0.035)
        line([point(0.32, 0.72), point(0.29, 0.94)], color: furniture, width: 0.035)
        line([point(0.68, 0.72), point(0.71, 0.94)], color: furniture, width: 0.035)
    }

    private mutating func drawFrontBody(headCenter: CGPoint, drawsArms: Bool = true) {
        circle(center: headCenter, radius: 0.075, color: figure)
        line([point(0.5, 0.31), point(0.5, 0.63)], color: figure)
        line([point(0.4, 0.4), point(0.6, 0.4)], color: figure)
        if drawsArms {
            line([point(0.4, 0.4), point(0.33, 0.58), point(0.38, 0.67)], color: figure)
            line([point(0.6, 0.4), point(0.67, 0.58), point(0.62, 0.67)], color: figure)
        }
        drawFrontLegs()
        line([point(0.5, 0.31), headCenter], color: figure, width: 0.025)
    }

    private mutating func drawFrontLegs() {
        line([point(0.5, 0.63), point(0.39, 0.74), point(0.36, 0.92)], color: figure)
        line([point(0.5, 0.63), point(0.61, 0.74), point(0.64, 0.92)], color: figure)
        line([point(0.3, 0.92), point(0.36, 0.92)], color: figure)
        line([point(0.64, 0.92), point(0.7, 0.92)], color: figure)
    }

    private mutating func drawCirclingArms(phase: Double) {
        let angle = (-Double.pi / 2) + (phase * Double.pi * 2)
        let leftShoulder = point(0.42, 0.4)
        let rightShoulder = point(0.58, 0.4)
        drawRotatingArm(shoulder: leftShoulder, angle: angle)
        drawRotatingArm(shoulder: rightShoulder, angle: .pi - angle)
    }

    private mutating func drawRotatingArm(shoulder: CGPoint, angle: Double) {
        let elbow = CGPoint(
            x: shoulder.x + (CGFloat(cos(angle)) * side * 0.14),
            y: shoulder.y + (CGFloat(sin(angle)) * side * 0.14)
        )
        let hand = CGPoint(
            x: shoulder.x + (CGFloat(cos(angle)) * side * 0.27),
            y: shoulder.y + (CGFloat(sin(angle)) * side * 0.27)
        )
        line([shoulder, elbow, hand], color: figure)
        circle(center: hand, radius: 0.022, color: figure, filled: true)
    }

    private mutating func drawOverheadArms(phase: Double) {
        let lift = 0.5 - (0.5 * cos(phase * .pi * 2))
        let leftShoulder = point(0.42, 0.4)
        let rightShoulder = point(0.58, 0.4)
        let leftHand = interpolate(from: point(0.28, 0.64), to: point(0.48, 0.05), amount: lift)
        let rightHand = interpolate(from: point(0.72, 0.64), to: point(0.52, 0.05), amount: lift)
        let leftElbow = interpolate(from: point(0.34, 0.52), to: point(0.39, 0.22), amount: lift)
        let rightElbow = interpolate(from: point(0.66, 0.52), to: point(0.61, 0.22), amount: lift)
        line([leftShoulder, leftElbow, leftHand], color: figure)
        line([rightShoulder, rightElbow, rightHand], color: figure)
        line([leftHand, rightHand], color: figure, width: 0.025)
    }

    private mutating func drawTwistingBody(wave: CGFloat) {
        let shift = 0.075 * wave
        let head = point(0.5 + (shift * 0.6), 0.22)
        circle(center: head, radius: 0.075, color: figure)
        line([point(0.5, 0.63), point(0.5 + shift, 0.39), head], color: figure)
        let leftShoulder = point(0.39 + shift, 0.4)
        let rightShoulder = point(0.61 + shift, 0.4)
        line([leftShoulder, rightShoulder], color: figure)
        let hands = point(0.5 + (0.13 * wave), 0.52)
        line([leftShoulder, hands, rightShoulder], color: figure)
        circle(center: hands, radius: 0.022, color: figure, filled: true)
        drawFrontLegs()
    }

    private mutating func drawSideSitUp(phase: Double) {
        let lean = CGFloat(0.5 - (0.5 * cos(phase * .pi * 2)))
        line([point(0.32, 0.7), point(0.73, 0.7)], color: furniture, width: 0.035)
        line([point(0.73, 0.42), point(0.73, 0.92)], color: furniture, width: 0.035)
        line([point(0.38, 0.7), point(0.37, 0.94)], color: furniture, width: 0.035)

        let hip = point(0.57, 0.66)
        let shoulder = point(0.55 + (0.18 * lean), 0.39 + (0.09 * lean))
        let head = point(0.54 + (0.23 * lean), 0.23 + (0.12 * lean))
        circle(center: head, radius: 0.075, color: figure)
        line([hip, shoulder, head], color: figure)
        line([shoulder, point(0.45 + (0.16 * lean), 0.5 + (0.06 * lean)), point(0.57, 0.54)], color: figure)
        line([hip, point(0.38, 0.7), point(0.36, 0.91)], color: figure)
        line([point(0.3, 0.91), point(0.36, 0.91)], color: figure)
    }

    private mutating func drawChairSquat(phase: Double) {
        let rise = CGFloat(0.5 - (0.5 * cos(phase * .pi * 2)))
        line([point(0.3, 0.7), point(0.7, 0.7)], color: furniture, width: 0.035)
        line([point(0.7, 0.43), point(0.7, 0.93)], color: furniture, width: 0.035)
        line([point(0.34, 0.7), point(0.33, 0.94)], color: furniture, width: 0.035)

        let hip = interpolate(from: point(0.53, 0.65), to: point(0.48, 0.48), amount: Double(rise))
        let shoulder = interpolate(from: point(0.5, 0.4), to: point(0.48, 0.27), amount: Double(rise))
        let head = interpolate(from: point(0.49, 0.24), to: point(0.48, 0.12), amount: Double(rise))
        let knee = interpolate(from: point(0.36, 0.72), to: point(0.48, 0.69), amount: Double(rise))
        let foot = point(0.48, 0.92)
        let hands = interpolate(from: point(0.3, 0.48), to: point(0.32, 0.42), amount: Double(rise))

        circle(center: head, radius: 0.075, color: figure)
        line([head, shoulder, hip], color: figure)
        line([shoulder, hands], color: figure)
        line([hip, knee, foot], color: figure)
        line([point(0.42, 0.92), foot], color: figure)
    }

    private func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        CGPoint(x: origin.x + (x * side), y: origin.y + (y * side))
    }

    private func interpolate(from: CGPoint, to: CGPoint, amount: Double) -> CGPoint {
        let amount = CGFloat(amount)
        return CGPoint(
            x: from.x + ((to.x - from.x) * amount),
            y: from.y + ((to.y - from.y) * amount)
        )
    }

    private mutating func line(
        _ points: [CGPoint],
        color: Color,
        width: CGFloat = 0.04
    ) {
        guard let first = points.first else { return }
        var path = Path()
        path.move(to: first)
        for point in points.dropFirst() {
            path.addLine(to: point)
        }
        context.stroke(
            path,
            with: .color(color),
            style: StrokeStyle(
                lineWidth: side * width,
                lineCap: .round,
                lineJoin: .round
            )
        )
    }

    private mutating func circle(
        center: CGPoint,
        radius: CGFloat,
        color: Color,
        filled: Bool = false
    ) {
        let rect = CGRect(
            x: center.x - (radius * side),
            y: center.y - (radius * side),
            width: radius * side * 2,
            height: radius * side * 2
        )
        let path = Path(ellipseIn: rect)
        if filled {
            context.fill(path, with: .color(color))
        } else {
            context.stroke(
                path,
                with: .color(color),
                style: StrokeStyle(lineWidth: side * 0.035)
            )
        }
    }
}
