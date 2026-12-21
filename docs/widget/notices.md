# Transient notices

[All guides](../README.md) · [Source](../../lib/widget/notice.dart)

Call `message(context, text)` below `NoticeLayer`. The nearest layer displays a centered, outlined message for 1,450 ms. A new message replaces the current one and restarts the timer.

`IgnorePointer` lets touches pass through and a live region announces the text. Page changes clear the notice. Disposal cancels the timer.

## Manual check

Tap Photo then Return quickly. Verify only the Return notice remains and switching tabs clears it immediately.
