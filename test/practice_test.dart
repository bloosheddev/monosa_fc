import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:monosa_fc/main.dart';
import 'package:monosa_fc/util/controller.dart';
import 'package:monosa_fc/util/gamepad.dart';

void main() {
  test('Gamepad axes follow mode, dead zone, sensitivity and release', () {
    final m = Controller();
    addTearDown(m.dispose);
    m.move(0, const Offset(1, -1));
    m.move(1, const Offset(-1, 1));
    expect(gamepadReport(m, 5), [5, 0, 127, 129, 129, 127]);
    m.mode2 = false;
    expect(gamepadReport(m, 0), [0, 0, 127, 127, 129, 129]);
    m.release(0);
    m.release(1);
    expect(gamepadReport(m, 0), [0, 0, 0, 127, 0, 0]);
    m.sensitivity = 0;
    m.move(0, const Offset(.04, -1));
    expect(gamepadReport(m, 0), [0, 0, 0, 83, 0, 173]);
    m.hold = true;
    m.release(0);
    expect(gamepadReport(m, 0)[5], 173);
    m.release(0, cancel: true);
    expect(gamepadReport(m, 0)[5], 0);
  });

  test('Vertical pitch changes only the fourth axis in both layouts', () {
    final m = Controller();
    addTearDown(m.dispose);
    for (final mode2 in [true, false]) {
      m.mode2 = mode2;
      final pitch = mode2 ? 1 : 0;
      for (final y in [-1.0, 1.0]) {
        m.move(pitch, Offset(0, y));
        expect(gamepadReport(m, 0), [0, 0, 0, 0, 0, y < 0 ? 129 : 127]);
        m.release(pitch);
        expect(gamepadReport(m, 0), Uint8List(6));
      }
    }
  });

  const channel = MethodChannel('monosa/practice');
  testWidgets('Practice is opt-in, selects a paired Mac and stops on exit', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(932, 430);
    t.view.viewPadding = const FakeViewPadding(left: 52, right: 52, bottom: 18);
    final calls = <MethodCall>[];
    final messenger = t.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
    Future<void> state(String phase, String message) async {
      await messenger.handlePlatformMessage(
        channel.name,
        channel.codec.encodeMethodCall(
          MethodCall('state', {
            'phase': phase,
            'message': message,
            'hosts': [
              {'name': 'Test Mac', 'id': 'host1'},
            ],
          }),
        ),
        (_) {},
      );
      await t.pumpAndSettle();
    }

    await t.pumpWidget(const Monosa());
    await t.pumpAndSettle();
    for (final label in ['Settings', 'Practice Mode']) {
      await t.tap(find.text(label));
      await t.pumpAndSettle();
    }
    expect(find.text('Local practice'), findsOneWidget);
    final left = find.byKey(const ValueKey('practice0'));
    await t.drag(left, const Offset(15, -25));
    await t.pumpAndSettle();
    expect(calls, isEmpty);
    final bounds = t.getRect(left);
    const scale = (430 - 18) / 800;
    final right = t.getRect(find.byKey(const ValueKey('practice1')));
    expect(bounds.bottom, closeTo(430 - 18 - 28 * scale, .01));
    expect(right.bottom, closeTo(bounds.bottom, .01));
    expect(bounds.left, closeTo(52 + 28 * scale, .01));
    expect(right.right, closeTo(932 - 52 - (104 + 28) * scale, .01));
    expect(bounds.width, greaterThan(180));
    expect(bounds.width, closeTo(bounds.height, .01));
    expect(find.text('Start Bluetooth'), findsNothing);
    await t.tap(find.text('Bluetooth'));
    await t.pumpAndSettle();
    expect(calls, isEmpty);
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    expect(t.getRect(left), bounds);
    await t.tap(find.text('Bluetooth'));
    await t.pumpAndSettle();
    await t.tap(find.text('Start Bluetooth'));
    expect(calls.last.method, 'start');
    await state('idle', 'Access denied');
    expect(find.text('Access denied'), findsWidgets);
    await t.tap(find.text('Start Bluetooth'));
    await state('ready', 'Choose computer');
    await t.tap(find.text('Pair Mac'));
    expect(calls.last.method, 'pair');
    await t.tap(find.text('Test Mac'));
    expect(calls.last.arguments, 'host1');
    await state('connected', 'Test Mac');
    expect(find.text('Connected to Test Mac'), findsOneWidget);
    expect(find.text('Pair Mac'), findsNothing);
    expect(t.getRect(left), bounds);
    await t.tap(find.text('Bluetooth'));
    await t.pumpAndSettle();
    expect(find.text('Disconnect'), findsOneWidget);
    await t.tap(find.text('Done'));
    await t.pumpAndSettle();
    expect(t.getRect(left), bounds);
    final a = await t.startGesture(t.getCenter(left) + const Offset(20, -26));
    final b = await t.startGesture(
      t.getCenter(find.byKey(const ValueKey('practice1'))) +
          const Offset(-10, 12),
    );
    await t.pump(const Duration(milliseconds: 24));
    expect(calls.last.method, 'report');
    expect((calls.last.arguments as Uint8List).skip(2), everyElement(isNot(0)));
    await a.up();
    await b.up();
    await t.pump(const Duration(milliseconds: 24));
    final held = calls.last.arguments as Uint8List;
    expect(held[3], greaterThan(127));
    expect(held.sublist(4), [0, 0]);
    await t.tap(find.text('Center sticks'));
    await t.pump(const Duration(milliseconds: 24));
    expect(calls.last.arguments, Uint8List(6));
    final press = await t.startGesture(t.getCenter(find.text('A')));
    expect((calls.last.arguments as Uint8List).first, 1);
    await press.cancel();
    expect((calls.last.arguments as Uint8List).first, 0);
    await state('idle', 'Computer disconnected');
    expect(find.text('Computer disconnected'), findsOneWidget);
    await t.tap(find.text('Flight'));
    await t.pumpAndSettle();
    expect(calls.last.method, 'stop');
    expect(find.text('Drone not found'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}
