# Controller state and lifecycle

[All guides](../README.md) · [Source](../../lib/util/controller.dart)

`Dashboard` owns one `Controller`. `axes` stores left and right offsets, and `touching` tracks contact separately. `move` clamps each coordinate to −1 through +1. `notifyListeners()` refreshes dependent widgets.

`reset()` clears both lists in place while retaining preferences. The [dashboard](../../lib/main.dart) resets on every non-resumed lifecycle event and restores immersive mode on resume. Disposal releases the controller.

## Manual check

Hold an offset, background the app and return. Check the sticks are centered and user settings remain.
