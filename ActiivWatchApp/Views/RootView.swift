import SwiftUI

struct RootView: View {
    let model: ActiivModel

    var body: some View {
        NavigationStack {
            switch model.screen {
            case .home:
                HomeView(model: model)
            case .active:
                ActiveStretchView(model: model)
            case .schedule:
                ScheduleView(model: model)
            case .completed:
                CompletionView(model: model)
            }
        }
        .alert("Actiiv needs attention", isPresented: errorBinding) {
            Button("OK", role: .cancel) {
                model.errorMessage = nil
            }
        } message: {
            Text(model.errorMessage ?? "Unknown error")
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { model.errorMessage != nil },
            set: { isPresented in
                if !isPresented { model.errorMessage = nil }
            }
        )
    }
}
