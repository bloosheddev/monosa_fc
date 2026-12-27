import '../widget/notice.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../config/style.dart';
import '../util/controller.dart';
import '../util/mavlink.dart';
import '../widget/stick.dart';
import '../widget/button.dart';

class Flight extends StatefulWidget {
  final Controller m;
  final bool map, connected;
  final Vehicle? vehicle;
  final double left, bottom;
  const Flight(
    this.m, {
    super.key,
    this.map = false,
    required this.connected,
    this.vehicle,
    this.left = 0,
    this.bottom = 0,
  });
  @override
  State<Flight> createState() => _FlightState();
}

class _FlightState extends State<Flight> {
  bool get simulated => widget.connected && widget.vehicle == null;
  Timer? timer;
  bool recording = true;
  int seconds = 207;
  @override
  void initState() {
    super.initState();
    if (!widget.map && simulated) {
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (recording) setState(() => seconds++);
      });
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.m;
    final vehicle = widget.vehicle;
    String reading(String sample, [double? value]) =>
        simulated ? sample : value?.toStringAsFixed(1) ?? 'N/A';
    final readings = [
      ('height', 'ALTITUDE', reading('84.2', vehicle?.altitude), 'm'),
      ('distance', 'DISTANCE', reading('326'), 'm'),
      ('speed', 'GND SPEED', reading('8.6', vehicle?.groundSpeed), 'm/s'),
      (
        'swap_vert',
        'VERT SPEED',
        reading('+0.4', vehicle?.verticalSpeed),
        'm/s',
      ),
      ('air', 'WIND', reading('3.2'), 'm/s'),
      ('timer', 'FLIGHT TIME', reading('12:48'), ''),
    ];
    const actions = [
      ('home', 'Return'),
      ('pause', 'Hold'),
      ('arrow_downward', 'Land'),
    ];
    String pad(int n) => n.toString().padLeft(2, '0');
    return Column(
      children: [
        Expanded(
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (vehicle == null && (widget.map || simulated))
                Positioned.fill(
                  child: Image.asset(
                    widget.map ? 'assets/terrain.png' : 'assets/flight.png',
                    fit: BoxFit.cover,
                  ),
                ),
              if (vehicle != null)
                Positioned.fill(
                  left: widget.left,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 12,
                        children: [
                          sym(widget.map ? 'map' : 'drone_2', 56, muted),
                          txt(
                            widget.map ? 'Map unavailable' : vehicle.name,
                            34,
                            white,
                            false,
                            true,
                          ),
                          if (!widget.map)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              spacing: 24,
                              children: [
                                indicator('MAVLink ${vehicle.version}'),
                                txt(vehicle.transport),
                                txt(vehicle.armed ? 'Armed' : 'Disarmed'),
                              ],
                            ),
                          txt('Read-only', 17, muted),
                        ],
                      ),
                    ),
                  ),
                )
              else if (widget.map) ...[
                Positioned.fill(child: CustomPaint(painter: _Route())),
                Positioned.fill(
                  child: Center(
                    child: Transform.translate(
                      offset: const Offset(154, -94),
                      child: Transform.rotate(
                        angle: 1.57079632679,
                        child: sym('navigation', 24, lime),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: widget.left + 28,
                  top: 28,
                  child: Container(
                    color: const Color(0xb8000000),
                    padding: const EdgeInsets.all(14),
                    child: pair('my_location', '63.9862° N    19.0614° W'),
                  ),
                ),
              ] else if (!simulated)
                Positioned.fill(
                  left: widget.left,
                  child: Align(
                    alignment: const Alignment(0, -.23),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        sym('drone_2', 56, muted),
                        const SizedBox(height: 18),
                        const Text(
                          'Drone not found',
                          style: TextStyle(
                            fontFamily: 'Space',
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -1,
                            height: 1.29,
                            color: white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        txt(
                          'Power on your drone and check its connection.',
                          17,
                          muted,
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black54,
                          Colors.black12,
                          Colors.black12,
                          Colors.black54,
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 28,
                  left: widget.left + 28,
                  child: Container(
                    color: const Color(0xb8000000),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    child: Row(
                      spacing: 10,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          color: recording ? const Color(0xffff6058) : muted,
                        ),
                        txt(
                          '${recording ? "REC" : "STOP"}  ${pad(seconds ~/ 60)}:${pad(seconds % 60)}',
                          14,
                          white,
                          true,
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 28,
                  right: 28,
                  child: Column(
                    spacing: 12,
                    children: [
                      KeyBox(
                        m,
                        sym('photo_camera'),
                        () => message(context, 'Photo · simulation only'),
                        width: 52,
                        height: 52,
                        fill: const Color(0xb0000000),
                      ),
                      KeyBox(
                        m,
                        sym('videocam'),
                        () => setState(() {
                          recording = !recording;
                          if (recording) seconds = 0;
                        }),
                        width: 52,
                        height: 52,
                        fill: const Color(0xb0000000),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 22,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          for (final x in [
                            '060',
                            '070',
                            '080',
                            'E',
                            '100',
                            '110',
                            '120',
                          ])
                            SizedBox(
                              width: 64,
                              child: Center(
                                child: txt(
                                  x,
                                  14,
                                  x == 'E' ? lime : white,
                                  true,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (int i = -17; i <= 17; i++)
                            Container(
                              height: i % 5 == 0 ? 15 : 8,
                              width: 1,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 5.9,
                              ),
                              color: i == 0 ? lime : Colors.white70,
                            ),
                        ],
                      ),
                      Container(
                        color: Colors.black,
                        margin: const EdgeInsets.only(top: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        child: txt('090°', 18, white, true),
                      ),
                    ],
                  ),
                ),
                const Align(
                  alignment: Alignment(0, -.096),
                  child: CustomPaint(size: Size(332, 144), painter: _Hud()),
                ),
                Positioned(
                  bottom: 108,
                  child: ListenableBuilder(
                    listenable: m,
                    builder: (_, _) =>
                        m.show &&
                            (m.touching.contains(true) ||
                                m.axes.any((p) => p != Offset.zero))
                        ? Container(
                            padding: const EdgeInsets.all(10),
                            color: const Color(0xb8000000),
                            child: txt(m.reading, 14, lime, true),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
              if (!widget.map)
                for (int i = 0; i < 2; i++)
                  Positioned(
                    bottom: 28,
                    left: i == 0 ? widget.left + 28 : null,
                    right: i == 1 ? 28 : null,
                    child: Opacity(
                      opacity: simulated ? 1 : .36,
                      child: Stick(
                        m,
                        i,
                        key: ValueKey('stick$i'),
                        preview: !simulated,
                      ),
                    ),
                  ),
              if (simulated)
                Positioned(
                  bottom: 28,
                  child: Row(
                    spacing: 12,
                    children: [
                      for (final a in actions)
                        KeyBox(
                          m,
                          actionLabel(a.$1, a.$2),
                          () {
                            m.reset();
                            message(context, '${a.$2} · simulation only');
                          },
                          width: 136,
                          height: 56,
                          fill: const Color(0xc9000000),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Container(
          height: 104 + widget.bottom,
          padding: EdgeInsets.only(left: widget.left, bottom: widget.bottom),
          child: Row(
            children: [
              for (final r in readings)
                Expanded(
                  child: Container(
                    height: 60,
                    padding: const EdgeInsets.only(left: 28),
                    decoration: const BoxDecoration(
                      border: Border(right: BorderSide(color: line)),
                    ),
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            spacing: 6,
                            children: [
                              sym(r.$1, 18, muted),
                              txt(r.$2, 12, soft, true),
                            ],
                          ),
                          Row(
                            spacing: 8,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              txt(r.$3, 32, white, true),
                              txt(r.$4, 14, muted, true),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Hud extends CustomPainter {
  const _Hud();
  @override
  void paint(Canvas c, Size size) {
    final p = Paint()..color = white;
    for (final y in [14.0, 72.0, 130.0]) {
      final mid = y == 72;
      final a = mid ? 30.0 : 86.0;
      p.strokeWidth = mid ? 2 : 1;
      for (final left in [true, false]) {
        double x(double u) => left ? u : 332 - u;
        c.drawLine(Offset(x(a), y), Offset(x(mid ? 124 : 132), y), p);
        c.drawLine(Offset(x(a), y), Offset(x(a), y + (y > 72 ? -7 : 7)), p);
        final label = TextPainter(
          text: TextSpan(
            text: mid
                ? '0'
                : y < 72
                ? '+5'
                : '−5',
            style: const TextStyle(
              fontFamily: 'Plex',
              fontSize: 12,
              color: white,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        label.paint(c, Offset(x(a - 16) - label.width / 2, y - 8));
        label.dispose();
      }
    }
    p.strokeWidth = 2;
    c.drawLine(const Offset(166, 57), const Offset(166, 87), p);
    c.drawLine(const Offset(151, 72), const Offset(181, 72), p);
  }

  @override
  bool shouldRepaint(_Hud old) => false;
}

class _Route extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.translate((s.width - 1176) / 2, (s.height - 624) / 2);
    final p = Paint()
      ..color = lime
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    c.drawPath(
      Path()
        ..moveTo(344, 462)
        ..lineTo(390, 391)
        ..lineTo(446, 384)
        ..lineTo(512, 346)
        ..lineTo(550, 284)
        ..lineTo(612, 272)
        ..lineTo(672, 218)
        ..lineTo(742, 218),
      p,
    );
    for (final home in [true, false]) {
      final o = home ? const Offset(344, 462) : const Offset(742, 218);
      final rect = Rect.fromCenter(center: o, width: 44, height: 44);
      c.drawRect(rect, Paint());
      c.drawRect(rect, p..color = home ? white : lime);
      if (!home) continue;
      final t = TextPainter(
        text: TextSpan(
          text: 'H',
          style: TextStyle(color: p.color, fontSize: 18, fontFamily: "Plex"),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      t.paint(c, o - Offset(t.width / 2, t.height / 2));
      t.dispose();
    }
  }

  @override
  bool shouldRepaint(_Route old) => false;
}
