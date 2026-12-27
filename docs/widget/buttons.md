# KeyBox buttons

[All guides](../README.md) · [Source](../../lib/widget/button.dart)

`KeyBox` wraps a child and tap callback with button semantics. A press or selected state animates to a two-unit white border over 90 ms. The idle state uses the [shared edge color](../config/style.md). Row labels scale down to fit.

Use `semanticLabel` to name an icon-only button such as Back. `KeyBox.settings` centers a gear and label together in a 148 × 56 control on the dashboard and in Android Practice Mode.

Tap completion passes the button’s cue to [controller feedback](../util/haptics.md) before invoking the callback. Cancellation clears the pressed appearance without firing the action.

## Manual check

Press a rail button, drag away and release. Verify the current tab stays selected and the canceled button returns to idle.
