# MAVLink discovery

[All guides](../README.md) · [Receiver source](../../lib/util/mavlink.dart)

On Android and iOS, configure the autopilot or a forwarding service to send MAVLink UDP datagrams to the phone’s IPv4 address on port 14550. The receiver only listens. It sends no commands, probes or stream requests. Use a trusted network because unsigned traffic provides no sender authentication.

Call `start()` to bind the socket. A custom `port` can be supplied to the constructor. Listen for changes to `status` and the read-only `vehicles` map. Socket errors clear the list and update the status. Call `start()` again to retry. Call `stop()` when leaving the session to close the socket and clear all timers and vehicles. Call `dispose()` when the owner is destroyed.

## Discovery and telemetry

- A valid [autopilot heartbeat](https://mavlink.io/en/services/heartbeat.html) creates or refreshes a vehicle keyed by `IP:systemId`. The label uses the system ID. Transport includes UDP and the sender IP. The receiver recognizes vehicle and autopilot types from [minimal.xml](https://github.com/mavlink/mavlink/blob/master/message_definitions/v1.0/minimal.xml). The heartbeat supplies the armed flag and its frame supplies the protocol version.
- Only unsigned [MAVLink 1 and 2 frames](https://mavlink.io/en/guide/serialization.html) with valid checksums are decoded. Each datagram can contain multiple complete frames. MAVLink 2 trailing zeros are restored after checksum validation.
- [GLOBAL_POSITION_INT](https://mavlink.io/en/messages/common.html#GLOBAL_POSITION_INT) from the same system, address and heartbeat component supplies relative altitude in metres above home, horizontal speed in m/s and vertical speed in m/s with climb positive.
- Five seconds without a heartbeat removes the vehicle. Five seconds without position data resets all three measurements to null even when heartbeats continue.

## Verification

On an iPhone or iPad, send unicast packets directly to its Wi-Fi address. For the iOS simulator, send from the Mac to `127.0.0.1:14550`. Check that a row appears and disappears when the heartbeat expires. Simulator loopback does not validate physical Wi-Fi connectivity or permission prompts.

Use `ingest(bytes, address)` without opening a socket. Check both versions, corrupt checksums, signed frames, truncated datagrams, non-vehicle heartbeats and two system IDs at one address. Advance time while refreshing only heartbeats to verify measurement expiry, then stop heartbeats and verify removal. Check that stopping during socket startup leaves the receiver stopped.
