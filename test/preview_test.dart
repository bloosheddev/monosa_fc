import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monosa_fc/main.dart';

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
    await t.pumpWidget(RepaintBoundary(key: key, child: const Monosa()));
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
      'Flight',
      'Map',
      'Telemetry',
      'Console',
      'Settings',
      'Practice Mode',
      'Bluetooth',
      'Demo',
    ]) {
      if (label == 'Demo') {
        await t.tap(find.text('Done'));
        await t.pumpAndSettle();
        await t.pumpWidget(
          RepaintBoundary(key: key, child: const Monosa(connected: true)),
        );
      }
      await t.tap(find.text(label == 'Demo' ? 'Flight' : label).first);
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
  });
}
