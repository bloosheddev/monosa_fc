# Dashboard and navigation

[All guides](README.md) · [Source](../lib/main.dart)

The [dashboard](pages/drone_dashboard.md) opens first. Tap a vehicle to open Flight by sender address and system ID. The top-left **Back** arrow and system Back clear the selected ID and return to the list from any of the five tabs. The receiver keeps listening. If the selected heartbeat expires the app returns to the dashboard. System Back on the dashboard follows platform behavior.

The five 80 × 80 rail buttons keep the same positions across pages and connection states. At 1280 × 800 the first starts 182 design units from the top. The footer shows the connection symbol and `v0.1`. The version is a design label, independent of the package build number.

Navigation resets both sticks, dismisses focus and clears notices. The inner stack preserves offline tab state while navigating offline. The live session replaces the offline console with an unavailable message. Practice Mode returns to Settings on Back and stops gamepad output when disposed.

## Manual checks

Open Flight offline and verify Back precedes the logo on both landscape orientations. Tap a live device, visit Telemetry, then press Back. Check that returning to the same row takes one tap. Stop the heartbeat and verify that the dashboard returns after five seconds.
