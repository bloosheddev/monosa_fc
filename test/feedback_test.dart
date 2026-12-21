import 'dart:typed_data' show Endian;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monosa_fc/main.dart';
import 'package:monosa_fc/util/alert_tone.dart';

void main() {
  testWidgets('HTML tone on enable and buttons, silent sticks and disable', (
    t,
  ) async {
    final sounds = <Uint8List>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      AlertTone.channel,
      (call) async {
        expect(call.method, 'play');
        sounds.add(call.arguments as Uint8List);
        return null;
      },
    );
    await t.pumpWidget(const Monosa(connected: true));
    await t.tap(find.text('Settings'));
    await t.pumpAndSettle();
    expect(sounds, isEmpty);
    await t.tap(find.text('Audio alerts'));
    await t.pumpAndSettle();
    final wave = ByteData.sublistView(sounds.single);
    expect(wave.getUint32(24, Endian.little), 48000);
    expect(wave.lengthInBytes, 44 + 2640 * 2);
    for (int i = 0; i < 2640; i++) {
      expect(
        wave.getInt16(44 + i * 2, Endian.little),
        (math.sin(2 * math.pi * i * 820 / 48000) * .03 * 32767).round(),
      );
    }
    await t.tap(find.text('Flight'));
    await t.pumpAndSettle();
    for (int i = 0; i < 2; i++) {
      await t.drag(find.byKey(ValueKey('stick$i')), const Offset(12, 12));
    }
    await t.pumpAndSettle();
    expect(sounds.length, 2);
    await t.tap(find.text('Settings'));
    await t.pumpAndSettle();
    await t.tap(find.text('Audio alerts'));
    await t.pumpAndSettle();
    expect(sounds.length, 3);
    await t.pumpWidget(const SizedBox());
  });
  testWidgets('Centered notices replace, expire and clear on navigation', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(1280, 800);
    await t.pumpWidget(const Monosa(connected: true));
    final notice = find.byKey(const ValueKey('notice'));
    await t.tap(find.text('Return'));
    await t.pump();
    expect(t.getRect(notice).center.dx, 588);
    expect(t.getRect(notice).top, 215);
    expect(find.byType(SnackBar), findsNothing);
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Hold'));
    await t.pump();
    expect(find.text('Return · simulation only'), findsNothing);
    await t.pump(const Duration(milliseconds: 1449));
    expect(find.text('Hold · simulation only'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 1));
    expect(notice, findsNothing);
    await t.tap(find.text('Land'));
    await t.pump();
    await t.tap(find.text('Map'));
    await t.pump();
    expect(notice, findsNothing);
    await t.pumpWidget(const SizedBox());
  });
}
