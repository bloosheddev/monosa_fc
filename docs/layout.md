# Landscape and full screen

[All guides](README.md) · [Source](../lib/main.dart)

Startup requests both landscape directions and immersive sticky mode. `Dashboard` scales controls against a 1280 × 800 reference and gives extra width to the page. A portrait viewport uses a quarter turn with remapped safe insets.

The iOS `monosa/cameraOnLeft` stream lets the [navigation rail](navigation.md) reach the right edge when the cutout is on the left and a left inset exists. Otherwise the right inset is preserved. See [native setup](../INFRASTRUCTURE.md).

## Manual check

Check both landscape directions with a cutout. Verify the outer rail buttons and left stick remain accessible.
