import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/app/app_router.dart';
import '../../../core/locators/locator.dart';
import '../../../core/services/dialog/dialog_service.dart';
import '../../../core/utils/logger.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/labeled_input.dart';
import '../../report/screen/capture_screen.dart';
import '../../report/widgets/take_photo_box.dart';
import '../../ticket/models/photo_draft.dart';
import '../../ticket/widgets/ticket_not_found.dart';
import '../../ticket/widgets/ticket_photo.dart';
import '../widgets/part_stepper.dart';

/// Đóng phiếu: bắt buộc có ảnh sau khi sửa.
@RoutePage()
class CloseJobScreen extends StatefulWidget {
  const CloseJobScreen({super.key, @PathParam('code') required this.code});

  final String code;

  @override
  State<CloseJobScreen> createState() => _CloseJobScreenState();
}

class _CloseJobScreenState extends State<CloseJobScreen> {
  late final _job = ticketRepository.find(widget.code);

  /// Vật tư đầu danh sách thường là thứ phải thay nên để sẵn 1.
  late final Map<String, int> _parts = {
    for (final (i, part) in (_job?.device.parts ?? const <String>[]).indexed)
      part: i == 0 ? 1 : 0,
  };
  final _note = TextEditingController();
  PhotoDraft? _photo;
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    // Rời trang mà chưa đóng phiếu thì bỏ ảnh.
    final photo = _photo;
    if (photo != null) unawaited(photoService.discard(photo));
    super.dispose();
  }

  Future<void> _capture() async {
    FocusScope.of(context).unfocus();
    final photo = await context.router.push<PhotoDraft>(
      CaptureRoute(purpose: CapturePurpose.repaired),
    );
    if (photo == null) return;
    if (!mounted) return photoService.discard(photo);
    final old = _photo;
    setState(() => _photo = photo);
    if (old != null) await photoService.discard(old);
  }

  Future<void> _finish(PhotoDraft photo) async {
    setState(() => _saving = true);
    try {
      await jobsCubit.finish(
        widget.code,
        photo: photo,
        usedParts: _parts,
        note: _note.text,
      );
      _photo = null; // Ảnh đã thuộc về phiếu.
      if (!mounted) return;
      context.router.popUntilRouteWithName(JobsRoute.name);
    } catch (error) {
      logger.e('Cannot close ticket: $error');
      if (!mounted) return;
      setState(() => _saving = false);
      await DialogService.toast('Chưa đóng được phiếu, hãy thử lại');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_job == null) return const TicketNotFound();
    final photo = _photo;
    return AppPage(
      pinnedHeader: CompactHeader(
        title: 'Đóng phiếu ${widget.code}',
        onBack: () => context.router.maybePop(),
      ),
      footer: [
        PrimaryButton(
          photo == null ? 'Chụp ảnh để đóng phiếu' : 'Đóng phiếu',
          loading: _saving,
          onPressed: photo == null ? null : () => _finish(photo),
        ),
      ],
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Text('Ảnh sau khi sửa', style: sectionTitleStyle),
            if (photo == null)
              TakePhotoBox(height: 244, onTap: _capture)
            else ...[
              TicketPhoto(photo.result, height: 190, label: 'Ảnh sau khi sửa'),
              SecondaryButton('Chụp lại', minHeight: 44, onPressed: _capture),
            ],
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text('Vật tư đã thay', style: sectionTitleStyle),
            for (final MapEntry(key: name, value: count) in _parts.entries)
              PartStepper(
                name: name,
                count: count,
                onChanged: (value) => setState(() => _parts[name] = value),
              ),
          ],
        ),
        LabeledInput(
          label: 'Ghi chú (không bắt buộc)',
          hint: 'Ví dụ: dây trong tường còn tốt',
          controller: _note,
          fontSize: 16,
          maxLines: 2,
          maxLength: 200,
          textCapitalization: TextCapitalization.sentences,
        ),
      ],
    );
  }
}
