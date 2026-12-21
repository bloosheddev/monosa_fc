# Practice Mode

[All guides](../README.md) · [Flutter screen](../../lib/pages/practice.dart) · [Gamepad mapping](../util/gamepad.md)

Open **Settings → Practice Mode** on Android. Both sticks work locally without a Bluetooth connection. You can check movements using **Show stick values** and clear held input with **Center sticks**. This page does not arm a drone, transmit MAVLink or change the Flight connection.

## Pair with a Mac

1. Turn on Bluetooth on both devices. Tap **Start Bluetooth** on the phone. Approve Nearby devices access if prompted.
2. For a new pairing, tap **Pair Mac** and allow the phone to be visible. Open **System Settings → Bluetooth** on the Mac, select the phone and confirm matching pairing codes. The advertised name may be the phone's name.
3. Tap **Refresh** on the phone if needed. Select the Mac from the paired devices list. Verify the name and address before selecting. Already paired devices can skip step 2.
4. Wait for **Connected to** followed by the computer name. Keep Monosa in the foreground. Open RO-DRONE on the Mac and check each stick separately before trying both together.
5. Tap **Disconnect** to return to local practice. Leaving the page also stops the gamepad. The pairing stays saved in Android.

## Troubleshooting

- An empty list means Android returned no bonded devices. Pair from the Mac while the phone is visible. Refresh after completing pairing.
- If Android denies access, allow Nearby devices for Monosa FC in Android Settings. If Bluetooth registration fails, close other phone apps acting as gamepads and retry. Some Android devices do not expose the HID device profile.
- A Bluetooth connection alone cannot establish that Roblox accepts the controller. If it ignores the sticks, first check whether macOS recognizes a game controller. Reopen Roblox with the controller already connected.
- After leaving the app or losing the link, start Bluetooth again and reselect the Mac. No automatic reconnection runs.

## Manual check

Confirm Flight still shows Drone not found before and after practice. Try both layouts, lift each stick separately and verify the hold setting. Test A, B, X and Y, center the sticks, then disconnect during a drag. Verify the Mac stops receiving input. The widget tests simulate Android callbacks. Physical pairing and game support require both devices.
