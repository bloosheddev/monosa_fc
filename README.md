<h1 align="center">
  <img src="docs/monosa-fc.png" width="152" height="152" alt=""><br>
  Monosa FC
</h1>

<p align="center">
  Read-only MAVLink telemetry for Android and iOS.<br>
  On Android, practice with two virtual sticks or use your phone as a Bluetooth gamepad.
</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#try-it-without-a-drone">Try offline</a> ·
  <a href="#connect-a-drone">Connect a drone</a> ·
  <a href="#practice-on-android">Practice Mode</a> ·
  <a href="#run-from-source">Run from source</a> ·
  <a href="docs/README.md">Guides</a>
</p>

<p align="center">
  <a href="docs/pages/live-flight.png"><img src="docs/pages/live-flight.png" width="49%" alt="Flight showing a connected MAVLink vehicle and sample altitude and speed readings"></a>
  <a href="docs/pages/practice-mode.png"><img src="docs/pages/practice-mode.png" width="49%" alt="Android Practice Mode with two virtual sticks, four gamepad buttons and a Center sticks control"></a>
</p>

## Install

### Android

The Android build requires **Android 7.0 or later**. You can install the APK without setting up Flutter.

1. Sign in to GitHub and open [Android Build](https://github.com/bloosheddev/monosa_fc/actions/workflows/android-build.yml). Choose the latest successful run on `main`.
2. Under **Artifacts**, download **monosa-fc.apk**. If you downloaded it on a computer, copy the file to your phone.
3. Open the APK on your phone and tap **Install**. If Android prompts you, allow installation from the app you used to open the file. You can turn that permission off afterward.

These [test builds use debug signing](android/app/build.gradle.kts). If the APK is missing, check that you’re signed in and try a newer run. [GitHub artifacts expire](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/download-workflow-artifacts).

### iPhone and iPad

For **iOS 15 or later**, build from source on a Mac with Xcode and Flutter.

1. Follow [Run from source](#run-from-source) through `flutter pub get`.
2. On Apple silicon, start an iOS simulator. For a physical device, [connect and trust it](https://docs.flutter.dev/platform-integration/ios/setup), open `ios/Runner.xcworkspace` in Xcode and choose your team under **Runner → Signing & Capabilities**.
3. Run `flutter devices`, then `flutter run -d "<device-id>"` with the ID of your simulator, iPhone or iPad.

## Try it without a drone

Open Monosa FC in landscape and tap **Open Flight offline**. Use the tabs on the right to explore a sample **Map**, inspect example **Telemetry** or try `gps status` in **Console**. Flight controls stay disabled. On Android, use **Settings → Practice Mode** to move the sticks.

<details>
<summary>Offline console commands</summary>

Enter a command and tap **Send**, or pick a shortcut. **Copy log** copies the transcript. All responses are simulated locally. The console is unavailable during live monitoring.

| Command | Result |
| --- | --- |
| `help` | List available commands |
| `mavlink status` | Show protocol, transport, packet loss and latency |
| `commander status` | Show vehicle type, arming state, mode and failsafe |
| `gps status` | Show fix, satellite count and HDOP |
| `listener battery_status` | Show charge, voltage, current and consumption |
| `ver all` | Show example firmware and vehicle details |
| `clear` | Clear the visible log |

</details>

## Connect a drone

Monosa FC listens for telemetry while it’s in the foreground. **It never sends commands to the drone.** Use a trusted network because [the receiver](docs/util/mavlink.md) cannot authenticate unsigned messages.

1. **Join the network.** Connect your phone to the same network as the autopilot or telemetry bridge. Find the phone’s IPv4 address in its Wi-Fi settings. On iOS, allow local network access when prompted.
2. **Configure the sender.** Send unsigned MAVLink 1 or 2 packets directly to the phone’s IPv4 address on **UDP port 14550**. Enable regular autopilot `HEARTBEAT` messages. Add `GLOBAL_POSITION_INT` from the same component for altitude and speed.
3. **Pick the vehicle.** On the **Drone dashboard**, tap the row matching the system ID and sender IP. Flight opens immediately. Use the back arrow to choose another vehicle.
4. **Read the instruments.** Check the reported armed state in **Flight**. Open **Telemetry** for relative altitude, ground speed, vertical speed and link details.

> **Which IP goes where?** If the phone is `192.0.2.10` and the bridge is `192.0.2.1`, the bridge sends to `192.0.2.10:14550`. The dashboard shows the sender, `192.0.2.1`. Use your own network addresses.

## Practice on Android

Open **Settings → Practice Mode**. Both sticks work locally without a drone, computer or Bluetooth connection. Move the left stick up in Mode 2 to raise throttle. In Mode 1, use the right stick.

| Layout | Left horizontal | Left vertical | Right horizontal | Right vertical |
| --- | --- | --- | --- | --- |
| Mode 2 (default) | Yaw | Throttle | Roll | Pitch |
| Mode 1 | Yaw | Pitch | Roll | Throttle |

Move both sticks, then lift your fingers. By default, only throttle stays in place. Tap **Center sticks** to reset both. In **Settings**, enable **Hold both sticks on release** to retain all axes. **Show stick values** displays inputs from −100 to +100.

<details>
<summary>Use your phone as a Bluetooth gamepad on a Mac</summary>

Wireless output requires Android 9 or later, Bluetooth HID device support and a game that accepts a generic controller.

1. Turn on Bluetooth on both devices. In Practice Mode, tap **Bluetooth → Start Bluetooth**. Allow **Nearby devices** if prompted.
2. Tap **Pair Mac** and allow discovery. On the Mac, open **System Settings → Bluetooth**, select the phone and confirm the pairing codes.
3. On the phone, tap **Refresh**, select the Mac and wait for **Connected to** followed by its name. Keep Monosa FC in the foreground.
4. Tap **Bluetooth → Disconnect** or leave Practice Mode to stop sending input.

See [pairing and troubleshooting](docs/pages/practice.md) for device compatibility and reconnecting.

</details>

<details>
<summary>Controller defaults and feedback</summary>

Sensitivity starts at **Medium**, with a **5%** center dead zone. [Haptic feedback](docs/util/haptics.md) starts on and audio alerts start off. Stick touches stay silent. Switching tabs resets input, and restarting the app restores the [default settings](docs/pages/settings.md).

</details>

## Troubleshooting

| What you see | What to check |
| --- | --- |
| **Waiting for a MAVLink heartbeat** | Check the phone’s current IP, the sender’s destination port and the heartbeat stream. Joining Wi-Fi alone won’t start telemetry. |
| Connected, but altitude and speeds show **N/A** | Check that `GLOBAL_POSITION_INT` comes from the same system, address and component as the heartbeat. These readings expire after five seconds. |
| Flight returns to the dashboard | Five seconds passed without a heartbeat. Restore the stream and tap the vehicle when it reappears. |
| No live map or console | Live links provide read-only instruments. Use **Open Flight offline** for the example route and simulated console. |
| No **Practice Mode** button | Open **Settings** on Android. On iOS, this button is hidden. |

## Run from source

Install [Flutter](https://docs.flutter.dev/install) with Dart 3.10 or a compatible newer 3.x version. For Android, install the Android SDK and a JDK compatible with the project's Java 17 target. The [Android workflow](.github/workflows/android-build.yml) uses Flutter 3.38.5 and JDK 17. For iOS, use macOS and Xcode.

```sh
git clone https://github.com/bloosheddev/monosa_fc.git
cd monosa_fc
flutter doctor -v
flutter pub get
flutter devices
```

If `flutter doctor` flags Android SDK licenses, run `flutter doctor --android-licenses` to review them.

Replace `<device-id>` with a listed target, or select a device in VS Code and press **F5**.

```sh
flutter run -d "<device-id>"
```

To listen on a different UDP port, match `MAVLINK_PORT` to the sender’s destination port. This example uses 14551.

```sh
flutter run -d "<device-id>" --dart-define=MAVLINK_PORT=14551
```

### Verify a change

```sh
flutter analyze
flutter test
```

On macOS or Linux, render all 12 screens with sample data for visual review.

```sh
mkdir -p build/previews
MONOSA_PREVIEWS="$PWD/build/previews" flutter test test/preview_test.dart
```

The README screenshots come from `flutter-Live Flight.png` and `flutter-Practice Mode.png` in that directory.

## Project resources

- [Feature guides](docs/README.md) · [MAVLink receiver](docs/util/mavlink.md) · [Controller settings](docs/pages/settings.md)
- [Architecture and builds](INFRASTRUCTURE.md) · [Contributor instructions](AGENTS.md) · [Figma design](https://www.figma.com/design/n5HXdhJMUOk2ylKFVx4EGj/Monosa-FC-App?node-id=0-1)
- Asset licenses for [Space Grotesk](assets/space-license.txt), [IBM Plex Mono](assets/plex-license.txt) and [Material Symbols](assets/icon-license.txt)
