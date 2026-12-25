import 'package:flutter/material.dart';

import '../../common/generated/colors.gen.dart';
import '../themes/app_text_style.dart';

/// Thẻ trắng viền xám bo góc 14.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.children,
    this.gap = 12,
    this.padding = 18,
  });

  final List<Widget> children;
  final double gap;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: ColorName.surfaceLight,
        border: Border.all(color: ColorName.cardBorder),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: EdgeInsets.all(padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: gap,
        children: children,
      ),
    );
  }
}

/// Dải thông báo. Mặc định màu xanh, [NoticeBox.danger] màu đỏ.
class NoticeBox extends StatelessWidget {
  const NoticeBox(this.text, {super.key}) : danger = false;
  const NoticeBox.danger(this.text, {super.key}) : danger = true;

  final String text;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: danger ? ColorName.dangerBg : ColorName.infoBg,
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Text(
          text,
          style: ts(
            14,
            weight: FontWeight.w600,
            color: danger ? ColorName.dangerText : ColorName.infoText,
          ),
        ),
      ),
    );
  }
}

/// Một dòng "nhãn bên trái, giá trị bên phải".
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Text(label, style: mutedStyle(15)),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: ts(15, weight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
