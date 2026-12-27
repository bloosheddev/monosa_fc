import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monosa_fc/main.dart';

import 'mavlink_fixtures.dart';

void main() {
  testWidgets('reference screens', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(1280, 800);
    await t.runAsync(() async {
      await (FontLoader('Space')
            ..addFont(rootBundle.load('assets/space-500.ttf'))
            ..addFont(rootBundle.load('assets/space-700.ttf')))
          .load();
      await (FontLoader(
        'Plex',
      )..addFont(rootBundle.load('assets/plex.ttf'))).load();
    });
    final key = GlobalKey();
    final receiver = TestReceiver();
    await t.pumpWidget(
      RepaintBoundary(
        key: key,
        child: Monosa(receiver: receiver),
      ),
    );
    await t.runAsync(() async {
      for (final name in ['flight', 'terrain']) {
        await precacheImage(
          AssetImage('assets/$name.png'),
          t.element(find.byType(Scaffold)),
        );
      }
    });
    await t.pumpAndSettle();
    for (final label in [
      'Dashboard',
      'Vehicles',
      'Live Flight',
      'Live Telemetry',
      'Flight',
      'Map',
      'Telemetry',
      'Console',
      'Settings',
      'Practice Mode',
      'Bluetooth',
      'Fixture',
    ]) {
      if (label == 'Vehicles') {
        receiver.ingest(heartbeat, '192.0.2.1');
        receiver.ingest(position, '192.0.2.1');
        await t.pumpAndSettle();
      }
      if (label == 'Flight') {
        await t.tap(find.bySemanticsLabel('Back'));
        await t.pumpAndSettle();
      }
      if (label == 'Fixture') {
        await t.tap(find.text('Done'));
        await t.pumpAndSettle();
        await t.pumpWidget(
          RepaintBoundary(key: key, child: const Monosa(connected: true)),
        );
      }
      final action = switch (label) {
        'Dashboard' || 'Vehicles' => null,
        'Live Flight' => 'MAVLink 42',
        'Live Telemetry' => 'Telemetry',
        'Flight' => 'Open Flight offline',
        'Fixture' => 'Flight',
        _ => label,
      };
      if (action != null) await t.tap(find.text(action).first);
      await t.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject() as RenderRepaintBoundary;
      await t.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        expect(data, isNotNull);
        final folder = Platform.environment['MONOSA_PREVIEWS'];
        if (folder != null) {
          await File(
            '$folder/flutter-$label.png',
          ).writeAsBytes(data!.buffer.asUint8List());
        }
        image.dispose();
      });
    }
    await t.pumpWidget(const SizedBox());
    receiver.dispose();
  });
}
