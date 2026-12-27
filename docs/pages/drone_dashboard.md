# Drone dashboard

[All guides](../README.md) · [Dashboard screen](../../lib/pages/drone_dashboard.dart) · [Navigation and state](../../lib/main.dart)

Tap a drone anywhere on its row to open it directly. Each row shows the device name and transport. A tap requests a medium [haptic impact](../util/haptics.md) instead of the usual button click. The dashboard passes the device ID to `onOpen` in one tap, even when two devices share a name.

The parent supplies the device list and the `status` message shown when the list is empty. The dashboard keeps no selection or connection state.

**Settings** stays in the header. **Open Flight offline** opens [Flight with disabled controls](disconnected.md). The [Practice Mode](practice.md) shortcut appears when the parent supplies `onPractice`. These actions remain available while the list scrolls and when it is empty.

[Waiting in Figma](https://www.figma.com/design/n5HXdhJMUOk2ylKFVx4EGj/Monosa-FC-App?node-id=155-1389) · [Vehicle list in Figma](https://www.figma.com/design/n5HXdhJMUOk2ylKFVx4EGj/Monosa-FC-App?node-id=155-1406) · [Android and iOS receiver](../util/mavlink.md)

## Verification

- With no devices, check that the empty message follows changes to `status`. Try the offline and Settings shortcuts.
- With devices available, tap a row and verify that its ID reaches `onOpen` once without an intermediate screen. Scroll a longer list and confirm the header and footer stay fixed.
- Use the [preview command](../../README.md#verify-a-change) to check narrow phones and tablets with a cutout on each side. Check that long names truncate before the transport label and that the footer fits with and without Practice Mode.
