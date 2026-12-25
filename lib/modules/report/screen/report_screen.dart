import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../core/app/app_navigation.dart';
import '../../../core/app/app_router.dart';
import '../../../core/locators/locator.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_cards.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/labeled_input.dart';
import '../../ticket/models/device_type.dart';
import '../../ticket/models/photo_draft.dart';
import '../../ticket/models/ticket_model.dart';
import '../../ticket/models/ticket_text.dart';
import '../../ticket/widgets/ticket_photo.dart';
import '../cubit/report_cubit.dart';
import '../widgets/choice_tiles.dart';
import '../widgets/report_offline_view.dart';
import '../widgets/take_photo_box.dart';
import 'capture_screen.dart';

/// Báo lỗi mới, gồm cả trạng thái mất mạng khi gửi.
@RoutePage()
class ReportScreen extends StatelessWidget {
  const ReportScreen({
    super.key,
    @PathParam('roomCode') required this.roomCode,
  });

  final String roomCode;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReportCubit(ticketRepository, photoService, roomCode),
      child: BlocConsumer<ReportCubit, ReportState>(
        listenWhen: (before, after) => before.sent != after.sent,
        listener: (context, state) {
          final sent = state.sent;
          if (sent != null) {
            context.router.replace(ReportSentRoute(code: sent.code));
          }
        },
        builder: (context, state) => PopScope(
          // Ở trang mất mạng, nút quay lại của máy đưa về phiếu đang điền.
          canPop: !state.offline,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) context.read<ReportCubit>().edit();
          },
          child: state.offline
              ? ReportOfflineView(state: state)
              : _ReportForm(state: state),
        ),
      ),
    );
  }
}

class _ReportForm extends StatefulWidget {
  const _ReportForm({required this.state});

  final ReportState state;

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  late final _note = TextEditingController(text: widget.state.draft.note);

  ReportCubit get _cubit => context.read<ReportCubit>();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    FocusScope.of(context).unfocus();
    final photo = await context.router.push<PhotoDraft>(
      CaptureRoute(purpose: CapturePurpose.damage),
    );
    if (photo != null && mounted) await _cubit.setPhoto(photo);
  }

  Future<void> _mask(PhotoDraft photo) async {
    FocusScope.of(context).unfocus();
    final masked = await context.router.push<PhotoDraft>(
      MaskRoute(photo: photo),
    );
    if (masked != null && mounted) await _cubit.setPhoto(masked);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final draft = state.draft;
    final duplicate = state.duplicate;

    return AppPage(
      pinnedHeader: CompactHeader(
        title: 'Báo lỗi mới',
        onBack: () => context.router.maybePop(),
        trailing: Text(
          draft.roomCode,
          style: ts(
            20,
            weight: FontWeight.w800,
            height: 1.3,
            color: Colors.white,
          ),
        ),
      ),
      footer: _footer(state),
      children: [
        _Section(
          title: 'Thiết bị nào hỏng?',
          child: EqualGrid(
            columns: 3,
            children: [
              for (final device in DeviceType.values)
                ChoiceTile(
                  label: device.label,
                  icon: device.icon,
                  minHeight: 82,
                  fontSize: 13,
                  selected: device == draft.device,
                  onPressed: () => _cubit.pickDevice(device),
                ),
            ],
          ),
        ),
        _Section(
          title: 'Bị làm sao?',
          child: Column(
            spacing: 10,
            children: [
              EqualGrid(
                columns: 2,
                children: [
                  for (final symptom in draft.device.symptoms)
                    ChoiceTile(
                      label: symptom.label,
                      selected: symptom.label == draft.symptom,
                      onPressed: () => _cubit.pickSymptom(symptom),
                    ),
                ],
              ),
              if (state.symptom?.danger != null)
                const NoticeBox.danger(
                  'Đừng chạm vào thiết bị. Báo ngay giảng viên hoặc bảo vệ, '
                  'rồi gửi phiếu này.',
                ),
            ],
          ),
        ),
        if (duplicate != null)
          _DuplicateCard(ticket: duplicate)
        else
          _Section(
            title: 'Ảnh hiện trường',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                if (draft.photo case final photo?)
                  _PhotoPreview(
                    photo: photo,
                    onRetake: _capture,
                    onMask: () => _mask(photo),
                    onRemove: _cubit.removePhoto,
                  )
                else
                  TakePhotoBox(height: 204, onTap: _capture),
                LabeledInput(
                  label: 'Ghi chú (không bắt buộc)',
                  labelSize: 14,
                  fontSize: 16,
                  hint: 'Ví dụ: ổ cắm cạnh bàn giảng viên',
                  controller: _note,
                  maxLength: 120,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: _cubit.setNote,
                ),
              ],
            ),
          ),
        if (state.failed)
          const NoticeBox.danger(
            'Chưa gửi được phiếu. Hãy thử lại sau ít phút.',
          ),
      ],
    );
  }

  List<Widget> _footer(ReportState state) {
    final duplicate = state.duplicate;
    if (duplicate != null) {
      return [
        if (duplicate.confirmedByMe)
          PrimaryButton(
            'Về trang phòng',
            onPressed: () => context.goToRoom(state.draft.roomCode),
          )
        else
          PrimaryButton('Tôi cũng gặp', onPressed: _cubit.confirmDuplicate),
      ];
    }
    if (state.symptom == null) {
      return const [PrimaryButton('Chọn triệu chứng để gửi', onPressed: null)];
    }
    return [
      PrimaryButton(
        state.draft.photo == null ? 'Gửi không kèm ảnh' : 'Gửi phiếu',
        loading: state.submitting,
        onPressed: _cubit.submit,
      ),
    ];
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text(title, style: ts(16, weight: FontWeight.w700, height: 1.4)),
        child,
      ],
    );
  }
}

class _DuplicateCard extends StatelessWidget {
  const _DuplicateCard({required this.ticket});

  final TicketModel ticket;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      children: [
        Text('Lỗi này đã có người báo', style: sectionTitleStyle),
        Text(
          '${ticket.name}, báo ${TicketText.relative(ticket.reportedAt)}, '
          '${ticket.confirmCount} người xác nhận. ${ticket.roomStatusLabel}.',
          style: mutedStyle(15),
        ),
        if (ticket.mine)
          Text(
            'Đây là phiếu bạn đã gửi. Bạn không cần gửi lại.',
            style: ts(15, weight: FontWeight.w700, color: ColorName.infoText),
          )
        else if (ticket.confirmedByMe)
          Text(
            'Đã thêm xác nhận của bạn.',
            style: ts(15, weight: FontWeight.w700, color: ColorName.infoText),
          )
        else
          Text(
            'Bấm "Tôi cũng gặp" để thêm một lượt xác nhận. Bạn không cần gửi '
            'phiếu mới.',
            style: mutedStyle(15),
          ),
      ],
    );
  }
}

class _PhotoPreview extends StatelessWidget {
  const _PhotoPreview({
    required this.photo,
    required this.onRetake,
    required this.onMask,
    required this.onRemove,
  });

  final PhotoDraft photo;
  final VoidCallback onRetake;
  final VoidCallback onMask;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final badge = photo.faceCheckFailed
        ? 'Chưa tự che được mặt'
        : photo.faces > 0
        ? 'Đã che ${photo.faces} khuôn mặt'
        : photo.cells.isNotEmpty
        ? 'Đã che thêm ${photo.cells.length} ô'
        : null;
    SecondaryButton button(String label, VoidCallback onPressed) =>
        SecondaryButton(
          label,
          minHeight: 44,
          fontSize: 14,
          borderColor: ColorName.inputBorder,
          onPressed: onPressed,
        );

    return Column(
      spacing: 10,
      children: [
        Stack(
          children: [
            TicketPhoto(
              photo.result,
              height: 150,
              label: 'Ảnh hiện trường bạn vừa chụp',
            ),
            if (badge != null)
              Positioned(right: 8, bottom: 8, child: PhotoBadge(badge)),
          ],
        ),
        EqualGrid(
          columns: 3,
          children: [
            button('Chụp lại', onRetake),
            button('Che thêm', onMask),
            button('Xóa ảnh', onRemove),
          ],
        ),
      ],
    );
  }
}
