import 'package:flutter/material.dart';

import '../../common/generated/colors.gen.dart';
import '../themes/app_text_style.dart';
import 'line_icon.dart';

/// Nút chính màu vàng. [onPressed] null thì nút xám, [loading] thì khoá nút.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.minHeight = 58,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? icon;
  final bool loading;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return FilledButton(
      onPressed: loading ? () {} : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: Size.fromHeight(minHeight),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        backgroundColor: ColorName.secondary,
        foregroundColor: ColorName.ink,
        disabledBackgroundColor: ColorName.disabledBg,
        disabledForegroundColor: ColorName.textMuted,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: loading
          ? Semantics(
              label: 'Đang xử lý',
              child: const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: ColorName.ink,
                ),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  LineIcon(icon!, color: ColorName.ink),
                  const SizedBox(width: 10),
                ],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: ts(
                      enabled ? 17 : 16,
                      weight: FontWeight.w700,
                      height: 1.3,
                      color: enabled ? ColorName.ink : ColorName.textMuted,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

/// Nút viền. [filled] đảo thành nền xanh, dùng cho trạng thái đang chọn.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.filled = false,
    this.minHeight = 48,
    this.fontSize = 15,
    this.borderColor = ColorName.primary,
    this.foreground = ColorName.primary,
    this.background = ColorName.surfaceLight,
    this.selected,
  });

  /// Bản dùng trên nền camera tối.
  const SecondaryButton.onDark(this.label, {super.key, required this.onPressed})
    : filled = false,
      minHeight = 50,
      fontSize = 15,
      borderColor = Colors.white,
      foreground = Colors.white,
      background = Colors.transparent,
      selected = null;

  final String label;
  final VoidCallback? onPressed;
  final bool filled;
  final double minHeight;
  final double fontSize;
  final Color borderColor;
  final Color foreground;
  final Color background;

  /// Khác null thì trình đọc màn hình hiểu đây là nút bật/tắt.
  final bool? selected;

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : foreground;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: Size.fromHeight(minHeight),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          backgroundColor: filled ? ColorName.primary : background,
          foregroundColor: fg,
          side: BorderSide(
            color: filled ? ColorName.primary : borderColor,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: ts(fontSize, weight: FontWeight.w600, height: 1.3, color: fg),
        ),
      ),
    );
  }
}

/// Đường dẫn dạng chữ, vùng chạm cao tối thiểu 44.
class LinkButton extends StatelessWidget {
  const LinkButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.fontSize = 15,
    this.color = ColorName.primary,
    this.padding = const EdgeInsets.symmetric(horizontal: 8),
  });

  final String label;
  final VoidCallback onPressed;
  final double fontSize;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: const Size(44, 44),
        padding: padding,
        foregroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: ts(fontSize, weight: FontWeight.w600, height: 1.3, color: color),
      ),
    );
  }
}

/// Nút chỉ có icon, 44x44, bắt buộc có nhãn cho trình đọc màn hình.
class LineIconButton extends StatelessWidget {
  const LineIconButton(
    this.icon, {
    super.key,
    required this.label,
    required this.onPressed,
    this.color = Colors.white,
  });

  final String icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: label,
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      padding: EdgeInsets.zero,
      icon: LineIcon(icon, color: color),
    );
  }
}
