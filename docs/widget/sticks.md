# Joysticks and touch animation

[All guides](../README.md) · [Source](../../lib/widget/stick.dart)

Each `Stick` tracks one pointer independently. It subtracts the center (100, 100) from local coordinates and divides by 74 before calling [move](../util/controller.md). A second finger on an active stick cannot take it over.

`_Grid` extends the corner strokes over 160 ms on touch and retracts them over 260 ms on lift. Contact drives the animation even if [release behavior](../util/release.md) keeps the knob displaced. Settings previews ignore input.

## Manual check

Drag both sticks, then lift only one finger. Check that only its outline retracts and the other stick continues tracking.
