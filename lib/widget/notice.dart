import 'dart:async';
import 'package:flutter/material.dart';
import '../config/style.dart';

void message(BuildContext context, String text) =>
    context.findAncestorStateOfType<_NoticeLayerState>()?.show(text);

class NoticeLayer extends StatefulWidget {
  final Widget child;
  final int page;
  const NoticeLayer({super.key, required this.child, required this.page});
  @override
  State<NoticeLayer> createState() => _NoticeLayerState();
}

class _NoticeLayerState extends State<NoticeLayer> {
  Timer? timer;
  String? notice;

  void show(String text) {
    timer?.cancel();
    setState(() => notice = text);
    timer = Timer(
      const Duration(milliseconds: 1450),
      () => setState(() => notice = null),
    );
  }

  @override
  void didUpdateWidget(NoticeLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page != widget.page) {
      timer?.cancel();
      notice = null;
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      widget.child,
      if (notice case final String text)
        Positioned(
          top: 215,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: Center(
              child: Semantics(
                liveRegion: true,
                child: Container(
                  key: const ValueKey('notice'),
                  decoration: box(
                    const Color(0xee000000),
                    const Color(0xff777777),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  child: txt(text),
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
