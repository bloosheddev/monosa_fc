# Bottom instrument strip

[All guides](../README.md) · [Source](../../lib/pages/flight.dart)

Flight and Map use the same `readings` list. Each cell shows an icon, a label, a value and an optional unit.

With a live vehicle, altitude, ground speed and vertical speed appear to one decimal place when available. Missing values, distance, wind and flight time read `N/A`.

While disconnected, all six values read `N/A`. The first five retain their units and the clock has no suffix. The following values appear in the connected test fixture.

| Measurement | Test fixture |
| --- | --- |
| Altitude | 84.2 m |
| Distance | 326 m |
| Ground speed | 8.6 m/s |
| Vertical speed | +0.4 m/s |
| Wind | 3.2 m/s |
| Flight time | 12:48 |

These values are independent of the [recording timer](camera.md) and sticks.

## Manual check

Compare live readings with Telemetry, including zero and missing values. In the connected fixture, change throttle and verify vertical speed stays at +0.4 m/s. Compare the strip on both pages.
