import 'dart:math' as math;
import 'dart:ui' show SemanticsAction;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monosa_fc/main.dart';
import 'package:monosa_fc/pages/drone_dashboard.dart';
import 'package:monosa_fc/pages/settings.dart';
import 'package:monosa_fc/widget/button.dart';
import 'package:monosa_fc/widget/status_bar.dart';

import 'mavlink_fixtures.dart';

void main() {
  const platforms = TargetPlatformVariant(<TargetPlatform>{
    TargetPlatform.iOS,
    TargetPlatform.android,
  });

  for (final size in [const Size(640, 360), const Size(1024, 768)]) {
    testWidgets(
      'One tap opens the correct vehicle and Back returns at $size',
      (t) async {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = size;
        addTearDown(t.view.reset);
        Future<void> tap(String name) async {
          await t.tap(find.text(name).first);
          await t.pumpAndSettle();
        }

        for (final left in [true, false]) {
          final insets = FakeViewPadding(
            left: left ? 44 : 0,
            right: left ? 0 : 44,
            bottom: 12,
          );
          t.view.viewPadding = insets;
          final r = TestReceiver();
          await t.pumpWidget(Monosa(receiver: r));
          await t.pumpAndSettle();
          expect(find.text('Drone dashboard'), findsOneWidget);
          expect(find.textContaining('demo'), findsNothing);
          _checkDashboardActions(t);
          r.ingest(heartbeat, '192.0.2.1');
          r.ingest(heartbeat, '192.0.2.2');
          await t.pumpAndSettle();
          expect(find.text('UDP · 192.0.2.2'), findsOneWidget);
          _checkDashboardActions(t);
          await tap('UDP · 192.0.2.2');
          expect(find.text('Armed'), findsOneWidget);
          expect(find.text('N/A'), findsNWidgets(6));
          expect(find.text('Connected'), findsOneWidget);
          expect(find.text('Return'), findsNothing);
          final back = find.bySemanticsLabel('Back');
          final scale = math.min(
            (size.width - insets.left - insets.right) / 1280,
            (size.height - insets.bottom) / 800,
          );
          _checkBack(t, back, safeLeft: insets.left, scale: scale);
          r.ingest(position, '192.0.2.2');
          await t.pump();
          expect(find.text('12.3'), findsOneWidget);
          await tap('Telemetry');
          expect(find.text('5.0 m/s'), findsOneWidget);
          await t.tap(back);
          await t.pumpAndSettle();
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
      variant: platforms,
    );
  }

  testWidgets(
    'Settings opens Practice from a text-only shortcut on Android only',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1280, 800);
      addTearDown(t.view.reset);
      await t.pumpWidget(const Monosa());
      await t.pumpAndSettle();
      final settings = find.descendant(
        of: find.byType(DroneDashboard),
        matching: find.text('Settings'),
      );
      final settingsButton = find.ancestor(
        of: settings,
        matching: find.byType(KeyBox),
      );
      expect(t.getRect(settingsButton), const Rect.fromLTWH(1100, 14, 148, 56));
      await t.tap(settings);
      await t.pumpAndSettle();
      expect(find.text('Controller settings'), findsOneWidget);

      final practice = find.descendant(
        of: find.byType(Settings),
        matching: find.text('Practice Mode'),
      );
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        expect(practice, findsNothing);
        expect(find.bySemanticsLabel('Practice Mode'), findsNothing);
        return;
      }

      expect(practice, findsOneWidget);
      final shortcut = find.ancestor(
        of: practice,
        matching: find.byType(KeyBox),
      );
      expect(shortcut, findsOneWidget);
      expect(
        find.descendant(of: shortcut, matching: find.byType(SvgPicture)),
        findsNothing,
      );
      expect(
        find.descendant(of: shortcut, matching: find.byType(Icon)),
        findsNothing,
      );

      await t.tap(practice);
      await t.pumpAndSettle();
      expect(find.text('Local practice'), findsOneWidget);
      expect(find.text('Practice Mode'), findsOneWidget);
      await t.tap(find.bySemanticsLabel('Back'));
      await t.pumpAndSettle();
      expect(find.text('Controller settings'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    },
    variant: platforms,
  );
}

void _checkDashboardActions(WidgetTester t) {
  final dashboard = find.byType(DroneDashboard);
  expect(find.text('Practice Mode'), findsNothing);
  expect(find.bySemanticsLabel('Practice Mode'), findsNothing);

  final label = find.descendant(of: dashboard, matching: find.text('Settings'));
  final button = find.ancestor(of: label, matching: find.byType(KeyBox));
  final icon = find.descendant(of: button, matching: find.byType(SvgPicture));
  expect(label, findsOneWidget);
  expect(button, findsOneWidget);
  expect(icon, findsOneWidget);
  expect(
    t.widget<SvgPicture>(icon).bytesLoader,
    isA<SvgAssetLoader>().having(
      (loader) => loader.assetName,
      'asset name',
      'assets/symbols/settings.svg',
    ),
  );

  final content = t.getRect(icon).expandToInclude(t.getRect(label));
  final center = t.getCenter(button);
  expect(content.center.dx, closeTo(center.dx, .01));
  expect(content.center.dy, closeTo(center.dy, .01));
  expect(t.getCenter(icon).dy, closeTo(t.getCenter(label).dy, .01));
}

void _checkBack(
  WidgetTester t,
  Finder back, {
  required double safeLeft,
  required double scale,
}) {
  expect(back, findsOneWidget);
  final semantics = t.getSemantics(back).getSemanticsData();
  expect(semantics.flagsCollection.isButton, isTrue);
  expect(semantics.hasAction(SemanticsAction.tap), isTrue);

  final header = find.byType(VehicleStatus);
  final button = find.descendant(of: header, matching: find.byType(KeyBox));
  expect(button, findsOneWidget);
  final bounds = t.getRect(button);
  expect(t.getRect(back), bounds);
  expect((bounds.left - safeLeft) / scale, closeTo(12, .01));
  expect(bounds.top / scale, closeTo(12, .01));
  expect(bounds.width / scale, closeTo(48, .01));
  expect(bounds.height / scale, closeTo(48, .01));
  expect(bounds.right, lessThan(t.getTopLeft(find.text('MONOSA')).dx));

  expect(
    find.descendant(of: button, matching: find.byType(RichText)),
    findsNothing,
  );
  final arrow = find.descendant(of: button, matching: find.byType(SvgPicture));
  expect(arrow, findsOneWidget);
  expect(
    t.widget<SvgPicture>(arrow).bytesLoader,
    isA<SvgAssetLoader>().having(
      (loader) => loader.assetName,
      'asset name',
      'assets/symbols/arrow_downward.svg',
    ),
  );
  expect(t.getCenter(arrow).dx, closeTo(bounds.center.dx, .01));
  expect(t.getCenter(arrow).dy, closeTo(bounds.center.dy, .01));
}
