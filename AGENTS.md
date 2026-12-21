# Working on Monosa FC

These instructions apply throughout the Flutter project. Read [README.md](README.md) for the user workflow and [INFRASTRUCTURE.md](INFRASTRUCTURE.md) for platform details.

## Update documentation with every change

- Always update the documentation in the same change as any project edit, including fixes, refactors, tests, assets and configuration. Before finishing, document the resulting behavior, implementation or verification steps in the relevant guide.
- Keep one Markdown guide per feature or component in [docs/](docs/README.md). Mirror the source directory under `lib/` in `docs/` (for example, `lib/widget/` maps to `docs/widget/`). Keep guides for `lib/main.dart` at the root of `docs/`. Add a guide and index entry for new work. Rename or remove obsolete guides and repair references when a feature moves or disappears.
- Keep [README.md](README.md) current for user workflows and setup, [INFRASTRUCTURE.md](INFRASTRUCTURE.md) for builds and platform interfaces, and this file for development rules.
- Verify local links, source references and manual checks against the current implementation. Report which docs changed and any checks you could not perform.

## Preserve the developer session

- Leave VS Code, Device Hub, the simulator and any active Flutter debug session running. Do not stop, restart, reinstall, hot restart, change devices or run `flutter clean` as a side effect of editing.
- Prefer analysis and widget tests for routine changes. If native compilation could conflict with a live session, use a separate working copy with its own generated files and build outputs. Run `flutter pub get` in that copy before building.
- When a change needs a native rebuild, say so. Leave the active app alone unless the user asks to replace or restart it. Distinguish code changes, successful builds, installed builds and verified runtime behavior in your report.

## Place changes consistently

| Location | Responsibility |
| --- | --- |
| `lib/main.dart` | Startup, landscape handling, shared controller, navigation and lifecycle |
| `lib/widget/` | Reusable UI, including sticks, buttons, status bar and notices |
| `lib/pages/` | Screen composition and screen-specific state. Flight and Map share `flight.dart`. |
| `lib/util/` | Controller logic and tone generation |
| `lib/config/` | Shared typography, colors, icon and styling helpers |
| `test/` | Controller, layout, feedback and rendered-screen regression tests |

Discuss changes to this folder structure with the user first. Follow the existing Dart conventions and keep changes focused. Do not edit generated build products, plugin registrants or SDK caches.

## Preserve the interaction design

- Support both landscape directions. Keep the black background edge to edge, controls clear of cutouts and the navigation rail on the right. Keep square controls, dim outlines at rest and white outlines on interaction.
- Reuse `lib/config/style.dart`, the bundled Material Symbols SVGs, Space Grotesk Medium/Bold and IBM Plex Mono Medium. Compare rendered screens with the [Figma design](https://www.figma.com/design/n5HXdhJMUOk2ylKFVx4EGj/Monosa-FC-App?node-id=0-1). If direct inspection is unavailable, identify the reference used and avoid claiming exact parity.
- Keep independent pointer tracking for both sticks. On ordinary release, retain only throttle unless **Hold both sticks on release** is enabled. Handle cancellation, page changes and lifecycle resets separately. Verify the throttle side in both modes.
- Preserve **Show stick values**. Do not add a separate throttle-hold toggle or the keyboard instruction banner. Keep the HUD, heading and vertical speed independent of stick input.
- Keep joystick sounds off. Use `Controller.feedback` for feedback and `message(context, text)` for transient notices. Keep notices nonblocking and avoid Material snack bars.
- Keep flight and console actions simulated unless the user explicitly requests a hardware integration. Do not interpret console text as executable code. Treat BLE, Wi-Fi and UDP as deferred work.

## Verify and report

1. Check existing changes before editing. Preserve unrelated user work. Format only touched Dart files.
2. Run `flutter analyze` and `flutter test` when application code changes. Add a focused regression test for a bug fix.
3. For visual changes, render the affected screens using the README preview command. Check narrow phones, tablets and a camera cutout on each side. For input changes, test simultaneous touches, release and cancellation.
4. For native changes, compile the affected platform when available. For iOS destination errors, verify the exact selected device ID. A generic simulator build alone cannot validate that selection.
5. Report what passed and what remains unverified. Keep the docs aligned with changes to behavior, setup or native interfaces. Do not put signing credentials, Wi-Fi passwords or personal device IDs in documentation.
