# Drone not found

[All guides](../README.md) · [Flight source](../../lib/pages/flight.dart) · [Dashboard](../../lib/main.dart) · [Figma frame 01C](https://www.figma.com/design/n5HXdhJMUOk2ylKFVx4EGj/Monosa-FC-App?node-id=83-1992)

Flight opens on a black background with the disconnected status, a drone icon and a connection reminder. Both sticks are dimmed and ignore touches. The camera, recording timer, HUD, heading, stick values and flight actions are absent.

The [instrument strip](instruments.md) displays `N/A m` for altitude and distance, `N/A m/s` for ground speed, vertical speed and wind, and `N/A` for flight time. Map shares this strip. Navigation and settings remain available.

## Manual check

Launch without the demo flag. Drag both sticks and verify neither responds. Visit Settings and return to Flight. Verify the disconnected notice and six unavailable readings remain. Use the [demo command](../../README.md) on a separate run to check the simulated connected layout. No live drone discovery runs in either mode.
