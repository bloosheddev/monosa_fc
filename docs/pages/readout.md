# Stick value display

[All guides](../README.md) · [Source](../../lib/pages/flight.dart)

**Show stick values** starts enabled. Flight shows THR, YAW, PITCH and ROLL when either stick is touched or any raw offset remains nonzero. A held throttle can keep the row visible after release.

The [controller](../util/controller.md) formats positive values with `+`. A small offset can keep the row visible even when the [dead zone](../util/response.md) makes every value zero. Hiding the row leaves joystick tracking enabled.

## Manual check

Disable Show stick values and move both sticks. Verify both knobs move without the numeric row.
