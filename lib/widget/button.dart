import 'package:flutter/material.dart';
import '../config/style.dart';
import '../util/controller.dart';

class KeyBox extends StatefulWidget {
  final Controller model;
  final Widget child;
  final VoidCallback tap;
  final bool selected;
  final FeedbackCue cue;
  final Color fill;
  final double? width;
  final double height;
  const KeyBox(
    this.model,
    this.child,
    this.tap, {
    super.key,
    this.width,
    this.height = 48,
    this.fill = panel,
    this.selected = false,
    this.cue = FeedbackCue.selection,
  });
  @override
  State<KeyBox> createState() => _KeyBoxState();
}

class _KeyBoxState extends State<KeyBox> {
  bool down = false;
  @override
  Widget build(BuildContext context) {
    final active = down || widget.selected;
    return Semantics(
      button: true,
      selected: widget.selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => down = true),
        onTapCancel: () => setState(() => down = false),
        onTapUp: (_) => setState(() => down = false),
        onTap: () {
          widget.model.feedback(widget.cue);
          widget.tap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          width: widget.width,
          height: widget.height,
          alignment: Alignment.center,
          decoration: active
              ? box(const Color(0xff202225), white, 2)
              : box(widget.fill, edge),
          child: widget.child is Row
              ? FittedBox(fit: BoxFit.scaleDown, child: widget.child)
              : widget.child,
        ),
      ),
    );
  }
}
