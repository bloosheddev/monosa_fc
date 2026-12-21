# Haptic feedback

[All guides](../README.md) · [Source](../../lib/util/controller.dart)

Haptics start enabled. `Controller.feedback` requests `HapticFeedback.selectionClick()` independently of [audio alerts](audio.md). A stick requests feedback on pointer down, then movement updates only its position.

Settings switches apply the new value first. Turning haptics off suppresses the selection click for that tap. Physical response depends on the device.

## Manual check

On supported hardware, disable audio and touch a stick. Compare initial contact with continuous dragging, then repeat with haptics disabled.
