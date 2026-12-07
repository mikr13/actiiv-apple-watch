#if os(watchOS)
import WatchKit

@MainActor
final class HapticCoach: NSObject, WKExtendedRuntimeSessionDelegate {
    private var runtimeSession: WKExtendedRuntimeSession?

    func startCircuit() {
        WKInterfaceDevice.current().play(.start)
        let session = WKExtendedRuntimeSession()
        session.delegate = self
        session.start()
        runtimeSession = session
    }

    func nextExercise() {
        WKInterfaceDevice.current().play(.directionUp)
    }

    func retry() {
        WKInterfaceDevice.current().play(.retry)
    }

    func finishCircuit() {
        WKInterfaceDevice.current().play(.success)
        stopRuntime()
    }

    func cancelCircuit() {
        WKInterfaceDevice.current().play(.stop)
        stopRuntime()
    }

    private func stopRuntime() {
        runtimeSession?.invalidate()
        runtimeSession = nil
    }

    nonisolated func extendedRuntimeSessionDidStart(_ extendedRuntimeSession: WKExtendedRuntimeSession) {}

    nonisolated func extendedRuntimeSessionWillExpire(_ extendedRuntimeSession: WKExtendedRuntimeSession) {}

    nonisolated func extendedRuntimeSession(
        _ extendedRuntimeSession: WKExtendedRuntimeSession,
        didInvalidateWith reason: WKExtendedRuntimeSessionInvalidationReason,
        error: Error?
    ) {}
}
#else
@MainActor
final class HapticCoach {
    func startCircuit() {}
    func nextExercise() {}
    func retry() {}
    func finishCircuit() {}
    func cancelCircuit() {}
}
#endif
