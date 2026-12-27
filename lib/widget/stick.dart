import 'package:flutter/material.dart';
import '../config/style.dart';
import '../util/controller.dart';

class Stick extends StatefulWidget {
  final Controller m;
  final int i;
  final bool preview;
  const Stick(this.m, this.i, {super.key, this.preview = false});
  @override
  State<Stick> createState() => _StickState();
}

class _StickState extends State<Stick> {
  int? pointer;
  Controller get m => widget.m;
  int get i => widget.i;
  void drag(PointerEvent e) {
    if (pointer == e.pointer) {
      m.move(i, (e.localPosition - const Offset(100, 100)) / 74);
    }
  }

  void end(PointerEvent e) {
    if (pointer != e.pointer) return;
    pointer = null;
    m.release(i, cancel: e is PointerCancelEvent);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: m,
    builder: (context, _) {
      final active = m.touching[i];
      final offset = m.axes[i] * 74;
      return IgnorePointer(
        ignoring: widget.preview,
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (e) {
            if (pointer != null && active) return;
            pointer = e.pointer;
            m.feedback(FeedbackCue.contact);
            drag(e);
          },
          onPointerMove: drag,
          onPointerUp: end,
          onPointerCancel: end,
          child: SizedBox.square(
            dimension: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(end: active ? 1.0 : 0.0),
                  duration: Duration(milliseconds: active ? 160 : 260),
                  curve: Curves.easeOut,
                  builder: (_, v, _) => CustomPaint(
                    size: const Size.square(200),
                    painter: _Grid(v),
                  ),
                ),
                Positioned(
                  top: 8,
                  child: txt(
                    m.throttle == i ? 'THR' : 'PITCH',
                    12,
                    white,
                    true,
                  ),
                ),
                Positioned(
                  bottom: 8,
                  child: txt(i == 0 ? 'YAW' : 'ROLL', 12, white, true),
                ),
                Positioned(left: 10, child: txt('−', 16, white, true)),
                Positioned(right: 10, child: txt('+', 16, white, true)),
                AnimatedPositioned(
                  left: 78 + offset.dx,
                  top: 78 + offset.dy,
                  duration: Duration(milliseconds: active ? 0 : 160),
                  curve: Curves.easeOut,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: box(active ? white : panel, white, 2),
                    alignment: Alignment.center,
                    child: Container(
                      width: 12,
                      height: 12,
                      color: active ? panel : white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _Grid extends CustomPainter {
  final double v;
  _Grid(this.v);
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()..color = Colors.black.withValues(alpha: .54 + .24 * v);
    c.drawRect(Offset.zero & s, p);
    p
      ..style = PaintingStyle.stroke
      ..color = Color.lerp(edge, white, v)!;
    c.drawRect((Offset.zero & s).deflate(.5), p);
    for (double x = 40; x <= 160; x += 30) {
      p.color = x == 100 ? Colors.white54 : Colors.white24;
      c.drawLine(Offset(x, 40), Offset(x, 160), p);
      c.drawLine(Offset(40, x), Offset(160, x), p);
    }
    p
      ..strokeWidth = 2
      ..color = white;
    for (final x in [1.0, 199.0]) {
      for (final y in [1.0, 199.0]) {
        final a = Offset(x, y);
        final n = 16 + 83 * v;
        c.drawLine(a, a + Offset(x == 1 ? n : -n, 0), p);
        c.drawLine(a, a + Offset(0, y == 1 ? n : -n), p);
      }
    }
  }

  @override
  bool shouldRepaint(_Grid old) => old.v != v;
}
