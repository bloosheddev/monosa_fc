# Map

[All guides](../README.md) · [Source](../../lib/pages/flight.dart)

The dashboard creates a second `Flight` with `map` enabled. With a live vehicle, **Map unavailable** replaces the example terrain, position and route. The read-only [instrument strip](instruments.md) still shows reported measurements.

Without a vehicle, Map displays `assets/terrain.png` with the sample position 63.9862° N, 19.0614° W. The [route overlay](route.md) replaces the flight instruments in the center.

Map keeps the sample terrain and route while disconnected, hides actions and shows unavailable readings. In the connected test fixture, Map shares the [action buttons](actions.md) and bottom [instrument strip](instruments.md) with Flight. It has no joystick, camera controls, GPS subscription or route editing.

## Manual check

With a live vehicle, verify no coordinates, route or action buttons appear. In the connected fixture, switch from Flight with held throttle to Map and back. The route stays fixed and the sticks return to center.
