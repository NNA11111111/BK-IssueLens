import 'package:flutter/material.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/line_icon.dart';

/// Lưới các ô cùng bề rộng; các ô trong một hàng cao bằng nhau.
class EqualGrid extends StatelessWidget {
  const EqualGrid({
    super.key,
    required this.columns,
    required this.children,
    this.gap = 8,
  });

  final int columns;
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: gap,
      children: [
        for (var i = 0; i < children.length; i += columns)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: gap,
              children: [
                for (var j = i; j < i + columns; j++)
                  Expanded(
                    child: j < children.length
                        ? children[j]
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Ô chọn một trong nhiều, có thể kèm icon phía trên.
class ChoiceTile extends StatelessWidget {
  const ChoiceTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.icon,
    this.minHeight = 44,
    this.fontSize = 14,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;
  final String? icon;
  final double minHeight;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : ColorName.ink;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: Size(0, minHeight),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          backgroundColor: selected ? ColorName.primary : Colors.white,
          foregroundColor: color,
          side: BorderSide(
            color: selected ? ColorName.primary : ColorName.cardBorder,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(icon == null ? 10 : 12),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            if (icon != null)
              LineIcon(icon!, color: color, size: 28, strokeWidth: 1.8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: ts(
                fontSize,
                weight: FontWeight.w600,
                height: 1.3,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
