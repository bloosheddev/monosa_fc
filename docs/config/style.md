# Typography, colors and symbols

[All guides](../README.md) · [Source](../../lib/config/style.dart)

`txt` uses Space Grotesk for labels and IBM Plex Mono for readings. `sym` loads a tinted Material Symbols SVG from `assets/symbols/`. The [asset manifest](../../pubspec.yaml) registers the bundled resources.

`box` draws square borders. Use panel `#0B0C0D`, edge `#686B70`, divider `#333538`, lime `#BBF76D` and active white. `pair`, `heading`, `actionLabel` and `indicator` keep icon spacing and label sizes consistent.

`monosaWordmark()` pairs the same white 36 × 24 M with the MONOSA name on both the dashboard and the status bar. Check the mark against the black launcher icon when changing the brand.

## Manual check

Render the five [screen previews](../../README.md). Check icon rendering, monospaced values and selected outlines.
