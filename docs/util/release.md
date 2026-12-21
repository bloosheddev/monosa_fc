# Release, hold and cancellation

[All guides](../README.md) · [Source](../../lib/util/controller.dart)

`release` clears contact for one stick. The resulting position depends on the event.

| Event | Result |
| --- | --- |
| Lift with hold off | Keep throttle only. Center yaw, pitch and roll. |
| Lift with hold on | Keep both coordinates of the released stick. |
| Pointer cancellation | Center the affected stick, including throttle. |
| Reset | Center both sticks and clear contact flags. |

Switching **Hold both sticks on release** resets input. Throttle retention follows the [mode](mapping.md) automatically.

## Manual check

Release a diagonal throttle input with hold off. Check its horizontal offset clears. Repeat with hold on and verify both offsets remain.
