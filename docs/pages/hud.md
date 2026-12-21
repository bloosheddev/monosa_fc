# Horizon and heading

[All guides](../README.md) · [Source](../../lib/pages/flight.dart)

`_Hud` paints the central crosshair and pitch references at +5, 0 and −5. A separate row builds the heading tape from 060 through 120, highlighting east above `090°`.

Both references stay fixed over the image. The [stick readout](readout.md) is the place to show input changes.

## Manual check

Move yaw and pitch through their full range. Check the tape, crosshair and pitch marks stay in place.
