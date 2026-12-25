import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app/app_router.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_cards.dart';
import '../../../shared/widgets/app_page.dart';
import '../cubit/ticket_cubit.dart';
import '../models/ticket_model.dart';
import '../models/ticket_text.dart';
import 'ticket_photo.dart';

/// Phiếu đã sửa xong: ảnh trước/sau, thông tin sửa và câu hỏi xác nhận.
class TicketDoneView extends StatelessWidget {
  const TicketDoneView({super.key, required this.ticket});

  final TicketModel ticket;

  @override
  Widget build(BuildContext context) {
    final closedAt = ticket.closedAt;
    return AppPage(
      header: HeroHeader(
        leading: 'Phiếu ${ticket.code}',
        trailing: closedAt == null
            ? ''
            : 'Đóng ngày ${TicketText.date(closedAt)}',
        title: 'Đã sửa xong',
        subtitle: '${ticket.name}, phòng ${ticket.roomCode}',
      ),
      footer: [
        LinkButton(
          'Về phiếu của tôi',
          onPressed: () => context.router.pushAndPopUntil(
            const MyTicketsRoute(),
            predicate: (route) => route.settings.name == MainRoute.name,
          ),
        ),
      ],
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(child: _photo('Trước', ticket.photo)),
            Expanded(child: _photo('Sau', ticket.afterPhoto)),
          ],
        ),
        SectionCard(
          children: [
            InfoRow('Báo lúc', TicketText.dateTime(ticket.reportedAt)),
            if (closedAt != null)
              InfoRow('Sửa xong lúc', TicketText.dateTime(closedAt)),
            if (ticket.team != null) InfoRow('Người sửa', 'Tổ ${ticket.team}'),
            InfoRow('Đã thay', ticket.usedPartsLabel),
            if (ticket.closeNote.isNotEmpty)
              InfoRow('Ghi chú', ticket.closeNote),
          ],
        ),
        SectionCard(children: _verdict(context)),
      ],
    );
  }

  Widget _photo(String label, String? photo) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      TicketPhoto(photo, height: 150, label: '$label: ${ticket.name}'),
      Text(label, style: ts(14, weight: FontWeight.w600)),
    ],
  );

  List<Widget> _verdict(BuildContext context) {
    final cubit = context.read<TicketCubit>();
    if (ticket.canUndoReopen) {
      return [
        Text('Đã mở lại phiếu', style: sectionTitleStyle),
        Text(
          'Phiếu quay về đầu hàng đợi, kèm ghi chú "sửa rồi vẫn còn lỗi".',
          style: mutedStyle(15),
        ),
        SecondaryButton('Bấm nhầm, hoàn tác', onPressed: cubit.undoReopen),
      ];
    }
    if (ticket.verified) {
      return [
        Text('Cảm ơn bạn đã xác nhận', style: sectionTitleStyle),
        Text('Phiếu này đã khép lại.', style: mutedStyle(15)),
      ];
    }
    return [
      Text(
        '${ticket.device.question} đã hết lỗi chưa?',
        style: sectionTitleStyle,
      ),
      Row(
        spacing: 10,
        children: [
          Expanded(
            child: SecondaryButton(
              'Đã hết lỗi',
              filled: true,
              onPressed: cubit.verify,
            ),
          ),
          Expanded(
            child: SecondaryButton('Vẫn còn lỗi', onPressed: cubit.reopen),
          ),
        ],
      ),
    ];
  }
}
