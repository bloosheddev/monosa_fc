import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

const lime = Color(0xffbbf76d),
    soft = Color(0xffd9dbde),
    muted = Color(0xffa3a7af),
    panel = Color(0xff0b0c0d),
    edge = Color(0xff686b70),
    line = Color(0xff333538),
    white = Colors.white;
Widget sym(String name, [double size = 24, Color color = white]) =>
    SvgPicture.asset(
      'assets/symbols/$name.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
Widget txt(
  String s, [
  double size = 16,
  Color color = white,
  bool mono = false,
  bool bold = false,
]) => Text(
  s,
  style: TextStyle(
    fontFamily: mono ? 'Plex' : 'Space',
    fontSize: size,
    letterSpacing: 0,
    height: mono ? 1.3 : 1.27,
    color: color,
    fontWeight: bold ? FontWeight.bold : FontWeight.w500,
  ),
);
BoxDecoration box([
  Color color = panel,
  Color border = line,
  double width = 1,
]) => BoxDecoration(
  color: color,
  border: Border.all(color: border, width: width),
);
Widget pair(String icon, String label, [Color color = white]) => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 8,
  children: [sym(icon, 20, color), txt(label, 16, color)],
);
Widget heading(String icon, String label) => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 10,
  children: [sym(icon, 24, soft), txt(label, 20, white, false, true)],
);
Widget actionLabel(String icon, String label) => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 10,
  children: [sym(icon, 22), txt(label, 16, white, false, true)],
);
Widget indicator(String label) => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 10,
  children: [
    Container(width: 8, height: 8, color: lime),
    txt(label, 16, lime),
  ],
);
