# Monosa FC feature and component guides

[Project overview](../README.md) · [Contributor instructions](../AGENTS.md) · [Infrastructure](../INFRASTRUCTURE.md)

Guides follow the folder structure in `lib/`. Each guide links to its source and includes a manual check. The drone dashboard opens first. Offline Flight stays disconnected. Android Practice Mode can send Bluetooth gamepad input independently. Both platforms list live devices from incoming MAVLink heartbeats.

## Dashboard

- `main.dart` · [Landscape and full screen](layout.md) · [Right navigation rail](navigation.md)

## Screens · `pages/`

- `drone_dashboard.dart` · [Drone dashboard and one-tap access](pages/drone_dashboard.md)
- `practice.dart` · [Practice Mode and Bluetooth pairing](pages/practice.md)

- `console.dart` · [MAVLink console](pages/console.md) · [Quick commands and responses](pages/commands.md) · [Console log, history and clipboard](pages/log.md)
- `flight.dart` · [Flight](pages/flight.md) · [Drone not found](pages/disconnected.md) · [Return, Hold and Land](pages/actions.md) · [Photo and recording controls](pages/camera.md) · [Horizon and heading](pages/hud.md) · [Bottom instrument strip](pages/instruments.md) · [Map](pages/map.md) · [Stick value display](pages/readout.md) · [Route and markers](pages/route.md)
- `settings.dart` · [Controller settings](pages/settings.md) · [Settings tabs and switches](pages/switches.md)
- `telemetry.dart` · [Telemetry](pages/telemetry.md) · [Relative altitude chart](pages/altitude.md) · [Battery, position and MAVLink cards](pages/cards.md)

## Shared widgets · `widget/`

- `button.dart` · [KeyBox buttons](widget/buttons.md)
- `notice.dart` · [Transient notices](widget/notices.md)
- `status_bar.dart` · [Vehicle status bar](widget/status.md)
- `stick.dart` · [Joysticks and touch animation](widget/sticks.md)

## Controller and feedback · `util/`

- `alert_tone.dart` · [Audio alerts](util/audio.md)
- `mavlink.dart` · [MAVLink discovery and telemetry](util/mavlink.md)
- `gamepad.dart` · [Bluetooth gamepad reports](util/gamepad.md)
- `controller.dart` · [Controller state and lifecycle](util/controller.md) · [Haptic feedback](util/haptics.md) · [Stick layout and axis mapping](util/mapping.md) · [Release, hold and cancellation](util/release.md) · [Sensitivity and center dead zone](util/response.md)

## Visual style · `config/`

- `style.dart` · [Typography, colors and symbols](config/style.md)
