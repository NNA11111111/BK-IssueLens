import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Nét vẽ icon (khung 24x24) lấy nguyên từ thiết kế.
abstract final class LineIcons {
  static const scan = 'M4 8V4h4M16 4h4v4M20 16v4h-4M8 20H4v-4M4 12h16';
  static const back = 'M15 5l-7 7 7 7';
  static const forward = 'M9 5l7 7-7 7';
  static const close = 'M6 6l12 12M18 6L6 18';
  static const plus = 'M12 5v14M5 12h14';
  static const check = 'M5 12l5 5 9-10';
  static const camera =
      'M3 8h4l2-3h6l2 3h4v11H3zM8.5 13a3.5 3.5 0 1 0 7 0a3.5 3.5 0 1 0-7 0';
  static const cameraOff = 'M3 8h4l2-3h6l2 3h4v11H3zM4 3l16 18';
  static const offline =
      'M3 9a14 14 0 0 1 18 0M6.5 13a9 9 0 0 1 11 0M12 18h.01M4 3l16 18';
}

class LineIcon extends StatelessWidget {
  const LineIcon(
    this.path, {
    super.key,
    required this.color,
    this.size = 24,
    this.strokeWidth = 2.2,
  });

  final String path;
  final Color color;
  final double size;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24">'
        '<path d="$path" fill="none" stroke="#000" stroke-width="$strokeWidth" '
        'stroke-linecap="round" stroke-linejoin="round"/></svg>',
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      ),
    );
  }
}

/// Icon đặt trong hình tròn, dùng ở các trang thông báo.
class CircleIcon extends StatelessWidget {
  const CircleIcon(
    this.path, {
    super.key,
    required this.color,
    required this.background,
    this.size = 88,
    this.iconSize = 44,
    this.strokeWidth = 1.8,
  });

  final String path;
  final Color color;
  final Color background;
  final double size;
  final double iconSize;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: LineIcon(
        path,
        color: color,
        size: iconSize,
        strokeWidth: strokeWidth,
      ),
    );
  }
}
