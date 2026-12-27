# Haptic feedback

[All guides](../README.md) · [Source](../../lib/util/controller.dart)

**Settings → Haptic feedback** starts on each session. The switch applies immediately. Turning it off suppresses feedback for that tap, and turning it back on requests a selection click. [Audio alerts](audio.md) remain independent.

| Event | Flutter request |
| --- | --- |
| Ordinary button, navigation or settings change | Selection click |
| Initial contact on an enabled stick or Practice face button | Light impact |
| Tap a vehicle row | Medium impact |
| Selected vehicle disappears while the app is resumed | Heavy impact |

The dashboard requests one impact when the active link disappears. A manual Back action uses normal button feedback. Backgrounding, unselected vehicle expiry, repeated packets and stale measurements do not request a loss impact. Stick movement, release and cancellation produce no extra pulses. Stick and Practice face contacts and link loss never play an audio alert.

## Manual check

On supported hardware, turn audio off and compare navigation with a vehicle tap. Stop the active heartbeat stream for five seconds and check for one stronger impact when the dashboard returns. Repeat with haptics disabled. In Android Practice Mode, touch both sticks and drag continuously. Each initial contact should request one pulse. Device capabilities and system settings determine the physical response.
