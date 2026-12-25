import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../core/locators/locator.dart';
import '../../../shared/themes/app_text_style.dart';

/// Ảnh của phiếu: ảnh mẫu trong assets hoặc ảnh trong kho của app.
class TicketPhoto extends StatelessWidget {
  const TicketPhoto(
    this.photo, {
    super.key,
    required this.height,
    required this.label,
  });

  final String? photo;
  final double height;

  /// Mô tả cho trình đọc màn hình.
  final String label;

  @override
  Widget build(BuildContext context) {
    final photo = this.photo;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: height,
        width: double.infinity,
        color: ColorName.disabledBg,
        child: photo == null
            ? _message('Phiếu không kèm ảnh')
            : photo.startsWith('assets/')
            ? SvgPicture.asset(photo, fit: BoxFit.cover, semanticsLabel: label)
            : Image.file(
                photoService.file(photo),
                fit: BoxFit.cover,
                semanticLabel: label,
                errorBuilder: (_, _, _) => _message('Không mở được ảnh'),
              ),
      ),
    );
  }

  Widget _message(String text) => Center(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Text(text, textAlign: TextAlign.center, style: mutedStyle(14)),
    ),
  );
}

/// Nhãn nền tối đặt trên ảnh.
class PhotoBadge extends StatelessWidget {
  const PhotoBadge(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: ColorName.ink,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: ts(12, weight: FontWeight.w600, color: Colors.white),
      ),
    );
  }
}
