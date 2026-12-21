# Bluetooth gamepad reports

[All guides](../README.md) · [Report encoder](../../lib/util/gamepad.dart) · [Android HID implementation](../../android/app/src/main/kotlin/com/monosa/monosa_fc/PracticePad.kt)

[Practice Mode](../pages/practice.md) sends standard gamepad input over Bluetooth Classic HID. The Flutter encoder uses the same dead zone and sensitivity as the [stick readout](../pages/readout.md). Each signed axis ranges from −127 to +127. Left and up are negative. Android supplies report ID 1 separately from the six payload bytes.

| Byte | Input | Mode 2 | Mode 1 |
| --- | --- | --- | --- |
| 0–1 | Button mask | A, B, X, Y in bits 0–3 | Same |
| 2 | X, yaw | Left horizontal | Left horizontal |
| 3 | Y, throttle | Left vertical | Right vertical |
| 4 | Z, roll | Right horizontal | Right horizontal |
| 5 | Rx, pitch | Right vertical | Left vertical |

The four HID usages run consecutively from `0x30` through `0x33`. [Chromium on macOS](https://github.com/chromium/chromium/blob/main/device/gamepad/gamepad_device_mac.mm) subtracts `0x30` for raw axis indices. Pitch uses Rx so it appears at index 3. The old Rz usage placed it at index 5.

Mode 1 exchanges the physical vertical inputs while preserving gamepad channel assignments. The receiving game controls its own interpretation of axes and buttons. The transmitted center is zero on all axes.

Movement is coalesced every 16 ms while connected. Button changes send immediately. On pause or shutdown Android attempts to send six zero bytes. Delivery cannot be guaranteed after radio loss.

## Manual check

Run `flutter test test/practice_test.dart` and compare the four axes with a gamepad tester on the Mac. Verify the selected throttle axis holds on release. Center sticks clears it.
