import 'dart:typed_data';
import 'controller.dart';

// Keep in sync with PracticePad.kt. Report ID 1 is supplied by Android.
// Standard gamepad Y axes are negative at the top of their travel.
Uint8List gamepadReport(Controller m, int buttons) {
  int axis(double value) => (127 * m.response(value)).round() & 0xff;
  return Uint8List.fromList([
    buttons & 0xff,
    buttons >> 8,
    axis(m.axes.first.dx),
    axis(m.axes[m.throttle].dy),
    axis(m.axes.last.dx),
    axis(m.axes[1 - m.throttle].dy),
  ]);
}
