import 'package:flutter/material.dart';

import '../../common/generated/colors.gen.dart';

/// Kiểu chữ theo thiết kế: cỡ chữ tính bằng dp, tự co giãn theo cài đặt cỡ
/// chữ của máy. Font lấy từ theme.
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

/// Đoạn chữ phụ màu xám.
TextStyle mutedStyle([double size = 16]) =>
    ts(size, color: ColorName.textMuted);

/// Tiêu đề trong thẻ và trong từng phần của trang.
final TextStyle sectionTitleStyle = ts(
  17,
  weight: FontWeight.w700,
  height: 1.4,
);
