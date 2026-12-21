# Settings tabs and switches

[All guides](../README.md) · [Source](../../lib/pages/settings.dart)

`tabs` uses selected [buttons](../widget/buttons.md) for mode, sensitivity and dead zone. Each selection applies the choice and resets the axes.

`toggle` makes the whole row tappable and exposes its value through `Semantics.toggled`. The square moves over 150 ms from muted left to lime right. The handler updates state before requesting feedback, so enabling audio can play a tone immediately.

## Manual check

Tap a switch label, then its square. Confirm each tap changes the value once and the outline matches the state.
