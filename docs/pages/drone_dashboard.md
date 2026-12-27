# Drone dashboard

[All guides](../README.md) · [Dashboard screen](../../lib/pages/drone_dashboard.dart) · [Navigation and state](../../lib/main.dart)

Tap a drone anywhere on its row to open it directly. Each row shows the device name and transport. A tap requests a medium [haptic impact](../util/haptics.md) instead of the usual button click. The dashboard passes the device ID to `onOpen` in one tap, even when two devices share a name.

The parent supplies the device list and the `status` message shown when the list is empty. The dashboard keeps no selection or connection state.

**Settings** stays in the header. **Open Flight offline** is the only footer action and opens [Flight with disabled controls](disconnected.md). Both remain available while the list scrolls and when it is empty. On Android, open [Practice Mode](practice.md) from [Controller settings](settings.md).

[Waiting in Figma](https://www.figma.com/design/n5HXdhJMUOk2ylKFVx4EGj/Monosa-FC-App?node-id=155-1389) · [Vehicle list in Figma](https://www.figma.com/design/n5HXdhJMUOk2ylKFVx4EGj/Monosa-FC-App?node-id=155-1406) · [Android and iOS receiver](../util/mavlink.md)

## Verification

- With no devices, check that the empty message follows changes to `status`. Try the offline and Settings shortcuts.
- With devices available, tap a row and verify that its ID reaches `onOpen` once without an intermediate screen. Scroll a longer list and confirm the header and footer stay fixed.
- In the waiting and vehicle list states, check that the Settings icon and label are centered as a group and that the dashboard has no Practice Mode shortcut. On Android, open Practice Mode from the text-only shortcut in Settings. On iOS, check that Settings has no Practice Mode shortcut.
- On a narrow phone and a tablet, place the cutout on each side. Check that Back sits 12 design units from the leading safe edge, measures 48 × 48 design units and shows a centered arrow. The control exposes one accessible Back label and has no visible label.
- Use the [preview command](../../README.md#verify-a-change) to review the waiting dashboard, vehicle list and Back in live Flight and Telemetry. Check that long names truncate before the transport label and that the offline action fits in the footer.
