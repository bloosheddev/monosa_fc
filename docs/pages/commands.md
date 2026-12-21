# Quick commands and responses

[All guides](../README.md) · [Source](../../lib/pages/console.dart)

`run` trims surrounding whitespace and ignores empty submissions. Matching is case-sensitive. The `commands` map supplies shortcut labels and the help list. The `responses` map supplies canned output.

| Input | Output |
| --- | --- |
| `help` | Shortcut names plus `clear` |
| `mavlink status` | System ID, protocol, example transport, loss and latency |
| `commander status` | Vehicle type, arming, mode and failsafe |
| `gps status` | Fix, satellite count and HDOP |
| `listener battery_status` | Charge, voltage, current and consumption |
| `ver all` | Simulated firmware and vehicle |
| `clear` | Clears the [visible log](log.md) |

When adding a simulated query, update both maps and the project README.

## Manual check

Try `help`, then `HELP`. Only the lowercase input should list commands.
