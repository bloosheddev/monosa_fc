import 'dart:typed_data';
import 'package:monosa_fc/util/mavlink.dart';

// Captured from pymavlink common dialect, system 42, component 1.
Uint8List frame(String hex) => Uint8List.fromList([
  for (var i = 0; i < hex.length; i += 2)
    int.parse(hex.substring(i, i + 2), radix: 16),
]);
final heartbeat = frame('fd090000002a01000000000000000203800403f13e');
final position = frame(
  'fd1a0000002a0121000064000000000000000000000000000000393000002c01900156ff27f6',
);

class TestReceiver extends MavlinkReceiver {
  @override
  String get status => 'Waiting for a MAVLink heartbeat on UDP 14550';
  @override
  Future<void> start() async {}
}
