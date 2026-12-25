import 'package:flutter/material.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_cards.dart';
import '../../../shared/widgets/line_icon.dart';
import '../../ticket/models/ticket_model.dart';
import '../../ticket/models/ticket_text.dart';

/// Một lỗi đang chờ sửa, kèm nút "Tôi cũng gặp".
class IssueCard extends StatelessWidget {
  const IssueCard({
    super.key,
    required this.ticket,
    required this.onToggleConfirm,
    required this.onTrack,
  });

  final TicketModel ticket;
  final VoidCallback onToggleConfirm;
  final VoidCallback onTrack;

  @override
  Widget build(BuildContext context) {
    final confirmed = ticket.confirmedByMe;
    return SectionCard(
      padding: 16,
      gap: 14,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ColorName.infoBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: LineIcon(
                ticket.device.icon,
                color: ColorName.primary,
                size: 28,
                strokeWidth: 1.8,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 3,
                children: [
                  Text(
                    ticket.name,
                    style: ts(17, weight: FontWeight.w700, height: 1.35),
                  ),
                  Text(
                    'Báo ${TicketText.relative(ticket.reportedAt)}',
                    style: mutedStyle(14),
                  ),
                  Text(
                    ticket.roomStatusLabel,
                    style: ts(
                      14,
                      weight: FontWeight.w600,
                      height: 1.45,
                      color: ColorName.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        // Phiếu của chính mình thì theo dõi, không tự xác nhận thêm.
        if (ticket.mine)
          SecondaryButton('Theo dõi phiếu của bạn', onPressed: onTrack)
        else
          SecondaryButton(
            confirmed
                ? 'Đã xác nhận, ${ticket.confirmCount} người'
                : 'Tôi cũng gặp (${ticket.confirmCount} người)',
            filled: confirmed,
            selected: confirmed,
            onPressed: onToggleConfirm,
          ),
      ],
    );
  }
}
