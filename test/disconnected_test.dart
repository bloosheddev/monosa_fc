import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monosa_fc/main.dart';
import 'package:monosa_fc/widget/stick.dart';

void main() {
  testWidgets('Flight defaults to unavailable readings and inactive sticks', (
    t,
  ) async {
    await t.pumpWidget(const Monosa(startInFlight: true));
    await t.pumpAndSettle();
    for (final label in [
      'Disconnected',
      'Drone not found',
      'v0.1',
      'ALTITUDE',
      'DISTANCE',
      'GND SPEED',
      'VERT SPEED',
      'WIND',
      'FLIGHT TIME',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('N/A'), findsNWidgets(6));
    expect(find.text('m'), findsNWidgets(2));
    expect(find.text('m/s'), findsNWidgets(3));
    expect(find.byType(Image), findsNothing);
    for (final label in [
      'In flight',
      'Loiter',
      '090°',
      'Return',
      'Hold',
      'Land',
      'RC 01',
      'SYS 01',
      '4K / 30 FPS',
    ]) {
      expect(find.text(label), findsNothing);
    }
    expect(find.textContaining('REC'), findsNothing);
    for (final stick in t.widgetList<Stick>(find.byType(Stick))) {
      final pointer = await t.startGesture(
        t.getCenter(find.byWidget(stick)) + const Offset(12, -15),
      );
      await t.pump();
      expect(stick.m.touching, [false, false]);
      expect(stick.m.axes, [Offset.zero, Offset.zero]);
      await pointer.up();
    }
    await t.tap(find.text('Map'));
    await t.pumpAndSettle();
    expect(find.text('N/A'), findsNWidgets(6));
    expect(find.text('Return'), findsNothing);
    await t.tap(find.text('Flight'));
    await t.pumpAndSettle();
    expect(find.text('Drone not found'), findsOneWidget);
  });

  testWidgets('Disconnect clears held input and hides simulated data', (
    t,
  ) async {
    await t.pumpWidget(const Monosa(connected: true));
    await t.pumpAndSettle();
    expect(find.text('4K / 30 FPS'), findsNothing);
    final controller = t.widget<Stick>(find.byType(Stick).first).m;
    controller.move(0, const Offset(.5, -.5));
    controller.release(0);
    expect(controller.axes.first.dy, -.5);
    await t.pumpWidget(const Monosa(startInFlight: true));
    await t.pumpAndSettle();
    expect(controller.axes.first, Offset.zero);
    expect(find.text('Drone not found'), findsOneWidget);
    expect(find.text('84.2'), findsNothing);
    await t.pumpWidget(const Monosa(connected: true));
    await t.pumpAndSettle();
    expect(find.text('84.2'), findsOneWidget);
    expect(find.text('N/A'), findsNothing);
    await t.pumpWidget(const SizedBox());
  });
}
