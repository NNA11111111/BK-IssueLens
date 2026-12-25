import 'package:flutter/material.dart';

import '../../../core/app/app_navigation.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_page.dart';

class TicketNotFound extends StatelessWidget {
  const TicketNotFound({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      pinnedHeader: CompactHeader(title: 'Phiếu', onBack: context.goHome),
      centered: true,
      footer: [PrimaryButton('Về trang đầu', onPressed: context.goHome)],
      children: [
        Text(
          'Không tìm thấy phiếu này trên máy.',
          textAlign: TextAlign.center,
          style: mutedStyle(),
        ),
      ],
    );
  }
}
