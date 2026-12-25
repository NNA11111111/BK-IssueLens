import 'package:flutter/material.dart';

import '../../../common/generated/colors.gen.dart';

/// Khung ngắm: làm tối vùng ngoài, bốn góc vàng và vạch quét chạy lên xuống.
class ScanFrame extends StatefulWidget {
  const ScanFrame({super.key, required this.scanning, this.success = false});

  final bool scanning;
  final bool success;

  @override
  State<ScanFrame> createState() => _ScanFrameState();
}

class _ScanFrameState extends State<ScanFrame>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  late final _position = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(ScanFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    // Người dùng tắt hiệu ứng trong cài đặt máy thì vạch đứng yên ở giữa.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0.5;
    } else if (!widget.scanning) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _position.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _ScanFramePainter(
          position: _position,
          scanning: widget.scanning,
          success: widget.success,
        ),
      ),
    );
  }
}

class _ScanFramePainter extends CustomPainter {
  _ScanFramePainter({
    required this.position,
    required this.scanning,
    required this.success,
  }) : super(repaint: position);

  final Animation<double> position;
  final bool scanning;
  final bool success;

  static Rect frameOf(Size size) {
    final width = (size.width * 0.64).clamp(180.0, 320.0);
    return Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.425),
      width: width,
      height: width * 1.08,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final frame = frameOf(size);
    const radius = Radius.circular(16);
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(Offset.zero & size)
        ..addRRect(RRect.fromRectAndRadius(frame, radius)),
      Paint()..color = ColorName.cameraBackground.withValues(alpha: 0.55),
    );

    final corner = Paint()
      ..color = scanning ? ColorName.secondary : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    const arm = 60.0;
    canvas.drawPath(
      Path()
        ..moveTo(frame.left, frame.top + arm)
        ..lineTo(frame.left, frame.top + radius.y)
        ..arcToPoint(Offset(frame.left + radius.x, frame.top), radius: radius)
        ..lineTo(frame.left + arm, frame.top)
        ..moveTo(frame.right - arm, frame.top)
        ..lineTo(frame.right - radius.x, frame.top)
        ..arcToPoint(Offset(frame.right, frame.top + radius.y), radius: radius)
        ..lineTo(frame.right, frame.top + arm)
        ..moveTo(frame.right, frame.bottom - arm)
        ..lineTo(frame.right, frame.bottom - radius.y)
        ..arcToPoint(
          Offset(frame.right - radius.x, frame.bottom),
          radius: radius,
        )
        ..lineTo(frame.right - arm, frame.bottom)
        ..moveTo(frame.left + arm, frame.bottom)
        ..lineTo(frame.left + radius.x, frame.bottom)
        ..arcToPoint(
          Offset(frame.left, frame.bottom - radius.y),
          radius: radius,
        )
        ..lineTo(frame.left, frame.bottom - arm),
      corner,
    );

    if (scanning) {
      final travel = frame.height - 50;
      final y = frame.top + 25 + travel * position.value;
      canvas.drawRRect(
        RRect.fromLTRBR(
          frame.left + 14,
          y - 2,
          frame.right - 14,
          y + 2,
          const Radius.circular(2),
        ),
        Paint()..color = ColorName.secondary,
      );
    }

    if (success) {
      final c = frame.center;
      canvas.drawCircle(c, 42, Paint()..color = ColorName.primary);
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - 19, c.dy + 1)
          ..lineTo(c.dx - 6, c.dy + 14)
          ..lineTo(c.dx + 19, c.dy - 14),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_ScanFramePainter old) =>
      old.scanning != scanning || old.success != success;
}
