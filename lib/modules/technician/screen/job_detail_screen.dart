import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../core/app/app_router.dart';
import '../../../core/locators/locator.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_cards.dart';
import '../../../shared/widgets/app_page.dart';
import '../../ticket/models/ticket_model.dart';
import '../../ticket/widgets/priority_badge.dart';
import '../../ticket/widgets/ticket_not_found.dart';
import '../../ticket/widgets/ticket_photo.dart';
import '../cubit/jobs_cubit.dart';
import '../widgets/job_text.dart';

/// Chi tiết việc: ảnh, gợi ý, và các nút theo trạng thái của phiếu.
@RoutePage()
class JobDetailScreen extends StatefulWidget {
  const JobDetailScreen({super.key, @PathParam('code') required this.code});

  final String code;

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  /// Đang chọn lý do chưa sửa được.
  bool _choosingReason = false;

  /// Phiếu trả về điều phối không còn thuộc tổ, giữ lại để trang không nháy
  /// trong lúc đóng.
  TicketModel? _lastJob;

  static const _pauseReasons = ['Thiếu vật tư', 'Phòng đang có giờ học'];

  Future<void> _pause(String reason) async {
    await jobsCubit.pause(widget.code, reason.toLowerCase());
    if (mounted) setState(() => _choosingReason = false);
  }

  Future<void> _giveBack() async {
    await jobsCubit.giveBack(widget.code);
    if (mounted) await context.router.maybePop();
  }

  @override
  Widget build(BuildContext context) {
    void back() => context.router.maybePop();

    return BlocBuilder<JobsCubit, JobsState>(
      bloc: jobsCubit,
      builder: (context, state) {
        final job = state.job(widget.code) ?? _lastJob;
        if (job == null) return const TicketNotFound();
        _lastJob = job;
        final choosing = _choosingReason && job.status == TicketStatus.doing;
        final place = roomRepository.find(job.roomCode)?.place;

        return AppPage(
          pinnedHeader: CompactHeader(
            title: job.code,
            onBack: back,
            trailing: PriorityBadge(job.priority),
          ),
          gap: 14,
          footer: _footer(job),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  '${job.roomCode}: ${job.name}',
                  style: ts(26, weight: FontWeight.w800, height: 1.25),
                ),
                Text([?place, job.jobMeta].join('. '), style: mutedStyle(14)),
              ],
            ),
            if (choosing) _reasons() else ..._info(job),
          ],
        );
      },
    );
  }

  List<Widget> _info(TicketModel job) => [
    TicketPhoto(job.photo, height: 190, label: 'Ảnh hiện trường của phiếu'),
    if (job.priority == TicketPriority.urgent &&
        job.status != TicketStatus.done)
      NoticeBox.danger(job.safetyNote),
    if (job.note.isNotEmpty) _Fact('Ghi chú của người báo', job.note),
    _Fact('AI đọc từ ảnh', job.aiSummary ?? 'Chưa có gợi ý cho phiếu này.'),
    _Fact('Nên mang theo', job.bring ?? job.device.parts.join(', ')),
  ];

  Widget _reasons() => SectionCard(
    children: [
      Text('Vì sao chưa sửa được?', style: sectionTitleStyle),
      for (final reason in _pauseReasons)
        SecondaryButton(reason, onPressed: () => _pause(reason)),
      SecondaryButton('Không phải việc của tổ', onPressed: _giveBack),
    ],
  );

  List<Widget> _footer(TicketModel job) => switch (job.status) {
    TicketStatus.assigned || TicketStatus.waiting => [
      PrimaryButton('Nhận việc', onPressed: () => jobsCubit.start(job.code)),
    ],
    TicketStatus.doing => [
      PrimaryButton(
        'Đã sửa xong',
        onPressed: () {
          setState(() => _choosingReason = false);
          context.router.push(CloseJobRoute(code: job.code));
        },
      ),
      SecondaryButton(
        _choosingReason ? 'Đóng lại' : 'Chưa sửa được',
        onPressed: () => setState(() => _choosingReason = !_choosingReason),
      ),
    ],
    TicketStatus.paused => [
      NoticeBox('Tạm dừng: ${job.pauseReason}'),
      PrimaryButton('Sửa tiếp', onPressed: () => jobsCubit.start(job.code)),
    ],
    TicketStatus.done => [
      const NoticeBox('Đã sửa xong. Người báo thấy được ảnh sau sửa.'),
      SecondaryButton(
        'Về danh sách việc',
        onPressed: () => context.router.maybePop(),
      ),
    ],
  };
}

class _Fact extends StatelessWidget {
  const _Fact(this.title, this.body);

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          title,
          style: ts(14, weight: FontWeight.w700, color: ColorName.primary),
        ),
        Text(body, style: ts(16)),
      ],
    );
  }
}
