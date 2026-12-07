import SwiftUI

@main
struct ActiivWatchApp: App {
#if os(watchOS)
    @WKApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
#endif
    @State private var model = ActiivModel()

    var body: some Scene {
        WindowGroup {
            RootView(model: model)
                .task {
                    model.applyLaunchFixtureIfNeeded()
                    await model.refreshRemindersOnLaunch()
                }
                .onReceive(NotificationCenter.default.publisher(for: .actiivStartCircuit)) { _ in
                    model.beginCircuit()
                }
                .onReceive(NotificationCenter.default.publisher(for: .actiivReminderHandled)) { _ in
                    model.reminderHandledWithoutCircuit()
                }
        }
    }
}
