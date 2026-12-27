# Telemetry

[All guides](../README.md) · [Source](../../lib/pages/telemetry.dart)

With a live `vehicle`, the read-only [cards](cards.md) show its name, MAVLink version, system ID, transport, armed state and available measurements. Missing values read `N/A`. The page updates when the parent supplies new data.

Without a vehicle, the screen pairs a [relative altitude chart](altitude.md) with three [data cards](cards.md). Flight time is fixed at `12:48`. These examples are fixed.

## Manual check

Compare altitude and speeds with the [instrument strip](instruments.md). Verify that the live view never shows the example chart, flight time, battery or GPS data.
