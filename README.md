# Actiiv for Apple Watch

Actiiv is an open-source watchOS movement-break companion. It schedules short chair-friendly movement circuits during configurable awake hours, guides each exercise with a compact SwiftUI animation, and records completion locally on the Watch.

Actiiv is designed for people who spend long stretches sitting or standing at a desk. It is a wellbeing reminder—not a medical device or a replacement for professional advice.

## Highlights

- Configurable 25, 45, 60 or 120-minute intervals and quiet hours
- Time Sensitive prompts with Start, Snooze and Already Active actions
- Two stronger follow-ups that remain inside the awake window
- Activity-aware pausing for recent walking, running, cycling, driving or step activity
- An overdue complication / Smart Stack widget
- Haptic cues and a self-care extended runtime session during a circuit
- Native SwiftUI exercise animations with Reduce Motion support
- Core Motion verification for shoulder circles and overhead reaches
- Manual confirmation for movements a wrist sensor cannot reliably verify
- Local-only completion history with no account, server, analytics or advertising
- Watch-only architecture with no required iPhone companion app

## Movement circuit

| Movement | Completion |
| --- | --- |
| Neck turns | Manual confirmation |
| Neck side bends | Manual confirmation |
| Shoulder circles | Watch motion |
| Overhead reach | Watch motion |
| Seated back twists | Manual confirmation |
| Chair squats | Manual confirmation |
| Seated sit-ups | Manual confirmation |

Wrist-motion thresholds are intentionally conservative starting values. Physical-device calibration across users, wrist orientations and Watch sizes is still valuable.

## Requirements

- macOS with Xcode 27 or newer
- watchOS 10 or newer
- An Apple Developer account for physical-device installation or distribution

The scheduling and detector core is also available as a Swift package for unit testing.

## Build locally

Open `Actiiv.xcodeproj` and select the shared **Actiiv Watch App** scheme.

For a simulator or unsigned compile-only build, no signing configuration is required:

```bash
xcodebuild -project Actiiv.xcodeproj \
  -scheme 'Actiiv Watch App' \
  -configuration Debug \
  -destination 'generic/platform=watchOS Simulator' \
  -derivedDataPath .derivedData \
  CODE_SIGNING_ALLOWED=NO build
```

Run the scheduling and motion-detector tests with:

```bash
swift test
```

## Install on a physical Apple Watch

Personal signing identifiers are deliberately excluded from the repository.

1. Copy `Config/Local.xcconfig.example` to `Config/Local.xcconfig`.
2. Replace the example app, widget and app-group identifiers plus the team ID with values from your Apple Developer account. The widget identifier must start with the app identifier.
3. Pair the iPhone and Watch in Xcode Device Hub.
4. Enable Developer Mode on both devices.
5. Keep the Watch unlocked and near its paired iPhone while Xcode prepares and installs the app.

Core Motion behavior, background-refresh timing, haptic feel and complication refresh behavior must be evaluated on physical hardware; the simulator cannot reproduce those reliably.

## Privacy

Actiiv stores schedule settings and up to 100 completion records locally. Recent motion classification and step totals are processed in memory to decide whether to suppress a reminder; they are not retained or transmitted. The app contains no networking, analytics, advertising or third-party SDKs.

See the [privacy policy](PRIVACY.md) and the bundled privacy manifest for details.

## Project structure

- `ActiivWatchApp/` — watchOS app, services, models and views
- `ActiivCoreTests/` — scheduling and motion-detector tests
- `ActiivUITests/` — deterministic visual and interaction flows
- `Config/` — public defaults and ignored local signing overrides
- `docs/` — product scope, validation notes and public privacy page

## Contributing

Contributions are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request. Security and privacy issues should follow [SECURITY.md](SECURITY.md).

## License

Actiiv is available under the [MIT License](LICENSE).
