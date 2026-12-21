import 'dart:typed_data' show Endian;
import 'dart:math' as math;
import 'package:flutter/services.dart';

// Match the prototype's Web Audio sine oscillator. Generate once, never on drag.
class AlertTone {
  static const channel = MethodChannel('monosa/alert');
  static const sampleRate = 48000;
  static const frames = sampleRate * 55 ~/ 1000;
  static final Uint8List _wave = _render();

  static Uint8List _render() {
    final data = ByteData(44 + frames * 2);
    void tag(int offset, String value) =>
        data.buffer.asUint8List().setAll(offset, value.codeUnits);
    void u32(int offset, int value) =>
        data.setUint32(offset, value, Endian.little);
    void u16(int offset, int value) =>
        data.setUint16(offset, value, Endian.little);
    tag(0, 'RIFF');
    u32(4, data.lengthInBytes - 8);
    tag(8, 'WAVEfmt ');
    u32(16, 16);
    u16(20, 1);
    u16(22, 1);
    u32(24, sampleRate);
    u32(28, sampleRate * 2);
    u16(32, 2);
    u16(34, 16);
    tag(36, 'data');
    u32(40, frames * 2);
    for (var i = 0; i < frames; i++) {
      final sample = math.sin(2 * math.pi * 820 * i / sampleRate) * .03;
      data.setInt16(44 + 2 * i, (sample * 32767).round(), Endian.little);
    }
    return data.buffer.asUint8List();
  }

  static Future<void> play() async {
    try {
      await channel.invokeMethod<void>('play', _wave);
    } on MissingPluginException {
      // A running native host can predate this channel during hot reload.
    } on PlatformException {
      // Audio availability must never block a control action.
    }
  }
}
