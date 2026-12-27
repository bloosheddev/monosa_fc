# Vehicle status bar

[All guides](../README.md) · [Source](../../lib/widget/status_bar.dart)

`VehicleStatus` places a square **Back** button before the Monosa logo. The button sits 28 design units beyond the left safe inset and stays 48 × 48 while the logo and status scale down to fit. `KeyBox` uses the supplied controller for feedback and calls `onBack` on tap.

- Offline, a gray square marks **Disconnected**.
- With `connected: true` and a `droneName`, the header shows the name and **Connected**. It omits sample flight and telemetry values.
- Practice shows **Practice Mode** regardless of connection state.
- Connected test fixtures without a name retain **In flight**, **Loiter**, **MAVLink 2**, 19 satellites, four signal bars and 84% battery.

## Manual check

Check a narrow phone and a tablet with the cutout on each side. Confirm the arrow points left, the Back label stays visible and the outline turns white on press. Tap Back to return to the dashboard. Compare the named connection and offline states across tabs and confirm neither shows sample telemetry in the header.
