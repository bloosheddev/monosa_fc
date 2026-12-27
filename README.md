# Monosa FC

Monosa FC is a landscape Flutter app. Android and iOS can monitor live MAVLink telemetry over UDP. The app sends no commands to the drone.

## Open a drone on Android or iOS

1. Join the same trusted network as the drone or telemetry bridge. Configure it to send unsigned MAVLink 1 or 2 heartbeats to the phone’s IPv4 address on **UDP port 14550**. Send directly to the device (unicast). Wi-Fi association alone does not supply telemetry. On iOS, allow local network access if prompted.
2. Open the [dashboard](docs/pages/drone_dashboard.md) and tap the row matching the vehicle system ID and sender IP. Flight opens immediately. Tap the **Back** arrow before the Monosa logo to choose another drone.
3. Check the reported armed state and open **Telemetry**. Relative altitude and speeds require `GLOBAL_POSITION_INT`. Missing or stale readings show `N/A`. After five seconds without a heartbeat the app returns to the dashboard.

This is a read-only receiver. It does not authenticate senders, request streams, join Wi-Fi or pair over BLE. For a different UDP port, run with `--dart-define=MAVLINK_PORT=14551` using the sender’s destination port. See [MAVLink discovery](docs/util/mavlink.md).

**Open Flight offline** shows [disabled controls](docs/pages/disconnected.md). Offline Map, Telemetry and Console retain example content.

[Feature and component guides](docs/README.md) · [Development guide](AGENTS.md) · [Architecture and builds](INFRASTRUCTURE.md) · [Monosa FC App in Figma](https://www.figma.com/design/n5HXdhJMUOk2ylKFVx4EGj/Monosa-FC-App?node-id=0-1)

## Run locally

Use Flutter with Dart 3.10 or a compatible newer 3.x version. For iOS, use macOS with Xcode and an iOS simulator or configured device. For Android, install the Android SDK and a JDK compatible with the project's Java 17 target.

From the folder containing `pubspec.yaml`, check the toolchain and list available targets.

```sh
flutter doctor -v
flutter pub get
flutter devices
```

Select a device in VS Code and press **F5**, or replace the placeholder below with an ID from `flutter devices`.

```sh
flutter run -d "<device-id>"
```

If a debug session is already active, use hot reload for Dart UI edits. Native changes need a new build. See [Infrastructure](INFRASTRUCTURE.md) for build-only checks and troubleshooting.

## Practice on Android

Tap **Settings** in the dashboard header or the right rail, then **Practice Mode** beside the Controller settings title. Use the sticks locally or connect to a Mac as a Bluetooth gamepad. No drone is needed. Android 9 or later and Bluetooth HID device support are required for wireless output. The Mac and game must accept a generic gamepad. See [pairing and troubleshooting](docs/pages/practice.md).

## Controller tabs

| Right-side tab | Live vehicle |
| --- | --- |
| Flight | View link status, arming state and instrument readings. Stick input is disabled. |
| Map | View the instrument strip. Live mapping is unavailable. |
| Telemetry | Inspect the selected system, protocol version, source address and reported motion. |
| Console | Unavailable on live links. The offline console accepts local examples. |
| Settings | Adjust controller preferences and open Android Practice Mode. |

Use Practice Mode to try the stick settings. Switching pages resets input.

### Stick mapping

| Layout | Left horizontal | Left vertical | Right horizontal | Right vertical |
| --- | --- | --- | --- | --- |
| Mode 1 | Yaw | Pitch | Roll | Throttle |
| Mode 2 (default) | Yaw | Throttle | Roll | Pitch |

**Show stick values** starts on. The readout shows THR, YAW, PITCH and ROLL as signed input values from −100 to +100. A held input can keep the readout visible after release. These values describe controller input. The heading tape, horizon and vertical speed remain fixed.

Sensitivity starts at **Medium** and the center dead zone at **5%**. Under **Settings → Haptic feedback**, turn vibrations on or off. [Haptics](docs/util/haptics.md) start on. Expect a light tap on stick contact, a medium tap when opening a drone and a stronger tap if the active link drops. Audio alerts start off. Stick touches stay silent even when audio alerts are enabled.

### Console commands

| Input | Simulated result |
| --- | --- |
| `help` | Supported commands |
| `mavlink status` | Link protocol, transport, packet loss and latency |
| `commander status` | Vehicle type, arming state, mode and failsafe |
| `gps status` | Fix, satellite count and HDOP |
| `listener battery_status` | Charge, voltage, current and consumption |
| `ver all` | Simulated firmware and vehicle |
| `clear` | Clears the visible log |

**Copy log** writes the current transcript to the clipboard. Unsupported input returns a local message. The console never executes shell input or forwards it to a vehicle.

## Verify a change

```sh
flutter analyze
flutter test
```

To render the waiting dashboard, vehicle list, live Flight and Telemetry using test packets, five offline tabs, Android Practice Mode, Bluetooth dialog and the controller test fixture as PNGs on macOS or Linux, run the preview test with an output directory.

```sh
mkdir -p build/previews
MONOSA_PREVIEWS="$PWD/build/previews" flutter test test/preview_test.dart
```

## Assets and planned work

The app bundles Space Grotesk, IBM Plex Mono and Google Material Symbols Outlined. Their licenses are in `assets/space-license.txt`, `assets/plex-license.txt` and `assets/icon-license.txt`.

BLE discovery, automatic Wi-Fi joining and flight command transmission are outside this release.
