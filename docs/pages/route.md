# Route and markers

[All guides](../README.md) · [Source](../../lib/pages/flight.dart)

`_Route` centers a fixed 1176 × 624 drawing over [Map](map.md). A lime path connects a white H home square to a lime destination square. The vehicle symbol is positioned separately in the page stack.

The path uses screen coordinates. If the endpoint changes, update the vehicle offset too. The terrain image uses cover scaling.

## Manual check

Compare a wide phone and a tablet. Check that the vehicle symbol stays centered on the lime endpoint.
