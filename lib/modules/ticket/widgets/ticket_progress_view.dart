import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/constants/constants.dart';
import '../../../common/generated/colors.gen.dart';
import '../../../core/app/app_navigation.dart';
import '../../../core/app/app_router.dart';
import '../../../core/locators/locator.dart';
import '../../../core/services/dialog/dialog_service.dart';
import '../../../core/services/notification/ticket_watch.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_cards.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/copy_button.dart';
import '../cubit/ticket_cubit.dart';
import '../models/ticket_model.dart';
import '../models/ticket_text.dart';
import 'ticket_timeline.dart';

class TicketProgressView extends StatelessWidget {
  const TicketProgressView({super.key, required this.ticket});

  final TicketModel ticket;

  Future<void> _toggleNotify(BuildContext context) async {
    final cubit = context.read<TicketCubit>();
    if (ticket.notify) return cubit.setNotify(false);
    if (await notificationService.startWatching()) {
      await cubit.setNotify(true);
    } else {
      await DialogService.toast(
        'Hãy bật quyền thông báo cho app trong cài đặt máy',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sentAt = ticket.reportedAt;
    return AppPage(
      header: HeroHeader(
        leading: 'Phiếu ${ticket.code}',
        trailing: 'Gửi ${TicketText.relative(sentAt)}',
        title: ticket.statusLabel,
        titleSize: 48,
        subtitle: '${ticket.name}, phòng ${ticket.roomCode}',
      ),
      gap: 24,
      onRefresh: context.read<TicketCubit>().load,
      footer: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: LinkButton(
                'Về phòng ${ticket.roomCode}',
                padding: EdgeInsets.zero,
                onPressed: () => context.goToRoom(ticket.roomCode),
              ),
            ),
            Flexible(
              child: LinkButton(
                'Phiếu của tôi',
                padding: EdgeInsets.zero,
                onPressed: () => context.router.pushAndPopUntil(
                  const MyTicketsRoute(),
                  predicate: (route) => route.settings.name == MainRoute.name,
                ),
              ),
            ),
          ],
        ),
      ],
      children: [
        TicketTimeline(ticket: ticket),
        if (ticket.status.isOpen)
          SectionCard(
            gap: 14,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    TicketWatch.supported
                        ? 'Báo cho tôi khi sửa xong'
                        : 'Xem lại phiếu này',
                    style: sectionTitleStyle,
                  ),
                  Text(
                    TicketWatch.supported
                        ? 'Máy hiện thông báo sau khi phiếu được đóng, thường '
                              'trong 15 đến 30 phút. Hoặc lưu đường dẫn để xem '
                              'lại.'
                        : 'Lưu đường dẫn để mở lại phiếu bất cứ lúc nào.',
                    style: mutedStyle(14),
                  ),
                ],
              ),
              if (TicketWatch.supported)
                SecondaryButton(
                  ticket.notify ? 'Đã bật thông báo' : 'Bật thông báo',
                  minHeight: 50,
                  filled: !ticket.notify,
                  selected: ticket.notify,
                  onPressed: () => _toggleNotify(context),
                ),
              CopyButton(
                label: 'Sao chép đường dẫn',
                borderColor: ColorName.inputBorder,
                text: 'https://${AppConstants.linkHost}/p/${ticket.code}',
              ),
            ],
          ),
      ],
    );
  }
}
