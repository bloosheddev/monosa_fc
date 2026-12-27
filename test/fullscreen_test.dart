import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monosa_fc/main.dart';
import 'package:monosa_fc/widget/button.dart';

void main() {
  testWidgets(
    'iPhone rotation moves the rail only when the camera changes sides',
    (t) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = const Size(932, 430);
        t.view.viewPadding = const FakeViewPadding(
          left: 62,
          right: 62,
          bottom: 18,
        );
        late MockStreamHandlerEventSink sink;
        t.binding.defaultBinaryMessenger.setMockStreamHandler(
          const EventChannel('monosa/cameraOnLeft'),
          MockStreamHandler.inline(
            onListen: (_, events) {
              sink = events;
            },
          ),
        );
        await t.pumpWidget(const Monosa(startInFlight: true));
        await t.pumpAndSettle();
        for (final left in [true, false, true]) {
          sink.success(left);
          await t.pumpAndSettle();
          final buttons = find.descendant(
            of: find.byKey(const ValueKey('navigation')),
            matching: find.byType(KeyBox),
          );
          final end = t.getRect(buttons.at(2)).right;
          expect(end, left ? greaterThan(920) : lessThanOrEqualTo(870));
        }
        await t.pumpWidget(const SizedBox());
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    },
  );
  for (final size in [
    const Size(1024, 768),
    const Size(1280, 800),
    const Size(932, 430),
    const Size(1200, 360),
    const Size(640, 360),
  ]) {
    testWidgets('Full landscape bounds and safe controls at $size', (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = size;
      for (final (left, right) in [(52.0, 0.0), (0.0, 52.0), (62.0, 62.0)]) {
        t.view.viewPadding = FakeViewPadding(
          left: left,
          right: right,
          bottom: 18,
        );
        await t.pumpWidget(const Monosa(startInFlight: true));
        await t.pumpAndSettle();
        for (final page in [
          'Flight',
          'Map',
          'Telemetry',
          'Settings',
          'Console',
          'Flight',
        ]) {
          await t.tap(find.text(page).first);
          await t.pumpAndSettle();
          final bounds = t.getRect(find.byKey(const ValueKey('dashboard')));
          expect(bounds.width, closeTo(size.width, .01));
          expect(bounds.height, closeTo(size.height, .01));
          expect(
            t.getRect(find.byKey(const ValueKey('navigation'))).right,
            closeTo(size.width, .01),
          );
          final rail = t.getRect(find.byKey(const ValueKey('navigation')));
          final tab = t.getCenter(find.text('Console').first);
          expect(tab.dx, closeTo(rail.center.dx - right / 2, .5));
          final buttons = find.descendant(
            of: find.byKey(const ValueKey('navigation')),
            matching: find.byType(KeyBox),
          );
          expect(buttons, findsNWidgets(5));
          for (var i = 0; i < 5; i++) {
            expect(
              t.getRect(buttons.at(i)).right,
              lessThanOrEqualTo(size.width - right),
            );
          }
          if (page == 'Map') {
            expect(t.getRect(find.byType(Image).first).left, closeTo(0, .01));
          }
          if (page == 'Flight') {
            expect(find.byType(Image), findsNothing);
            expect(find.text('N/A'), findsNWidgets(6));
            final stick = t.getRect(find.byKey(const ValueKey('stick0')));
            expect(stick.left, greaterThan(left));
            expect(stick.width, closeTo(stick.height, .01));
          }
        }
      }
      await t.pumpWidget(const SizedBox());
    });
  }
}
