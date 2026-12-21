# Right navigation rail

[All guides](README.md) · [Source](../lib/main.dart)

The rail centers five tabs above the signal icon and `v0.1` version label. The top area is empty. Its five [buttons](widget/buttons.md) select Flight, Map, Telemetry, Console and Settings in that order. Keep `names`, `icons` and the `IndexedStack` children in sync.

Each tap dismisses focus and resets both sticks, even when reselecting the same page. The stack keeps screen state such as [console history](pages/log.md) mounted. A change of page clears the active [notice](widget/notices.md).

Android [Practice Mode](pages/practice.md) opens from Settings. Selecting any rail tab exits practice and ends Bluetooth output.

## Manual check

Enter a console command, select another tab and return. Verify the log remains and the active tab has a white border.
