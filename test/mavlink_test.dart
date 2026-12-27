import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:monosa_fc/util/mavlink.dart';

import 'mavlink_fixtures.dart';

void main() {
  test('Real UDP socket receives a MAVLink 1 heartbeat and position', () async {
    final receiver = MavlinkReceiver(port: 0);
    addTearDown(receiver.dispose);
    await receiver.start();
    final port = int.parse(receiver.status.split(' ').last);
    final sender = await RawDatagramSocket.bind(
      InternetAddress.loopbackIPv4,
      0,
    );
    addTearDown(sender.close);
    final received = Completer<void>();
    receiver.addListener(() {
      if (receiver.vehicles.isNotEmpty && !received.isCompleted) {
        received.complete();
      }
    });
    sender.send(
      frame(
        'fe09002a010000000000020380040381affe1c002a012164000000000000000000000000000000393000002c01900156ff00004ffb',
      ),
      InternetAddress.loopbackIPv4,
      port,
    );
    await received.future.timeout(const Duration(seconds: 3));
    final v = receiver.vehicles.values.single;
    expect(v.version, 1);
    expect(v.altitude, 12.345);
    expect(v.groundSpeed, 5);
    expect(v.verticalSpeed, 1.7);
  });
  testWidgets(
    'Reject invalid packets, expire measurements and links separately',
    (t) async {
      final r = MavlinkReceiver();
      const ip = '192.0.2.1';
      for (final bytes in [
        position,
        heartbeat.sublist(0, 13),
        Uint8List.fromList(heartbeat)..last = 0,
        frame('fd090000002a01000000000000000608000403df44'),
        Uint8List.fromList([...heartbeat, ...List.filled(13, 0)])..[2] = 1,
      ]) {
        r.ingest(bytes, ip);
      }
      expect(r.vehicles, isEmpty);
      r.ingest(heartbeat, ip);
      r.ingest(position, ip);
      expect(r.vehicles.values.single.groundSpeed, 5);
      await t.pump(const Duration(seconds: 3));
      r.ingest(heartbeat, ip);
      await t.pump(const Duration(seconds: 2));
      expect(r.vehicles.values.single.altitude, isNull);
      await t.pump(const Duration(seconds: 3));
      expect(r.vehicles, isEmpty);
      r.dispose();
    },
  );
}
