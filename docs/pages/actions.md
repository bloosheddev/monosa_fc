# Return, Hold and Land

[All guides](../README.md) · [Source](../../lib/pages/flight.dart)

Available only in the connected test fixture, these three buttons on Flight and Map call `Controller.reset()` and show the selected action with a simulation notice. They leave the sample mode, route and recording state unchanged.

**Hold** clears current input. The separate [hold setting](../util/release.md) controls what happens when a finger lifts. Pressing Hold does not change that setting.

## Manual check

Enable hold, release both sticks off center, then tap Hold. Confirm both center and the setting remains enabled.
