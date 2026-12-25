import 'package:flutter/material.dart';

import '../../common/generated/colors.gen.dart';
import '../themes/app_text_style.dart';
import 'app_buttons.dart';
import 'app_page.dart';

class LoadPage extends StatelessWidget {
  const LoadPage({
    super.key,
    required this.title,
    required this.problem,
    required this.onBack,
    required this.onRetry,
  });

  final String title;
  final String? problem;
  final VoidCallback onBack;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final problem = this.problem;
    return AppPage(
      pinnedHeader: CompactHeader(title: title, onBack: onBack),
      centered: true,
      crossAxisAlignment: CrossAxisAlignment.center,
      footer: [
        if (problem != null) ...[
          PrimaryButton('Thử lại', onPressed: onRetry),
          LinkButton('Về trang đầu', onPressed: onBack),
        ],
      ],
      children: [
        if (problem == null)
          const CircularProgressIndicator(color: ColorName.primary)
        else
          Text(problem, textAlign: TextAlign.center, style: mutedStyle()),
      ],
    );
  }
}
