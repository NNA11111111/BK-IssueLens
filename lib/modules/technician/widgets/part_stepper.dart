import 'package:flutter/material.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../shared/themes/app_text_style.dart';

/// Một loại vật tư với nút bớt và thêm.
class PartStepper extends StatelessWidget {
  const PartStepper({
    super.key,
    required this.name,
    required this.count,
    required this.onChanged,
  });

  static const _max = 99;

  final String name;
  final int count;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10,
      children: [
        Expanded(child: Text(name, style: ts(15, height: 1.4))),
        _button(
          '−',
          'Bớt $name',
          count > 0 ? () => onChanged(count - 1) : null,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 24),
          child: Text(
            '$count',
            textAlign: TextAlign.center,
            style: ts(17, weight: FontWeight.w700),
          ),
        ),
        _button(
          '+',
          'Thêm $name',
          count < _max ? () => onChanged(count + 1) : null,
        ),
      ],
    );
  }

  Widget _button(String symbol, String label, VoidCallback? onPressed) {
    return Semantics(
      label: label,
      button: true,
      enabled: onPressed != null,
      excludeSemantics: true,
      onTap: onPressed,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          fixedSize: const Size.square(44),
          minimumSize: const Size.square(44),
          padding: EdgeInsets.zero,
          backgroundColor: Colors.white,
          side: const BorderSide(color: ColorName.inputBorder, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          symbol,
          textScaler: TextScaler.noScaling,
          style: ts(
            22,
            weight: FontWeight.w600,
            height: 1,
            color: onPressed == null
                ? ColorName.inputBorder
                : ColorName.primary,
          ),
        ),
      ),
    );
  }
}
