# Monosa FC

Monosa FC is a landscape-only Flutter simulator for iOS and Android. Use it to try a two-stick drone controller, inspect sample telemetry, and explore a PX4-style console.

**Flight starts disconnected.** The [Drone not found screen](docs/pages/disconnected.md) disables both sticks, hides the camera and flight actions, and keeps the six instrument labels with unavailable values. Hardware discovery is not implemented. Map, Telemetry and Console still contain examples.

**Demo mode** is optional. The camera feed, map, flight state, link quality and telemetry are examples. Return, Hold and Land only reset the simulated controls and display a notice. The app sends no flight commands.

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

Open **Settings → Practice Mode** to use the sticks locally or connect to a Mac as a Bluetooth gamepad. No demo flag or drone is needed. Android 9 or later and Bluetooth HID device support are required for wireless output. The Mac and game must accept a generic gamepad. See [pairing and troubleshooting](docs/pages/practice.md).

## Try the controller in demo mode

To explore the simulated connected view, use the following command on a new run. Omit the flag for the normal disconnected startup.

```sh
flutter run --dart-define=MONOSA_DEMO=true
```

1. Open **Flight**. Drag both sticks at once. The white corner strokes extend around each active stick.
2. Release both sticks. Throttle stays where you left it. The other axes return to center.
3. Open **Settings**, turn on **Hold both sticks on release**, and try again. This time both sticks keep their positions.
4. Switch pages to reset the sticks. Settings last for the current session.

| Right-side tab | What you can do |
| --- | --- |
| Flight | Move the sticks, simulate a photo, toggle the recording timer and try Return, Hold or Land. |
| Map | Inspect the example route, home marker and vehicle marker over terrain. |
| Telemetry | Review a 60-second altitude trace, battery data, GPS position and MAVLink statistics. |
| Console | Type a supported command or tap a shortcut. Use the up and down arrow keys to revisit submitted commands and shortcuts. |
| Settings | Change the stick layout, response, value display, release behavior and feedback. |

### Stick mapping

| Layout | Left horizontal | Left vertical | Right horizontal | Right vertical |
| --- | --- | --- | --- | --- |
| Mode 1 | Yaw | Pitch | Roll | Throttle |
| Mode 2 (default) | Yaw | Throttle | Roll | Pitch |

**Show stick values** starts on. The readout shows THR, YAW, PITCH and ROLL as signed input values from −100 to +100. A held input can keep the readout visible after release. These values describe controller input. The heading tape, horizon and vertical speed remain fixed.

Sensitivity starts at **Medium** and the center dead zone at **5%**. Haptics start on, audio alerts off. Stick touches stay silent even when audio alerts are enabled.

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

To render the five default screens, Android Practice Mode and the connected demo as PNGs on macOS or Linux, run the preview test with an output directory.

```sh
mkdir -p build/previews
MONOSA_PREVIEWS="$PWD/build/previews" flutter test test/preview_test.dart
```

## Assets and planned work

The app bundles Space Grotesk, IBM Plex Mono and Google Material Symbols Outlined. Their licenses are in `assets/space-license.txt`, `assets/plex-license.txt` and `assets/icon-license.txt`.

BLE discovery, Wi-Fi joining and MAVLink over UDP are future possibilities. They are outside the current simulator and require no setup.
