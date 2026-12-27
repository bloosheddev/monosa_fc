# Joysticks and touch animation

[All guides](../README.md) · [Source](../../lib/widget/stick.dart)

Each `Stick` tracks one pointer independently. It subtracts the center (100, 100) from local coordinates and divides by 74 before calling [move](../util/controller.md). A second finger on an active stick cannot take it over.

`_Grid` extends the corner strokes over 160 ms on touch and retracts them over 260 ms on lift. Initial contact requests one light [haptic impact](../util/haptics.md). Contact drives the animation even if [release behavior](../util/release.md) keeps the knob displaced. Settings previews ignore input. [Practice Mode](../pages/practice.md) scales the pad and pointer coordinates together. At the 1280 × 800 reference size, each practice stick is 360 units square. Wider layouts allow up to 448 units. The pads stay 28 design units from the bottom and outer edges of the safe content area. Flight and Settings retain their original sizes.

## Manual check

Drag both sticks, then lift only one finger. Check that only its outline retracts and the other stick continues tracking.
