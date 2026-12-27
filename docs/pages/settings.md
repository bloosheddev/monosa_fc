# Controller settings

[All guides](../README.md) · [Source](../../lib/pages/settings.dart)

Settings changes the shared [controller](../util/controller.md) for this session. The stick previews show the current axis labels and ignore pointer input.

| Group | Defaults | Details |
| --- | --- | --- |
| Stick layout | Mode 2, hold off, values on | [Mapping](../util/mapping.md), [release](../util/release.md), [readout](readout.md) |
| Stick response | Medium, 5% | [Response](../util/response.md) |
| Feedback | Haptics on, audio off | [Haptics](../util/haptics.md), [audio](../util/audio.md) |

The page uses [tabs and switches](switches.md). Preferences survive page changes and reset when the dashboard is recreated.

On Android, the 208 × 44 **Practice Mode** button sits beside the title, aligned with the right edge of the response card. This text-only action is the entry point to the [practice screen](practice.md). The current stick settings apply to both local practice and wireless gamepad output. iOS omits this button.

## Manual check

Choose Mode 1 and disable Show stick values. Visit Flight and return to Settings to verify both choices remain.
