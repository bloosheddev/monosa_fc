# Sensitivity and center dead zone

[All guides](../README.md) · [Source](../../lib/util/controller.dart)

`Controller.value` converts each axis to a signed integer for display. The dead zone options are 2%, 5% (default) and 10%. Sensitivity multiplies the remaining normalized magnitude by 0.65, 1.0 (default) or 1.4.

For magnitude `a` and dead zone `d`, clamp `((a - d) / (1 - d)) × sensitivity` to 0…1, restore the sign and round to percent. The knob still follows raw input.

## Manual check

At full travel, Low reads 65 in magnitude. Medium and High reach 100. A 4% offset reads zero with the default dead zone.
