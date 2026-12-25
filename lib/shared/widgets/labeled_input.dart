import 'package:flutter/material.dart';

import '../../common/generated/colors.gen.dart';
import '../themes/app_text_style.dart';

/// Ô nhập có nhãn phía trên theo thiết kế.
class LabeledInput extends StatelessWidget {
  const LabeledInput({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
    this.onSubmitted,
    this.hint,
    this.labelSize = 15,
    this.fontSize = 17,
    this.fontWeight = FontWeight.w400,
    this.maxLines = 1,
    this.maxLength,
    this.obscureText = false,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.autofillHints,
    this.enabled = true,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? hint;
  final double labelSize;
  final double fontSize;
  final FontWeight fontWeight;
  final int maxLines;
  final int? maxLength;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final bool enabled;

  OutlineInputBorder _border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: color, width: width),
  );

  @override
  Widget build(BuildContext context) {
    final plain = obscureText || keyboardType == TextInputType.emailAddress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        ExcludeSemantics(
          child: Text(label, style: ts(labelSize, weight: FontWeight.w600)),
        ),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            enabled: enabled,
            maxLines: maxLines,
            maxLength: maxLength,
            obscureText: obscureText,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            autocorrect: !plain,
            enableSuggestions: !plain,
            cursorColor: ColorName.primary,
            style: ts(fontSize, weight: fontWeight, height: 1.4),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: ts(
                fontSize,
                height: 1.4,
                color: ColorName.textMuted.withValues(alpha: 0.75),
              ),
              counterText: '',
              filled: true,
              fillColor: ColorName.surfaceLight,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 13,
              ),
              enabledBorder: _border(ColorName.inputBorder, 1.5),
              disabledBorder: _border(ColorName.inputBorder, 1.5),
              focusedBorder: _border(ColorName.primary, 2),
            ),
          ),
        ),
      ],
    );
  }
}
