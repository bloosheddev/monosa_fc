# Map

[All guides](../README.md) · [Source](../../lib/pages/flight.dart)

The dashboard creates a second `Flight` with `map` enabled. It displays `assets/terrain.png` with the sample position 63.9862° N, 19.0614° W. The [route overlay](route.md) replaces the flight instruments in the center.

Map keeps the sample terrain and route while disconnected, hides actions and shows unavailable readings. In demo mode, Map shares the [action buttons](actions.md) and bottom [instrument strip](instruments.md) with Flight. It has no joystick, camera controls, GPS subscription or route editing.

## Manual check

Switch from Flight with held throttle to Map and back. The route stays fixed and the sticks return to center.
