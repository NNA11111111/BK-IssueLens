import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_cards.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/line_icon.dart';
import '../../ticket/models/photo_draft.dart';
import '../cubit/report_cubit.dart';

/// Mất mạng khi gửi: phiếu được giữ trên máy, chờ gửi lại.
class ReportOfflineView extends StatelessWidget {
  const ReportOfflineView({super.key, required this.state});

  final ReportState state;

  String _photoLabel(PhotoDraft? photo) {
    if (photo == null) return 'Không có';
    final masked = photo.faces > 0 || photo.cells.isNotEmpty;
    if (photo.faces > 0) return '1 ảnh, đã che mặt';
    return masked ? '1 ảnh, đã che ${photo.cells.length} ô' : '1 ảnh';
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ReportCubit>();
    final danger = state.symptom?.danger;
    return AppPage(
      pinnedHeader: CompactHeader(
        title: 'Báo lỗi mới',
        onBack: cubit.edit,
        trailing: Text(
          state.draft.roomCode,
          style: ts(
            20,
            weight: FontWeight.w800,
            height: 1.3,
            color: Colors.white,
          ),
        ),
      ),
      footer: [
        PrimaryButton(
          'Gửi lại',
          loading: state.submitting,
          onPressed: cubit.submit,
        ),
        LinkButton('Sửa phiếu', onPressed: cubit.edit),
      ],
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              const CircleIcon(
                LineIcons.offline,
                color: ColorName.error,
                background: ColorName.dangerBg,
                size: 72,
                iconSize: 36,
                strokeWidth: 2,
              ),
              Text(
                'Chưa gửi được',
                style: ts(30, weight: FontWeight.w800, height: 1.2),
              ),
              Text(
                'Máy đang mất mạng. Phiếu vẫn được giữ trên máy bạn, có mạng '
                'lại thì bấm gửi lại.',
                style: mutedStyle(),
              ),
            ],
          ),
        ),
        SectionCard(
          children: [
            Text('Phiếu đang giữ', style: sectionTitleStyle),
            InfoRow('Phòng', state.draft.roomCode),
            InfoRow('Lỗi', state.symptom?.issueName ?? ''),
            InfoRow('Ảnh', _photoLabel(state.draft.photo)),
          ],
        ),
        if (danger != null)
          NoticeBox.danger(
            '${danger.sign}: đừng chờ mạng, hãy báo giảng viên hoặc bảo vệ '
            'ngay.',
          ),
      ],
    );
  }
}
