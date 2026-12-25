import 'package:flutter/material.dart';

import '../../../common/constants/constants.dart';
import '../../../common/generated/colors.gen.dart';
import '../../../shared/themes/app_text_style.dart';

class SplashPlaceHolder extends StatelessWidget {
  const SplashPlaceHolder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorName.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppConstants.nameApp,
              style: ts(
                38,
                weight: FontWeight.w800,
                height: 1.1,
                spacing: -1,
                color: Colors.white,
              ),
            ),
            Container(
              width: 72,
              height: 8,
              margin: const EdgeInsets.symmetric(vertical: 16),
              color: ColorName.secondary,
            ),
            Text(
              'ĐH Bách khoa Đà Nẵng',
              style: ts(16, weight: FontWeight.w500, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
