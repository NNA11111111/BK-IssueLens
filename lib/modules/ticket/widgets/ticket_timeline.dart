import 'package:flutter/material.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/line_icon.dart';
import '../models/ticket_model.dart';
import '../models/ticket_text.dart';

enum _StepState { done, current, upcoming }

typedef _Step = ({String title, String detail, _StepState state});

class TicketTimeline extends StatelessWidget {
  const TicketTimeline({super.key, required this.ticket});

  final TicketModel ticket;

  List<_Step> get _steps {
    final t = ticket;
    final assigned = t.status != TicketStatus.waiting;
    final working =
        t.status == TicketStatus.doing || t.status == TicketStatus.paused;
    final assignedAt = t.assignedAt;
    final startedAt = t.startedAt;
    final received = (
      title: 'Đã nhận phiếu',
      detail: TicketText.short(t.reportedAt),
      state: _StepState.done,
    );
    if (t.status == TicketStatus.dropped) {
      return [
        received,
        (
          title: 'Cán bộ không xử lý phiếu này',
          detail: 'Lý do: ${t.dropReason}',
          state: _StepState.current,
        ),
      ];
    }
    return [
      received,
      if (assigned)
        (
          title: 'Cán bộ đã xác nhận mức ${t.priority.label}',
          detail: [
            if (assignedAt != null) TicketText.short(assignedAt),
            'chuyển Tổ ${t.team}',
          ].join(', '),
          state: _StepState.done,
        )
      else
        (
          title: 'Chờ cán bộ xem phiếu',
          detail: 'Phiếu sẽ được chuyển cho tổ phụ trách',
          state: _StepState.current,
        ),
      if (t.status == TicketStatus.paused)
        (
          title: 'Tạm dừng sửa',
          detail: 'Lý do: ${t.pauseReason}',
          state: _StepState.current,
        )
      else if (working)
        (
          title: 'Kỹ thuật viên đang sửa',
          detail: startedAt == null
              ? 'Tổ ${t.team}'
              : 'Bắt đầu ${TicketText.short(startedAt)}',
          state: _StepState.current,
        )
      else
        (
          title: assigned ? 'Chờ kỹ thuật viên nhận' : 'Sửa chữa',
          detail: assigned
              ? 'Tổ ${t.team} đã có phiếu này'
              : 'Bắt đầu sau khi có tổ nhận',
          state: assigned ? _StepState.current : _StepState.upcoming,
        ),
      (
        title: 'Sửa xong',
        detail: 'Ảnh sau sửa sẽ hiện ở đây',
        state: _StepState.upcoming,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final steps = _steps;
    return Column(
      children: [
        for (final (i, step) in steps.indexed)
          _StepRow(step: step, isLast: i == steps.length - 1),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.isLast});

  final _Step step;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final done = step.state == _StepState.done;
    final upcoming = step.state == _StepState.upcoming;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done
                        ? ColorName.primary
                        : upcoming
                        ? Colors.white
                        : ColorName.secondary,
                    border: done
                        ? null
                        : Border.all(
                            width: 3,
                            color: upcoming
                                ? ColorName.inputBorder
                                : ColorName.ink,
                          ),
                  ),
                  child: done
                      ? const LineIcon(
                          LineIcons.check,
                          color: Colors.white,
                          size: 16,
                          strokeWidth: 3,
                        )
                      : null,
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 3,
                      color: done ? ColorName.primary : ColorName.cardBorder,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 2, bottom: isLast ? 0 : 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    step.title,
                    style: ts(
                      16,
                      weight: FontWeight.w700,
                      color: upcoming ? ColorName.textMuted : ColorName.ink,
                    ),
                  ),
                  Text(step.detail, style: mutedStyle(14)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
