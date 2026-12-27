import 'package:flutter/material.dart';
import '../config/style.dart';
import '../util/mavlink.dart';

class Telemetry extends StatelessWidget {
  final Vehicle? vehicle;
  const Telemetry({super.key, this.vehicle});
  Widget card(String icon, String title, Map<String, String> values) =>
      Expanded(
        child: Container(
          decoration: box(),
          padding: const EdgeInsets.fromLTRB(23, 21, 23, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              heading(icon, title),
              const SizedBox(height: 20),
              for (final e in values.entries)
                Container(
                  height: 48,
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: line)),
                  ),
                  child: Row(
                    children: [
                      txt(e.key, 16, muted),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FittedBox(
                          alignment: Alignment.centerRight,
                          fit: BoxFit.scaleDown,
                          child: txt(
                            e.value,
                            16,
                            e.key == values.keys.first ? lime : white,
                            true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
  @override
  Widget build(BuildContext context) {
    final v = vehicle;
    if (v == null) return _sample();

    String reading(double? value, String unit) =>
        value == null ? 'N/A' : '${value.toStringAsFixed(1)} $unit';

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 24,
        children: [
          Row(
            children: [
              txt('Telemetry', 34, white, false, true),
              const Spacer(),
              txt('Read-only', 16, muted),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 20,
            children: [
              card('sensors', 'MAVLink ${v.version}', {
                'Vehicle': v.name,
                'System ID': '${v.systemId}',
                'Transport': v.transport,
                'State': v.armed ? 'Armed' : 'Disarmed',
              }),
              card('height', 'Flight', {
                'Altitude': reading(v.altitude, 'm'),
                'Ground speed': reading(v.groundSpeed, 'm/s'),
                'Vertical speed': reading(v.verticalSpeed, 'm/s'),
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sample() => Padding(
    padding: const EdgeInsets.all(28),
    child: Column(
      spacing: 16,
      children: [
        Row(
          children: [
            SizedBox(
              height: 56,
              child: Align(
                alignment: Alignment.centerLeft,
                child: txt('Telemetry', 34, white, false, true),
              ),
            ),
            const Spacer(),
            Row(
              spacing: 10,
              children: [sym('timer', 24, muted), txt('Flight time', 16, soft)],
            ),
            txt('   12:48', 16, white, true),
          ],
        ),
        Expanded(
          child: Container(
            decoration: box(),
            padding: const EdgeInsets.fromLTRB(23, 15, 23, 24),
            child: Column(
              children: [
                Row(
                  children: [
                    heading('height', 'Relative altitude'),
                    txt('    / 60 s', 12, muted, true),
                    const Spacer(),
                    txt('84.2', 32, lime, true),
                    txt('  m', 16, muted),
                  ],
                ),
                const SizedBox(height: 22),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Row(
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            for (int i = 90; i >= 70; i -= 5)
                              txt('$i', 12, muted, true),
                          ],
                        ),
                        const SizedBox(width: 18),
                        const Expanded(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: CustomPaint(
                              painter: _Plot(),
                              size: Size.infinite,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(left: 28),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (int i = 60; i > 0; i -= 10)
                        txt('  −${i}s', 12, muted, true),
                      txt('Now', 12, muted, true),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Row(
          spacing: 20,
          children: [
            card('battery_5_bar', 'Battery', {
              'Remaining': '84%',
              'Voltage': '15.8 V',
              'Current': '12.3 A',
              'Consumed': '864 mAh',
            }),
            card('satellite_alt', 'Position', {
              'GPS fix': '3D',
              'Satellites': '19',
              'HDOP': '0.82',
              'Heading': '090°',
            }),
            card('sensors', 'MAVLink', {
              'System ID': '01',
              'Signal': '98%',
              'Packet loss': '0.2%',
              'Latency': '32 ms',
            }),
          ],
        ),
      ],
    ),
  );
}

class _Plot extends CustomPainter {
  const _Plot();
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = line;
    for (int i = 0; i <= 6; i++) {
      final x = i * s.width / 6;
      c.drawLine(Offset(x, 0), Offset(x, s.height), p);
    }
    for (int i = 0; i <= 4; i++) {
      final y = i * s.height / 4;
      c.drawLine(Offset(0, y), Offset(s.width, y), p);
    }
    const data = <double>[
      72,
      72.4,
      73.2,
      73,
      73.6,
      73.8,
      74.8,
      75.5,
      75.2,
      76.4,
      77.2,
      77.2,
      77.4,
      77.1,
      77.5,
      78.3,
      79.9,
      80.5,
      81.7,
      82,
      83.4,
      83.9,
      84.3,
      84.1,
      83.5,
      83.2,
      83.4,
      82.9,
      83.5,
      83.3,
      83.9,
      84.6,
      85,
      85.8,
      86.9,
      87.3,
      87.1,
      87.4,
      87.1,
      86.5,
      86.8,
      85.9,
      85.5,
      84.6,
      84,
      83.1,
      82.8,
      82.7,
      81.9,
      82.1,
      81.7,
      82,
      82.3,
      82.1,
      82.7,
      83,
      83.2,
      83.5,
      83.6,
      83.8,
      84.2,
    ];
    final points = [
      for (int i = 0; i < data.length; i++)
        Offset(s.width * i / (data.length - 1), (90 - data[i]) * s.height / 20),
    ];
    final path = Path()..addPolygon(points, false);
    c.drawPath(
      path,
      p
        ..color = lime
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke,
    );
    c.drawPath(
      path
        ..lineTo(s.width, s.height)
        ..lineTo(0, s.height)
        ..close(),
      p
        ..style = PaintingStyle.fill
        ..color = lime.withValues(alpha: .08),
    );
    final marker = Rect.fromCenter(center: points.last, width: 10, height: 10);
    c.drawRect(marker, p..color = lime);
    c.drawRect(
      marker,
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.black,
    );
  }

  @override
  bool shouldRepaint(_Plot old) => false;
}
