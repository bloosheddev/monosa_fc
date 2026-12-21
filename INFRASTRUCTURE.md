# Monosa FC infrastructure

[README](README.md) · [Agent instructions](AGENTS.md)

Monosa FC runs entirely on the phone or simulator. It needs no backend, database, API key, drone, network pairing or cloud deployment. Development tools may download packages and build artifacts. The app uses bundled images and local sample data at runtime.

## Application architecture

```text
Flutter entry point and Dashboard (lib/main.dart)
├── VehicleStatus and right navigation rail
├── NoticeLayer
│   └── IndexedStack
│       ├── Flight and Map → flight.dart
│       ├── Telemetry      → telemetry.dart
│       ├── Console        → console.dart
│       └── Settings       → settings.dart
└── Controller (ChangeNotifier)
    ├── stick positions, touch flags, mode and response
    └── feedback → Flutter haptics and native audio
```

The diagram shows responsibilities. The Dashboard owns one `Controller` and passes it into the controls and pages. The `IndexedStack` keeps page state alive across tab changes. Navigation explicitly resets stick values. Settings and command history are held in memory and start fresh when the app restarts.

### Connection display

`Monosa.connected` defaults to false. The only current source of a true value at startup is the explicit `MONOSA_DEMO` build flag. This selects simulated data and does not detect hardware. The dashboard passes the state to the header and both Flight views. A state change resets input and replaces the keyed camera view, disposing its recording timer. Disconnected Flight creates no camera timer. See [Disconnected Flight](docs/pages/disconnected.md).

### Android Practice Mode

The Settings shortcut opens [Practice Mode](docs/pages/practice.md) on Android. It uses `monosa/practice` through [MainActivity](android/app/src/main/kotlin/com/monosa/monosa_fc/MainActivity.kt) and [PracticePad](android/app/src/main/kotlin/com/monosa/monosa_fc/PracticePad.kt). This native change requires a fresh Android build. iOS has no practice channel.

- Local input needs no permission. On Android 12 and later, starting Bluetooth requests CONNECT and ADVERTISE at runtime. Older versions use legacy Bluetooth permissions. Wireless output requires Android 9 or newer and the [Android Bluetooth HID device profile](https://developer.android.com/reference/android/bluetooth/BluetoothHidDevice).
- `start` registers the gamepad. `pair` requests 120 seconds of system discoverability. `refresh` lists bonded devices. `connect` selects one host by address. Native `state` callbacks carry the phase, message and paired devices. Only the selected host receives stick input after a confirmed connection.
- `report` carries [six gamepad bytes](docs/util/gamepad.md). `stop` drops the session, unregisters HID and closes the profile proxy. Activity stop or leaving the page ends the session. Registration and connection timeouts return to local mode.
- This channel is independent of the drone connection. The app runs no network receiver and needs no Mac companion service. Testing actual input requires a physical Android device and a compatible host.

### Input and feedback

1. Each `Stick` in `lib/widget/stick.dart` tracks its own pointer. The base 200 × 200 design-unit pad provides 74 units of travel from the center on each axis. Practice Mode scales the whole touch target without changing response or Bluetooth mapping. Corner strokes extend over 160 ms and retract over 260 ms.
2. `lib/util/controller.dart` clamps each axis to ±1. It subtracts the selected dead zone, rescales the remaining range, applies sensitivity, clamps the magnitude to 1 and rounds the signed result to ±100. The dead zones are 2%, 5% and 10%. The gains are 0.65, 1.0 and 1.4.
3. Mode selection determines which vertical axis controls throttle. A normal release preserves that axis by default. Pointer cancellation clears the affected stick. Leaving the active lifecycle or switching tabs clears both.
4. `lib/widget/button.dart` and Settings request feedback. Stick contact passes `stick: true` to suppress audio. The notice layer replaces the previous message, ignores pointer events and disappears after 1,450 ms or a page change.

### Data sources

| Surface | Source | Lifetime |
| --- | --- | --- |
| Flight | Disconnected by default. Demo uses `assets/flight.png`, HUD painters, local recording timer and sample instrument values | Page state |
| Map | `assets/terrain.png` and a painted sample route | Bundled |
| Telemetry | Altitude samples and metric cards in `lib/pages/telemetry.dart` | Bundled |
| Console | Command map and response strings in `lib/pages/console.dart` | Last 100 log entries, separate in-memory history |
| Controller settings | Fields in `lib/util/controller.dart` | Dashboard lifetime |

`MAVLink 2`, `UDP`, `Armed` and similar labels represent sample data. No socket, autopilot session, live GPS or camera capture is configured. Copy log writes to the system clipboard on request.

## Display and platform integration

Flutter requests landscape left and right, uses immersive mode and scales the 1280 × 800 reference layout uniformly. The content area expands with the available aspect ratio. Safe insets protect controls while the flight and terrain imagery can extend behind cutouts.

| Platform | Entry point and configuration |
| --- | --- |
| iOS | `ios/Runner/AppDelegate.swift`, `ios/Runner/Info.plist`, `ios/Runner/Base.lproj/Main.storyboard` |
| Android | `android/app/src/main/kotlin/com/monosa/monosa_fc/MainActivity.kt`, `android/app/src/main/AndroidManifest.xml` |

| Channel | Contract |
| --- | --- |
| `monosa/cameraOnLeft` | iOS event channel. The storyboard's `MonosaViewController` reports a Boolean when the view appears or rotates. Flutter uses the right safe inset until it knows the camera is on the left. |
| `monosa/alert` | Method channel on both platforms. The `play` method accepts a WAV byte array generated in `lib/util/alert_tone.dart`. iOS uses `AVAudioPlayer`. Android uses a static `AudioTrack` and skips the 44-byte header. |

The tone is a 55 ms, 820 Hz sine wave with gain 0.03, rendered as 2,640 mono samples at 48 kHz in signed 16-bit little-endian PCM. If the sample rate, encoding or header changes, update the Android reader and the waveform test together. Native channel changes require rebuilding the app.

## Build configuration

| Item | Project setting |
| --- | --- |
| Dart | `^3.10.0` in `pubspec.yaml` |
| Flutter dependencies | Flutter SDK, `flutter_svg`, `flutter_test` and `flutter_lints`. Dependency versions are recorded in `pubspec.lock`. |
| iOS | Bundle ID `com.monosa.monosaFc`, deployment target 15.0, device and simulator platforms |
| Simulator | Debug architecture is ARM64 in `ios/Flutter/Debug.xcconfig` for Apple silicon. Intel simulator builds would need a different setting. |
| Android | Application ID `com.monosa.monosa_fc`, Java/Kotlin target 17, Gradle wrapper 8.14. SDK levels follow the installed Flutter SDK. |
| Fonts and icons | Space Grotesk 500/700, IBM Plex Mono 500, Material Symbols SVGs. Registrations live in `pubspec.yaml`. |

Run the following from the project root. These commands build artifacts without installing or launching them. Use an isolated copy if another build is active.

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
flutter build ios --simulator --debug
```

The iOS command requires macOS and Xcode. Typical outputs are `build/app/outputs/flutter-apk/app-debug.apk` and `build/ios/iphonesimulator/Runner.app`. Android release builds currently use debug signing. Configure production signing before distributing a release.

### Android build downloads

On pushes to `main`, [Android Build](.github/workflows/android-build.yml) installs Flutter 3.38.5 and runs `flutter build apk --release`. The workflow pins `FLUTTER_VERSION` to match the local SDK used with Gradle 8.14 and JDK 17. Review Gradle and Android plugin compatibility before updating the pin.

The workflow copies the APK to the runner’s temporary directory as `monosa-fc.apk` and uploads that single file with `archive: false`. GitHub uses the source filename for this [unarchived upload](https://github.com/actions/upload-artifact#usage).

Open the successful run in GitHub Actions and select **monosa-fc.apk** under **Artifacts**. The file downloads directly without an outer ZIP. The build fails if the APK is missing. This workflow does not publish a GitHub Release.

## Verify a specific iOS simulator

A generic build can pass while a device-specific build fails. Compare the ID in Flutter with the compatible destinations Xcode reports. Two simulators can have the same display name.

```sh
flutter devices
xcrun simctl list devices available
xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner -configuration Debug -showdestinations
```

Replace the placeholder with a compatible simulator ID to test that exact destination without launching it.

```sh
SIM_ID="<simulator-id>"
xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner \\
  -configuration Debug -sdk iphonesimulator \\
  -destination "id=$SIM_ID" build
```

## Troubleshooting

| Symptom | Check |
| --- | --- |
| Xcode cannot find the selected destination | Verify the runtime and ID. Check that Runner supports `iphoneos iphonesimulator` and the debug simulator architecture matches the Mac. Keep architecture overrides scoped to the simulator. |
| iOS exits before the first Flutter frame | Inspect the latest Runner crash report. For a scene lifecycle error, check the scene manifest, `FlutterSceneDelegate`, Main storyboard and `FlutterImplicitEngineDelegate` registration. |
| Buttons overlap the Dynamic Island | Check the storyboard controller class, orientation event channel and right inset. Test both orientations with equal left and right insets. |
| No alert after hot reload | Enable Audio alerts and use a button. Check native channel registration in the installed build and device audio settings. Stick movement is intentionally silent. |
| Offline Gradle build cannot resolve a Flutter artifact | Allow the wrapper to fetch missing dependencies for the target architecture. Inspect the first dependency error before changing SDK settings. |
| Typography differs from the design | Check the weight registrations and bundled assets, then regenerate the eight previews using the README command. |

## Test coverage and boundaries

- `test/widget_test.dart` exercises simultaneous touch, throttle release, navigation and console use.
- `test/fullscreen_test.dart` checks landscape sizes and simulated cutout changes.
- `test/feedback_test.dart` checks the audio samples, silent stick contact and notice timing.
- `test/disconnected_test.dart` checks default values, disabled controls, input reset and reconnection.
- `test/practice_test.dart` exercises report encoding and the practice screen with a mock Bluetooth channel.
- `test/preview_test.dart` renders the five tabs, Practice Mode, its Bluetooth popup and demo Flight with bundled fonts. The optional PNGs support visual review. The test does not compare them against Figma automatically.

Widget tests mock native events and audio. Physical rotation, audio playback, haptics and device-specific behavior still need device checks when appropriate.

## Deferred connectivity

BLE discovery, joining a drone Wi-Fi network and exchanging MAVLink packets over UDP remain design ideas. The project has no chosen vehicle endpoint, pairing protocol or connection credentials. No connectivity work is required to run the simulator.
