import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../core/app/app_navigation.dart';
import '../../../core/app/app_router.dart';
import '../../../core/locators/locator.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_cards.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/copy_button.dart';
import '../../ticket/models/device_type.dart';
import '../../ticket/models/ticket_text.dart';
import '../../ticket/widgets/ticket_not_found.dart';

/// Đã gửi phiếu: mã phiếu và các bước tiếp theo.
@RoutePage()
class ReportSentScreen extends StatelessWidget {
  const ReportSentScreen({super.key, @PathParam('code') required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final ticket = ticketRepository.find(code);
    if (ticket == null) return const TicketNotFound();

    final queueNote = switch (ticket.danger) {
      SafetyRisk.fire => 'Phiếu có dấu hiệu cháy được đưa lên đầu hàng đợi.',
      SafetyRisk.shock =>
        'Phiếu có nguy cơ điện giật được đưa lên đầu hàng đợi.',
      null => 'Cán bộ xếp mức ưu tiên và chuyển cho đúng tổ.',
    };
    final steps = [
      ('Cán bộ xem phiếu', queueNote),
      ('Tổ kỹ thuật đến sửa', 'Bạn thấy tiến độ ở trang theo dõi.'),
      ('Bạn xem ảnh sau sửa', 'Vẫn còn lỗi thì mở lại phiếu.'),
    ];

    return AppPage(
      header: HeroHeader(
        trailing: 'Phòng ${ticket.roomCode}',
        title: 'Đã gửi phiếu',
        subtitle:
            '${ticket.name}, gửi lúc ${TicketText.time(ticket.reportedAt)}',
      ),
      footer: [
        PrimaryButton(
          'Theo dõi phiếu',
          onPressed: () =>
              context.router.replace(TicketRoute(code: ticket.code)),
        ),
        LinkButton(
          'Về trang phòng ${ticket.roomCode}',
          onPressed: () => context.goToRoom(ticket.roomCode),
        ),
      ],
      children: [
        if (ticket.danger case final danger?)
          NoticeBox.danger(danger.afterSend),
        SectionCard(
          children: [
            Text('Mã phiếu của bạn', style: mutedStyle(14)),
            Text(
              ticket.code,
              style: ts(32, weight: FontWeight.w800, height: 1.2),
            ),
            CopyButton(label: 'Sao chép mã', text: ticket.code),
          ],
        ),
        Text('Tiếp theo', style: sectionTitleStyle),
        Column(
          spacing: 14,
          children: [
            for (final (i, (title, body)) in steps.indexed)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 14,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: ColorName.infoBg,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${i + 1}',
                      textScaler: TextScaler.noScaling,
                      style: ts(
                        14,
                        weight: FontWeight.w700,
                        height: 1,
                        color: ColorName.primary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: ts(15, weight: FontWeight.w700)),
                        Text(body, style: mutedStyle(14)),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
