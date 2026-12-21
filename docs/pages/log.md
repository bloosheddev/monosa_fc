# Console log, history and clipboard

[All guides](../README.md) · [Source](../../lib/pages/console.dart)

The visible transcript retains up to 100 command entries and scrolls to the newest result. **Copy log** writes the transcript to the system clipboard. **Clear** empties the visible transcript.

Typed commands and shortcuts enter a separate history. Up and Down recall entries and moving past the newest entry restores an empty input. Typed `clear` enters history too. The Clear button leaves history unchanged.

## Manual check

Run `gps status`, tap Clear and press Up in the input using a hardware keyboard. Confirm the command returns without restoring the log.
