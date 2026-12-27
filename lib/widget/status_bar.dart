import 'package:flutter/material.dart';
import '../config/style.dart';
import '../util/controller.dart';
import 'button.dart';

class VehicleStatus extends StatelessWidget {
  final Controller controller;
  final VoidCallback onBack;
  final double left;
  final bool connected;
  final bool practice;
  final String? droneName;
  const VehicleStatus({
    super.key,
    required this.controller,
    required this.onBack,
    required this.left,
    required this.connected,
    this.practice = false,
    this.droneName,
  });

  @override
  Widget build(BuildContext context) {
    const divider = SizedBox(
      height: 24,
      child: VerticalDivider(width: 1, color: line),
    );
    return Container(
      height: 72,
      padding: EdgeInsets.only(left: left + 28, right: 28),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: line)),
      ),
      child: Row(
        spacing: 24,
        children: [
          KeyBox(
            controller,
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RotatedBox(quarterTurns: 1, child: sym('arrow_downward', 20)),
                FittedBox(fit: BoxFit.scaleDown, child: txt('Back', 14)),
              ],
            ),
            onBack,
            width: 48,
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  const CustomPaint(size: Size(36, 24), painter: _Monogram()),
                  const SizedBox(width: 10),
                  const Text(
                    'MONOSA',
                    style: TextStyle(
                      fontFamily: 'Space',
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                      color: white,
                    ),
                  ),
                  const SizedBox(width: 26),
                  divider,
                  const SizedBox(width: 24),
                  if (practice)
                    pair('gamepad', 'Practice Mode')
                  else if (connected && droneName != null) ...[
                    txt(droneName!),
                    const SizedBox(width: 24),
                    indicator('Connected'),
                  ] else if (connected) ...[
                    indicator('In flight'),
                    const SizedBox(width: 48),
                    pair('my_location', 'Loiter'),
                  ] else ...[
                    Container(width: 8, height: 8, color: muted),
                    const SizedBox(width: 10),
                    txt('Disconnected', 16, muted),
                  ],
                ],
              ),
            ),
          ),
          if (connected && droneName == null && !practice) ...[
            pair('sensors', 'MAVLink 2'),
            divider,
            const SizedBox(width: 0),
            pair('satellite_alt', '19'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 2,
              children: [
                for (int i = 1; i <= 4; i++)
                  Container(width: 3, height: 3.75 * i, color: white),
              ],
            ),
            Row(
              spacing: 10,
              children: [sym('battery_5_bar', 24, lime), txt('84%')],
            ),
          ],
        ],
      ),
    );
  }
}

class _Monogram extends CustomPainter {
  const _Monogram();
  @override
  void paint(Canvas canvas, Size size) {
    final mark = Path()
      ..moveTo(0, 24)
      ..lineTo(6, 0)
      ..lineTo(13, 0)
      ..lineTo(17, 10)
      ..lineTo(27, 0)
      ..lineTo(36, 0)
      ..lineTo(30, 24)
      ..lineTo(22, 24)
      ..lineTo(25, 11)
      ..lineTo(15, 21)
      ..lineTo(11, 11)
      ..lineTo(8, 24)
      ..close();
    canvas.drawPath(mark, Paint()..color = white);
  }

  @override
  bool shouldRepaint(_Monogram old) => false;
}
