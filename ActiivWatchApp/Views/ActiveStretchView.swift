import SwiftUI

struct ActiveStretchView: View {
    let model: ActiivModel
    @State private var showingGuidance = ProcessInfo.processInfo.arguments.contains("--ui-test-guidance")

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 5) {
                    ExerciseAnimationView(motion: model.currentExercise.motion)
                        .overlay(alignment: .topLeading) {
                            Text(model.circuitProgress)
                                .font(.caption2.monospacedDigit())
                                .foregroundStyle(.secondary)
                                .padding(7)
                                .accessibilityLabel("Exercise \(model.circuitProgress)")
                        }

                    Text(model.currentExercise.title)
                        .font(.headline)
                        .multilineTextAlignment(.center)
                        .accessibilityIdentifier("exercise.title")

                    Text(model.currentExercise.cue)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    verificationControl

                    Button("Stop circuit", role: .destructive) {
                        model.cancelCircuit()
                    }
                    .font(.caption)
                    .accessibilityIdentifier("exercise.stop")

                    Button("How to", systemImage: "info.circle") {
                        showingGuidance = true
                    }
                    .buttonStyle(.plain)
                    .font(.caption)
                    .padding(.top, 8)
                    .accessibilityIdentifier("exercise.how-to")
                    .id("exercise.secondary-actions")
                }
                .padding(.horizontal, 8)
            }
            .id(model.currentExercise.id)
            .onAppear {
                guard ProcessInfo.processInfo.arguments.contains("--ui-test-scroll-actions") else { return }
                DispatchQueue.main.async {
                    proxy.scrollTo("exercise.secondary-actions", anchor: .center)
                }
            }
        }
        .navigationTitle("")
        .navigationBarBackButtonHidden(true)
        .accessibilityIdentifier("exercise.screen")
        .sensoryFeedback(.selection, trigger: model.completedExerciseIDs.count)
        .sheet(isPresented: $showingGuidance) {
            ExerciseGuidanceView(exercise: model.currentExercise)
        }
    }

    @ViewBuilder
    private var verificationControl: some View {
        switch model.currentExercise.verification {
        case .manual:
            Button("Done", systemImage: "checkmark") {
                model.markManualExerciseDone()
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
            .accessibilityIdentifier("exercise.mark-done")
        case .overheadHold:
            SensorVerificationView(
                progress: overheadProgress,
                status: overheadStatus,
                value: "\(Int(overheadProgress * 100))%",
                retry: model.retrySensorExercise
            )
            simulatorCompletionButton
        case .armCircles(let repetitions):
            SensorVerificationView(
                progress: model.rotationSnapshot.progress,
                status: rotationStatus,
                value: "\(model.rotationSnapshot.completedRepetitions)/\(repetitions)",
                retry: model.retrySensorExercise
            )
            simulatorCompletionButton
        }
    }

    @ViewBuilder
    private var simulatorCompletionButton: some View {
#if targetEnvironment(simulator)
        if !ProcessInfo.processInfo.arguments.contains("--ui-test-hide-simulation") {
            Button("Simulate sensor pass", systemImage: "waveform.path.ecg") {
                model.simulateSensorCompletion()
            }
            .buttonStyle(.bordered)
            .accessibilityIdentifier("exercise.simulate-sensor")
        }
#else
        EmptyView()
#endif
    }

    private var overheadProgress: Double {
        switch model.detectorSnapshot.phase {
        case .calibrating: model.detectorSnapshot.progress * 0.2
        case .ready: 0.2
        case .reaching: min(0.7, 0.2 + (model.detectorSnapshot.angle / 140))
        case .holding: 0.7 + (model.detectorSnapshot.progress * 0.3)
        case .completed: 1
        }
    }

    private var overheadStatus: String {
        switch model.detectorSnapshot.phase {
        case .calibrating: "Keep wrist still"
        case .ready, .reaching: "Reach up"
        case .holding: "Hold"
        case .completed: "Verified"
        }
    }

    private var rotationStatus: String {
        switch model.rotationSnapshot.phase {
        case .calibrating: "Keep wrist still"
        case .ready: "Start circles"
        case .movingAway, .returning: "Keep circling"
        case .completed: "Verified"
        }
    }
}

private struct ExerciseSteps: View {
    let steps: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(Array(steps.enumerated()), id: \.element) { index, step in
                Text("\(index + 1). \(step)")
                    .font(.caption)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

private struct ExerciseGuidanceView: View {
    @Environment(\.dismiss) private var dismiss
    let exercise: StretchExercise

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 10) {
                    ExerciseAnimationView(motion: exercise.motion, height: 105)

                    ExerciseSteps(steps: exercise.steps)

                    Text(exercise.verificationNote)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 8)
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .accessibilityIdentifier("guidance.done")
                }
            }
            .accessibilityIdentifier("guidance.screen")
        }
    }
}

private struct SensorVerificationView: View {
    let progress: Double
    let status: String
    let value: String
    let retry: () -> Void

    var body: some View {
        VStack(spacing: 5) {
            HStack {
                Text(value)
                    .font(.headline.monospacedDigit())
                Spacer()
                Text(status)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(status)
            .accessibilityValue(value)

            ProgressView(value: progress)
                .tint(.orange)
                .animation(.easeInOut(duration: 0.2), value: progress)

            Button("Recalibrate", systemImage: "arrow.clockwise") {
                retry()
            }
            .buttonStyle(.plain)
            .font(.caption)
            .accessibilityIdentifier("exercise.recalibrate")
        }
    }
}
