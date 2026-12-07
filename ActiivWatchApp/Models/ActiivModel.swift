import Foundation
import Observation

@MainActor
@Observable
final class ActiivModel {
    enum Screen: Equatable {
        case home
        case active
        case schedule
        case completed
    }

    var screen: Screen = .home
    var routineEnabled: Bool
    var intervalMinutes: Int
    var attentionModeEnabled: Bool {
        didSet { attentionModeChanged() }
    }
    var activityGateEnabled: Bool {
        didSet { activityGateChanged() }
    }
    var activeStartHour: Int {
        didSet { scheduleSettingsChanged() }
    }
    var activeEndHour: Int {
        didSet { scheduleSettingsChanged() }
    }
    var nextReminderAt: Date?
    var completions: [CompletionRecord]
    var currentExerciseIndex = 0
    var completedExerciseIDs: Set<String> = []
    var detectorSnapshot = StretchDetector.Snapshot.initial
    var rotationSnapshot = RotationRepDetector.Snapshot.initial(targetRepetitions: 5)
    var errorMessage: String?

    let exercises = StretchExercise.hourlyCircuit

    @ObservationIgnored private let motionTracker: MotionTracker
    @ObservationIgnored private let scheduler: ReminderScheduler
    @ObservationIgnored private let store: CompletionStore
    @ObservationIgnored private let activityGate: ActivityGate
    @ObservationIgnored private let hapticCoach: HapticCoach
    @ObservationIgnored private var stretchDetector = StretchDetector()
    @ObservationIgnored private var rotationDetector = RotationRepDetector(targetRepetitions: 5)
    @ObservationIgnored private var isFinishingExercise = false
    @ObservationIgnored private var hasFinishedInitialization = false
    @ObservationIgnored private var appliedLaunchFixture = false

    init() {
        let store: CompletionStore
        if ProcessInfo.processInfo.arguments.contains("--ui-testing"),
           let testDefaults = UserDefaults(suiteName: "ActiivUITesting") {
            testDefaults.removePersistentDomain(forName: "ActiivUITesting")
            store = CompletionStore(defaults: testDefaults)
        } else {
            store = CompletionStore()
        }
        motionTracker = MotionTracker()
        scheduler = ReminderScheduler()
        activityGate = ActivityGate()
        hapticCoach = HapticCoach()
        self.store = store
        routineEnabled = store.routineEnabled
        intervalMinutes = store.intervalMinutes
        attentionModeEnabled = store.attentionModeEnabled
        activityGateEnabled = store.activityGateEnabled
        activeStartHour = store.activeStartHour
        activeEndHour = store.activeEndHour
        nextReminderAt = store.nextReminderAt
        completions = store.completions
        hasFinishedInitialization = true
        publishWidgetStatus()
    }

    init(
        motionTracker: MotionTracker,
        scheduler: ReminderScheduler,
        store: CompletionStore
    ) {
        self.motionTracker = motionTracker
        self.scheduler = scheduler
        activityGate = ActivityGate()
        hapticCoach = HapticCoach()
        self.store = store
        routineEnabled = store.routineEnabled
        intervalMinutes = store.intervalMinutes
        attentionModeEnabled = store.attentionModeEnabled
        activityGateEnabled = store.activityGateEnabled
        activeStartHour = store.activeStartHour
        activeEndHour = store.activeEndHour
        nextReminderAt = store.nextReminderAt
        completions = store.completions
        hasFinishedInitialization = true
        publishWidgetStatus()
    }

    var currentExercise: StretchExercise {
        exercises[min(currentExerciseIndex, exercises.count - 1)]
    }

    var todayCount: Int {
        completions.filter { Calendar.current.isDateInToday($0.completedAt) }.count
    }

    var isOverdue: Bool {
        guard routineEnabled, let nextReminderAt else { return false }
        return nextReminderAt <= Date()
    }

    var schedule: DailySchedule {
        DailySchedule(startHour: activeStartHour, endHour: activeEndHour)
    }

    var scheduleSummary: String {
        "\(hourLabel(activeStartHour))–\(hourLabel(activeEndHour))"
    }

    var circuitProgress: String {
        "\(min(currentExerciseIndex + 1, exercises.count)) of \(exercises.count)"
    }

    func applyLaunchFixtureIfNeeded() {
        guard !appliedLaunchFixture else { return }
        appliedLaunchFixture = true
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("--ui-test-circuit") {
            currentExerciseIndex = 0
            completedExerciseIDs = []
            screen = .active
        }
        if arguments.contains("--ui-test-sensor") {
            currentExerciseIndex = 2
            completedExerciseIDs = []
            screen = .active
        }
        if let indexArgument = arguments.first(where: { $0.hasPrefix("--ui-test-exercise=") }),
           let index = Int(indexArgument.split(separator: "=").last ?? ""),
           exercises.indices.contains(index) {
            currentExerciseIndex = index
            completedExerciseIDs = []
            screen = .active
        }
        if arguments.contains("--ui-test-guidance") {
            currentExerciseIndex = 0
            completedExerciseIDs = []
            screen = .active
        }
        if arguments.contains("--ui-test-schedule") {
            screen = .schedule
        }
        if arguments.contains("--ui-test-smart-settings") {
            screen = .schedule
        }
        if arguments.contains("--ui-test-interval-120") {
            intervalMinutes = 120
        }
        if arguments.contains("--ui-test-completed") {
            screen = .completed
        }
    }

    func refreshRemindersOnLaunch() async {
        guard routineEnabled,
              !ProcessInfo.processInfo.arguments.contains("--ui-testing") else { return }

        let status = await scheduler.authorizationStatus()
        guard status == .authorized || status == .provisional else {
            errorMessage = "Notifications are off. Enable them in Settings to receive movement prompts."
            return
        }
        await scheduleNextReminders()
    }

    func setInterval(_ minutes: Int) {
        intervalMinutes = minutes
        store.intervalMinutes = minutes
        guard routineEnabled else { return }
        Task { await scheduleNextReminders() }
    }

    func enableRoutine() async {
        do {
            let authorized = try await scheduler.requestAuthorization()
            guard authorized else {
                errorMessage = "Notifications are off. Enable them in Settings to receive movement prompts."
                return
            }
            routineEnabled = true
            store.routineEnabled = true
            await scheduleNextReminders()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func disableRoutine() {
        motionTracker.stop()
        Task { await scheduler.cancel() }
        routineEnabled = false
        nextReminderAt = nil
        store.routineEnabled = false
        store.nextReminderAt = nil
        store.plannedReminderDates = []
        publishWidgetStatus()
        screen = .home
    }

    func beginCircuit() {
        currentExerciseIndex = 0
        completedExerciseIDs = []
        errorMessage = nil
        screen = .active
        hapticCoach.startCircuit()
        prepareCurrentExercise()
    }

    func markManualExerciseDone() {
        guard currentExercise.verification == .manual else { return }
        completeCurrentExercise(verification: .selfConfirmed)
    }

    func retrySensorExercise() {
        hapticCoach.retry()
        prepareCurrentExercise()
    }

    func simulateSensorCompletion() {
#if DEBUG
        guard currentExercise.verification != .manual else { return }
        completeCurrentExercise(verification: .watchMotion)
#endif
    }

    func cancelCircuit() {
        motionTracker.stop()
        hapticCoach.cancelCircuit()
        screen = .home
    }

    func reminderHandledWithoutCircuit() {
        guard routineEnabled else { return }
        Task { await scheduleNextReminders() }
    }

    func returnHome() {
        screen = .home
    }

    private func prepareCurrentExercise() {
        motionTracker.stop()
        errorMessage = nil
        isFinishingExercise = false

        switch currentExercise.verification {
        case .manual:
            break
        case .overheadHold:
            stretchDetector.reset()
            detectorSnapshot = .initial
            startMotionTracking()
        case .armCircles(let repetitions):
            rotationDetector = RotationRepDetector(targetRepetitions: repetitions)
            rotationSnapshot = .initial(targetRepetitions: repetitions)
            startMotionTracking()
        }
    }

    private func startMotionTracking() {
        if ProcessInfo.processInfo.arguments.contains("--ui-testing") {
            return
        }
        do {
            try motionTracker.start { [weak self] sample in
                self?.handle(sample)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func handle(_ sample: MotionSample) {
        guard !isFinishingExercise else { return }
        switch currentExercise.verification {
        case .manual:
            return
        case .overheadHold:
            detectorSnapshot = stretchDetector.ingest(sample)
            guard detectorSnapshot.phase == .completed else { return }
        case .armCircles:
            rotationSnapshot = rotationDetector.ingest(sample)
            guard rotationSnapshot.phase == .completed else { return }
        }
        completeCurrentExercise(verification: .watchMotion)
    }

    private func completeCurrentExercise(verification: CompletionRecord.Verification) {
        guard !isFinishingExercise else { return }
        isFinishingExercise = true
        motionTracker.stop()

        let exercise = currentExercise
        completedExerciseIDs.insert(exercise.id)
        completions.insert(
            CompletionRecord(
                id: UUID(),
                exerciseID: exercise.id,
                completedAt: Date(),
                verification: verification
            ),
            at: 0
        )
        store.completions = completions

        if currentExerciseIndex + 1 < exercises.count {
            currentExerciseIndex += 1
            hapticCoach.nextExercise()
            prepareCurrentExercise()
        } else {
            finishCircuit()
        }
    }

    private func finishCircuit() {
        motionTracker.stop()
        hapticCoach.finishCircuit()
        screen = .completed
        if routineEnabled {
            Task { await scheduleNextReminders() }
        }
    }

    private func scheduleSettingsChanged() {
        guard hasFinishedInitialization else { return }
        store.activeStartHour = activeStartHour
        store.activeEndHour = activeEndHour
        guard routineEnabled else { return }
        Task { await scheduleNextReminders() }
    }

    private func attentionModeChanged() {
        guard hasFinishedInitialization else { return }
        store.attentionModeEnabled = attentionModeEnabled
        guard routineEnabled else { return }
        Task { await scheduleNextReminders() }
    }

    private func activityGateChanged() {
        guard hasFinishedInitialization else { return }
        store.activityGateEnabled = activityGateEnabled
    }

    private func scheduleNextReminders() async {
        var dates = schedule.reminderDates(
            after: Date(),
            intervalMinutes: intervalMinutes,
            limit: ReminderPlan.maximumOccurrences
        )
        if activityGateEnabled {
            let evidence = await activityGate.recentEvidence()
            switch ActivityGateDecision.evaluate(evidence) {
            case .skipActive:
                dates = Array(dates.dropFirst())
            case .deferDriving(let minutes):
                if let first = dates.first {
                    dates[0] = first.addingTimeInterval(TimeInterval(minutes * 60))
                }
            case .remind:
                break
            }
        }
        do {
            try await scheduler.schedule(
                at: dates,
                schedule: schedule,
                attentionMode: attentionModeEnabled
            )
            nextReminderAt = dates.first
            store.nextReminderAt = dates.first
            store.plannedReminderDates = dates
            publishWidgetStatus()
            BackgroundRefreshScheduler.scheduleActivityCheck(before: dates.first)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func hourLabel(_ hour: Int) -> String {
        let date = Calendar.current.date(from: DateComponents(hour: hour)) ?? Date()
        return date.formatted(date: .omitted, time: .shortened)
    }

    private func publishWidgetStatus() {
        WidgetStatusPublisher.publish(
            routineEnabled: routineEnabled,
            nextReminderAt: nextReminderAt
        )
    }
}
