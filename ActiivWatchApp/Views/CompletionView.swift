import SwiftUI

struct CompletionView: View {
    let model: ActiivModel

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .font(.largeTitle)
                .foregroundStyle(.green)
                .accessibilityHidden(true)

            Text("Circuit complete")
                .font(.headline)
                .accessibilityIdentifier("completion.title")

            Text("\(model.exercises.count) movements saved")
                .font(.caption)

            if let nextMessage {
                Text(nextMessage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button("Done") {
                model.returnHome()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(.horizontal, 10)
        .navigationBarBackButtonHidden(true)
        .accessibilityElement(children: .contain)
        .sensoryFeedback(.success, trigger: model.screen == .completed)
    }

    private var nextMessage: String? {
        if model.routineEnabled, let nextReminderAt = model.nextReminderAt {
            return "Next: \(nextReminderAt.formatted(.dateTime.weekday(.abbreviated).hour().minute()))"
        }
        return nil
    }
}
