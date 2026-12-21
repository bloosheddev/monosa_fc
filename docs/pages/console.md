# MAVLink console

[All guides](../README.md) · [Source](../../lib/pages/console.dart)

Type a [supported command](commands.md) and press Send or submit from the keyboard. Quick commands call the same `run` method. A positive keyboard inset hides the header and shortcuts to make room for input.

The [log](log.md) starts with `mavlink status` and `commander status`. Responses come from Dart strings. The prompt never runs a shell or opens a vehicle connection.

## Manual check

Open the keyboard, send `gps status`, then dismiss it and try the same shortcut. Compare the results.
