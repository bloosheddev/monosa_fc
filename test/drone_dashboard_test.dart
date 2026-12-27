import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monosa_fc/main.dart';
import 'mavlink_fixtures.dart';

void main() {
  for (final size in [const Size(640, 360), const Size(1024, 768)]) {
    testWidgets(
      'One tap opens the correct vehicle and Back returns at $size',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = size;
        Future<void> tap(String name) async {
          await t.tap(find.text(name).first);
          await t.pumpAndSettle();
        }

        for (final left in [true, false]) {
          t.view.viewPadding = FakeViewPadding(
            left: left ? 44 : 0,
            right: left ? 0 : 44,
            bottom: 12,
          );
          final r = TestReceiver();
          await t.pumpWidget(Monosa(receiver: r));
          await t.pumpAndSettle();
          expect(find.text('Drone dashboard'), findsOneWidget);
          expect(find.textContaining('demo'), findsNothing);
          r.ingest(heartbeat, '192.0.2.1');
          r.ingest(heartbeat, '192.0.2.2');
          await t.pumpAndSettle();
          await tap('UDP · 192.0.2.2');
          expect(find.text('Armed'), findsOneWidget);
          expect(find.text('N/A'), findsNWidgets(6));
          expect(find.text('Connected'), findsOneWidget);
          expect(find.text('Return'), findsNothing);
          expect(
            t.getCenter(find.text('Back')).dx,
            lessThan(t.getTopLeft(find.text('MONOSA')).dx),
          );
          r.ingest(position, '192.0.2.2');
          await t.pump();
          expect(find.text('12.3'), findsOneWidget);
          await tap('Telemetry');
          expect(find.text('5.0 m/s'), findsOneWidget);
          await tap('Back');
          await tap('UDP · 192.0.2.1');
          expect(find.text('N/A'), findsNWidgets(6));
          await t.pump(const Duration(seconds: 6));
          await t.pumpAndSettle();
          expect(find.text('Drone dashboard'), findsOneWidget);
          await tap('Open Flight offline');
          expect(find.text('Drone not found'), findsOneWidget);
          await t.binding.handlePopRoute();
          await t.pumpAndSettle();
          expect(find.text('Drone dashboard'), findsOneWidget);
          await t.pumpWidget(const SizedBox());
          r.dispose();
        }
      },
      variant: const TargetPlatformVariant(<TargetPlatform>{
        TargetPlatform.iOS,
        TargetPlatform.android,
      }),
    );
  }
}
