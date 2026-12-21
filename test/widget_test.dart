import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monosa_fc/main.dart';

void main() {
  testWidgets('Landscape controller, independent touches and navigation', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(932, 430);
    await t.pumpWidget(const Monosa(connected: true));
    await t.pump();
    final a = await t.startGesture(
      t.getCenter(find.byKey(const ValueKey('stick0'))) + const Offset(20, -28),
    );
    final b = await t.startGesture(
      t.getCenter(find.byKey(const ValueKey('stick1'))) + const Offset(30, -20),
    );
    await t.pump();
    expect(find.textContaining('THR +'), findsOneWidget);
    await a.up();
    await b.up();
    await t.pump();
    expect(find.textContaining('YAW 0   PITCH 0   ROLL 0'), findsOneWidget);
    for (final page in ['Map', 'Telemetry', 'Settings', 'Console']) {
      await t.tap(find.text(page).first);
      await t.pumpAndSettle();
    }
    await t.tap(find.text('Clear'));
    await t.pump();
    expect(find.text('Log cleared'), findsOneWidget);
    await t.tap(find.text('gps status'));
    await t.pump();
    expect(find.textContaining('HDOP'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}
