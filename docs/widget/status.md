# Vehicle status bar

[All guides](../README.md) · [Source](../../lib/widget/status_bar.dart)

`VehicleStatus` appears above every page. `_Monogram` draws the brand mark. While disconnected the header shows a gray square and Disconnected in place of sample vehicle data. In demo mode, In flight and Loiter describe the simulated flight state and mode. MAVLink 2 labels the protocol version, and the satellite icon accompanies a count of 19.

Four bars represent signal quality. The adjacent 84% belongs to the battery. The numeric signal example appears in the [MAVLink card](../pages/cards.md).

## Manual check

Compare the disconnected header across tabs, then start demo mode. Compare the header on Flight and Settings. Check that the signal has four bars without a percentage and the battery retains its label.
