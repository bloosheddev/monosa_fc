# Stick layout and axis mapping

[All guides](../README.md) · [Source](../../lib/util/controller.dart)

Choose a mode under [Settings](../pages/settings.md) to exchange the vertical axes. The horizontal axes stay fixed.

| Mode | Left horizontal | Left vertical | Right horizontal | Right vertical |
| --- | --- | --- | --- | --- |
| 1 | Yaw | Pitch | Roll | Throttle |
| 2 (default) | Yaw | Throttle | Roll | Pitch |

`throttle` returns index 1 in Mode 1 and 0 in Mode 2. The [readout](../pages/readout.md) reverses screen Y so upward movement is positive.

## Manual check

With hold off, drag both sticks up and release. Only the throttle side should stay up. Repeat after switching modes.
