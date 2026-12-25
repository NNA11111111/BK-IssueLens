import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../core/app/app_navigation.dart';
import '../../../core/app/app_router.dart';
import '../../../core/locators/locator.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/line_icon.dart';
import '../../ticket/models/ticket_model.dart';
import '../cubit/room_cubit.dart';
import '../models/room_model.dart';
import '../widgets/issue_card.dart';

/// Trang phòng: các lỗi đang chờ sửa và nút báo lỗi.
@RoutePage()
class RoomScreen extends StatelessWidget {
  const RoomScreen({super.key, @PathParam('code') required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final room = roomRepository.find(code);
    if (room == null) return const _UnknownRoom();
    return BlocProvider(
      create: (_) => RoomCubit(ticketRepository, room.code),
      child: BlocBuilder<RoomCubit, List<TicketModel>>(
        builder: (context, issues) => issues.isEmpty
            ? _NoIssues(room: room)
            : _Issues(room: room, issues: issues),
      ),
    );
  }
}

class _Issues extends StatelessWidget {
  const _Issues({required this.room, required this.issues});

  final RoomModel room;
  final List<TicketModel> issues;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      header: _RoomHeader(room: room),
      gap: 14,
      footer: [
        PrimaryButton(
          'Báo lỗi khác',
          icon: LineIcons.plus,
          minHeight: 60,
          onPressed: () =>
              context.router.push(ReportRoute(roomCode: room.code)),
        ),
        Text(
          'Không cần đăng nhập. Mặt người trong ảnh được che ngay trên máy '
          'bạn.',
          textAlign: TextAlign.center,
          style: mutedStyle(13),
        ),
        LinkButton(
          'Dữ liệu của bạn được dùng thế nào?',
          fontSize: 13,
          onPressed: () => context.router.push(const PrivacyRoute()),
        ),
      ],
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(
              'Lỗi đang chờ sửa',
              style: ts(20, weight: FontWeight.w700, height: 1.3),
            ),
            Text(
              'Bấm xác nhận nếu bạn gặp đúng lỗi này.',
              style: mutedStyle(14),
            ),
          ],
        ),
        for (final ticket in issues)
          IssueCard(
            key: ValueKey(ticket.code),
            ticket: ticket,
            onToggleConfirm: () =>
                context.read<RoomCubit>().toggleConfirm(ticket),
            onTrack: () => context.router.push(TicketRoute(code: ticket.code)),
          ),
      ],
    );
  }
}

class _NoIssues extends StatelessWidget {
  const _NoIssues({required this.room});

  final RoomModel room;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      header: _RoomHeader(room: room),
      centered: true,
      gap: 14,
      crossAxisAlignment: CrossAxisAlignment.center,
      footer: [
        PrimaryButton(
          'Báo lỗi',
          icon: LineIcons.plus,
          minHeight: 60,
          onPressed: () =>
              context.router.push(ReportRoute(roomCode: room.code)),
        ),
        LinkButton(
          'Dữ liệu của bạn được dùng thế nào?',
          onPressed: () => context.router.push(const PrivacyRoute()),
        ),
      ],
      children: [
        const CircleIcon(
          LineIcons.check,
          color: ColorName.primary,
          background: ColorName.infoBg,
          size: 84,
          strokeWidth: 2.6,
        ),
        Text(
          'Phòng này chưa có lỗi nào',
          textAlign: TextAlign.center,
          style: ts(22, weight: FontWeight.w700, height: 1.4),
        ),
        Text(
          'Thấy thiết bị hỏng? Báo ngay, chỉ mất vài giây.',
          textAlign: TextAlign.center,
          style: mutedStyle(),
        ),
      ],
    );
  }
}

class _RoomHeader extends StatelessWidget {
  const _RoomHeader({required this.room});

  final RoomModel room;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: ColorName.primary,
        border: Border(
          bottom: BorderSide(color: ColorName.secondary, width: 8),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        10 + MediaQuery.paddingOf(context).top,
        20,
        24,
      ),
      child: ContentWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'BK-IssueLens',
                    style: ts(13, weight: FontWeight.w600, color: Colors.white),
                  ),
                ),
                LinkButton(
                  'Phiếu của tôi',
                  fontSize: 14,
                  color: Colors.white,
                  padding: const EdgeInsets.only(left: 8),
                  onPressed: () => context.router.push(const MyTicketsRoute()),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              spacing: 16,
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      room.code,
                      // Số phòng đã rất to, không phóng thêm theo cỡ chữ máy.
                      textScaler: TextScaler.noScaling,
                      style: ts(
                        104,
                        weight: FontWeight.w800,
                        height: 1,
                        spacing: -4,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const _RescanButton(),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              room.description,
              style: ts(16, weight: FontWeight.w500, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _RescanButton extends StatelessWidget {
  const _RescanButton();

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () => context.router.push(const ScanRoute()),
      style: OutlinedButton.styleFrom(
        fixedSize: const Size.fromWidth(80),
        minimumSize: const Size(80, 76),
        padding: const EdgeInsets.all(6),
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          const LineIcon(
            LineIcons.scan,
            color: Colors.white,
            size: 26,
            strokeWidth: 2,
          ),
          Text(
            'Quét lại',
            textAlign: TextAlign.center,
            style: ts(
              12,
              weight: FontWeight.w600,
              height: 1.3,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _UnknownRoom extends StatelessWidget {
  const _UnknownRoom();

  @override
  Widget build(BuildContext context) {
    return AppPage(
      pinnedHeader: CompactHeader(title: 'Trang phòng', onBack: context.goHome),
      centered: true,
      footer: [PrimaryButton('Tìm phòng khác', onPressed: context.goHome)],
      children: [
        Text(
          'Chưa có phòng này trong đợt thí điểm.',
          textAlign: TextAlign.center,
          style: mutedStyle(),
        ),
      ],
    );
  }
}
