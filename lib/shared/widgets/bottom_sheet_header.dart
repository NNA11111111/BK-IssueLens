import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../common/generated/colors.gen.dart';
import 'app_text.dart';


class BottomSheetHeader extends StatelessWidget {
  final String title;

  final IconData? leadingIcon;

  final bool showDragHandle;

  final bool showCloseButton;

  final VoidCallback? onClose;

  final double? titleFontSize;

  final FontWeight titleFontWeight;

  final double? letterSpacing;

  final bool uppercaseTitle;

  final TextAlign titleAlignment;

  const BottomSheetHeader({
    super.key,
    required this.title,
    this.leadingIcon,
    this.showDragHandle = false,
    this.showCloseButton = true,
    this.onClose,
    this.titleFontSize,
    this.titleFontWeight = FontWeight.bold,
    this.letterSpacing,
    this.uppercaseTitle = false,
    this.titleAlignment = TextAlign.start,
  });

  factory BottomSheetHeader.dragHandle({
    required String title,
    double? titleFontSize,
    FontWeight titleFontWeight = FontWeight.bold,
    double letterSpacing = 1.2,
    bool uppercaseTitle = true,
  }) {
    return BottomSheetHeader(
      title: title,
      showDragHandle: true,
      showCloseButton: false,
      titleFontSize: titleFontSize ?? 16,
      titleFontWeight: titleFontWeight,
      letterSpacing: letterSpacing,
      uppercaseTitle: uppercaseTitle,
      titleAlignment: TextAlign.center,
    );
  }

  factory BottomSheetHeader.simple({
    required String title,
    VoidCallback? onClose,
    double? titleFontSize,
  }) {
    return BottomSheetHeader(
      title: title,
      showDragHandle: false,
      showCloseButton: true,
      onClose: onClose,
      titleFontSize: titleFontSize ?? 20,
    );
  }

  factory BottomSheetHeader.withIcon({
    required String title,
    required IconData icon,
    VoidCallback? onClose,
    double? titleFontSize,
  }) {
    return BottomSheetHeader(
      title: title,
      leadingIcon: icon,
      showDragHandle: false,
      showCloseButton: true,
      onClose: onClose,
      titleFontSize: titleFontSize ?? 22,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? ColorName.textBodyDark : ColorName.textBodyLight;

    if (showDragHandle) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: textColor.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 20.h),
          AppText(
            uppercaseTitle ? title.toUpperCase() : title,
            fontSize: titleFontSize ?? 16,
            fontWeight: titleFontWeight,
            textColor: ColorName.primary,
            letterSpacing: letterSpacing,
            textAlign: titleAlignment,
          ),
          SizedBox(height: 20.h),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (leadingIcon != null)
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      ColorName.primary.withValues(alpha: 0.15),
                      ColorName.primary.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(leadingIcon, size: 24.sp, color: ColorName.primary),
              ),
              SizedBox(width: 12.w),
              AppText(
                title,
                fontSize: titleFontSize ?? 22,
                fontWeight: titleFontWeight,
                textColor: textColor,
              ),
            ],
          )
        else
          AppText(
            title,
            fontSize: titleFontSize ?? 20,
            fontWeight: titleFontWeight,
            textColor: textColor,
            maxLines: 1,
            enableAutoResize: true,
          ),

        if (showCloseButton)
          IconButton(
            onPressed: onClose ?? () => Navigator.of(context).pop(),
            icon: Icon(Icons.close_rounded, size: 24.w, color: textColor),
          ),
      ],
    );
  }
}
