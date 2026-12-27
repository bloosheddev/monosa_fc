import 'alert_tone.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum FeedbackCue { selection, contact, openVehicle, linkLost }

class Controller extends ChangeNotifier {
  bool mode2 = true, hold = false, show = true, haptic = true, audio = false;
  int sensitivity = 1, zone = 1;
  final axes = [Offset.zero, Offset.zero];
  final touching = [false, false];
  int get throttle => mode2 ? 0 : 1;

  void feedback([FeedbackCue cue = FeedbackCue.selection]) {
    if (haptic) {
      switch (cue) {
        case FeedbackCue.selection:
          HapticFeedback.selectionClick();
        case FeedbackCue.contact:
          HapticFeedback.lightImpact();
        case FeedbackCue.openVehicle:
          HapticFeedback.mediumImpact();
        case FeedbackCue.linkLost:
          HapticFeedback.heavyImpact();
      }
    }
    if (audio &&
        (cue == FeedbackCue.selection || cue == FeedbackCue.openVehicle)) {
      AlertTone.play();
    }
  }

  void update(VoidCallback fn) {
    fn();
    notifyListeners();
  }

  void reset() {
    for (var i = 0; i < 2; i++) {
      axes[i] = Offset.zero;
      touching[i] = false;
    }
    notifyListeners();
  }

  void move(int i, Offset p) {
    touching[i] = true;
    axes[i] = Offset(p.dx.clamp(-1, 1), p.dy.clamp(-1, 1));
    notifyListeners();
  }

  void release(int i, {bool cancel = false}) {
    touching[i] = false;
    if (cancel || !hold) {
      axes[i] = Offset(0, !cancel && i == throttle ? axes[i].dy : 0);
    }
    notifyListeners();
  }

  double response(double v) {
    final dead = [.02, .05, .1][zone];
    return v.sign *
        ((v.abs() - dead) / (1 - dead) * [.65, 1, 1.4][sensitivity]).clamp(
          0,
          1,
        );
  }

  String value(double v) {
    final n = (100 * response(v)).round();
    return n > 0 ? '+$n' : '$n';
  }

  String get reading =>
      'THR ${value(-axes[throttle].dy)}   YAW ${value(axes.first.dx)}   PITCH ${value(-axes[1 - throttle].dy)}   ROLL ${value(axes.last.dx)}';
}
