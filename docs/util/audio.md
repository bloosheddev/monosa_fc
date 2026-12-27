# Audio alerts

[All guides](../README.md) · [Source](../../lib/util/alert_tone.dart)

Audio starts off. When enabled, [controller feedback](controller.md) skips audio for stick and Practice face button contact and active link loss. `AlertTone` caches a 55 ms, 820 Hz sine wave as mono 16-bit PCM WAV at 48 kHz.

The `monosa/alert` channel passes the bytes to native `play`. Missing plugins and platform errors leave the control usable. See [platform details](../../INFRASTRUCTURE.md).

## Manual check

Enable audio and compare a button tap with a stick drag. Verify audible output on a device because widget tests mock the channel.
