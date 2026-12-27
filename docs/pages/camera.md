# Photo and recording controls

[All guides](../README.md) · [Source](../../lib/pages/flight.dart)

The photo button shows a [notice](../widget/notices.md). Neither button writes media. Camera controls are hidden while disconnected.

The Flight test fixture starts at REC 03:27. A one-second timer increments while recording. Stop freezes the count and changes the indicator. Starting again resets it to zero. The timer survives tab changes and is canceled on disposal. Map creates no timer.

## Manual check

Stop, wait two seconds, then start again. Check that the counter restarts at 00:00 and flight time stays fixed.
