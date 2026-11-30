import SwiftUI

@main
struct ActiivWatchApp: App {
    @State private var model = ActiivModel()

    var body: some Scene {
        WindowGroup {
            RootView(model: model)
                .task {
                    model.applyLaunchFixtureIfNeeded()
                    await model.refreshRemindersOnLaunch()
                }
        }
    }
}
