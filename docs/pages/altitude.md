# Relative altitude chart

[All guides](../README.md) · [Source](../../lib/pages/telemetry.dart)

`_Plot` spreads a fixed series evenly across the chart width. The vertical projection maps 90 m to the top and 70 m to the bottom. The labels span the last 60 seconds through Now.

A lime line, translucent fill and square endpoint illustrate the trace. The 84.2 m headline is defined separately. `shouldRepaint` returns false for the static painter.

## Manual check

Check that the final square aligns with Now and the headline matches the [instrument strip](instruments.md).
