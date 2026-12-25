import 'package:flutter/material.dart';

import '../../common/generated/colors.gen.dart';

TextStyle ts(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = ColorName.ink,
  double height = 1.5,
  double spacing = 0,
}) {
  return TextStyle(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: spacing,
  );
}

TextStyle mutedStyle([double size = 16]) =>
    ts(size, color: ColorName.textMuted);

final TextStyle sectionTitleStyle = ts(
  17,
  weight: FontWeight.w700,
  height: 1.4,
);
