# Battery, position and MAVLink cards

[All guides](../README.md) · [Source](../../lib/pages/telemetry.dart)

The `card` helper renders labeled rows from three fixed maps.

| Card | Sample readings |
| --- | --- |
| Battery | 84%, 15.8 V, 12.3 A, 864 mAh consumed |
| Position | 3D fix, 19 satellites, HDOP 0.82, heading 090° |
| MAVLink | System 01, signal 98%, loss 0.2%, latency 32 ms |

The [header](../widget/status.md) simplifies signal to bars. [Console responses](commands.md) store their samples separately.

## Manual check

Compare battery readings with `listener battery_status` and position with `gps status`.
