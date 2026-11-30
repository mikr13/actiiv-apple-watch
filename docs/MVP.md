# Actiiv MVP

## User loop

1. Choose a 25, 45, or 60 minute interval and an awake-hours window.
2. Start the routine and grant notification permission.
3. When the reminder fires, open Actiiv and complete the seven-movement circuit.
4. Manually confirm neck turns, neck side bends, seated back twists, and seated sit-ups.
5. Let the Watch verify five shoulder circles and the calibrated overhead reach.
6. Actiiv records each movement locally and schedules the next interval after the final step.

## Acceptance criteria

- Starting a routine schedules exactly one local notification.
- Changing the interval while a routine is active replaces the pending reminder.
- Changing awake hours while active moves an overnight reminder to the next valid start.
- Quiet hours support daytime and overnight windows using Calendar-aware calculations.
- Small wrist movements do not complete a stretch.
- A shoulder-circle repetition requires a large rotational arc and a return near neutral.
- A calibrated overhead wrist arc followed by a stable hold completes once.
- Dropping the wrist during the hold resets hold progress.
- Cancelling an active attempt does not record credit or move the timer.
- Each successful step creates one timestamped manual or `watchMotion` record.
- Only completion of all seven movements schedules the next reminder.
- The primary exercise UI is glanceable; detailed technique and verification limits are progressively disclosed through **How to**.
- VoiceOver receives useful labels for status, progress, and controls.

## Physical-device validation still required

The detector's unit tests use synthetic vectors. Real-device calibration must measure false positives and false negatives across:

- left and right wrist settings;
- different Watch orientations and band tightness;
- different seated postures and mobility ranges;
- partial raises, ordinary desk gestures, standing up, and walking;
- repeated sessions and sensor drift.

The next milestone should add an opt-in developer calibration screen that logs bounded derived values—angle, rotation magnitude, phase, and result—without retaining raw motion traces or personal identifiers.
