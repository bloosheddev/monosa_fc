# Flight

[All guides](../README.md) · [Source](../../lib/pages/flight.dart)

With a live `vehicle`, Flight shows the vehicle name, MAVLink version, transport and armed state. **Read-only** means both sticks ignore touches and no camera, HUD or flight actions appear. The [instrument strip](instruments.md) shows only reported measurements.

Without a vehicle, Flight defaults to [Drone not found](disconnected.md). The `connected: true` test fixture layers controls over `assets/flight.png`. The camera and instruments are simulated. Only the stick state, notices and recording clock respond to interaction.

Use the [sticks](../widget/sticks.md) to change the [input readout](readout.md). Compare it with the fixed [HUD](hud.md) and [instrument strip](instruments.md). The [camera controls](camera.md) sit above the sticks. [Return, Hold and Land](actions.md) sit between them.

## Manual check

With a live vehicle, compare the transport and armed state with Telemetry. Drag both sticks and confirm neither moves or displays an input readout. In the simulated fixture, take a photo and confirm the notice leaves the controls usable.
