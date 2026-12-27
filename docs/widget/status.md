# Vehicle status bar

[All guides](../README.md) · [Source](../../lib/widget/status_bar.dart)

`VehicleStatus` places a 48 × 48 button before the Monosa logo, 12 design units from the top and left safe edges. A centered arrow points left. The accessible name is **Back**. The bottom divider overlays the 72-unit bar so it does not shift the arrow. `KeyBox` uses the supplied controller for feedback and calls `onBack` on tap.

- Offline, a gray square marks **Disconnected**.
- With `connected: true` and a `droneName`, the header shows the name and **Connected**. It omits sample flight and telemetry values.
- Practice shows **Practice Mode** as text regardless of connection state.
- Connected test fixtures without a name retain **In flight**, the location icon beside **Loiter**, **MAVLink 2**, 19 satellites, four signal bars and 84% battery.

## Manual check

Check a narrow phone and a tablet with the cutout on each side. Confirm the arrow has no visible caption, the screen reader announces Back and the outline turns white on press. Tap Back to return to the dashboard. Compare the named connection and offline states across tabs and confirm neither shows sample telemetry in the header.
