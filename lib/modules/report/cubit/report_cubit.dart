import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../common/mixin/cancelable_base_bloc.dart';
import '../../../core/services/photo/photo_service.dart';
import '../../ticket/models/device_type.dart';
import '../../ticket/models/photo_draft.dart';
import '../../ticket/models/report_draft.dart';
import '../../ticket/models/ticket_model.dart';
import '../../ticket/repositories/ticket_repository.dart';

part 'report_state.dart';
part 'report_cubit.freezed.dart';

class ReportCubit extends Cubit<ReportState>
    with CancelableBaseBloc<ReportState> {
  ReportCubit(this._tickets, this._photos, String roomCode)
    : super(
        ReportState(
          // Phiếu chưa gửi được lần trước thì mở lại để gửi tiếp.
          draft:
              _tickets.heldDraft(roomCode) ?? ReportDraft(roomCode: roomCode),
        ),
      ) {
    _update(state.draft);
  }

  final TicketRepository _tickets;
  final PhotoService _photos;

  void _update(ReportDraft draft) {
    emit(
      state.copyWith(
        draft: draft,
        duplicate: _tickets.findDuplicate(
          draft.roomCode,
          draft.device,
          draft.symptom,
        ),
        failed: false,
      ),
    );
  }

  void pickDevice(DeviceType device) {
    if (device == state.draft.device) return;
    _update(state.draft.copyWith(device: device, symptom: null));
  }

  void pickSymptom(Symptom symptom) =>
      _update(state.draft.copyWith(symptom: symptom.label));

  void setNote(String note) => _update(state.draft.copyWith(note: note));

  /// Thay ảnh. Ảnh cũ không còn dùng thì xoá khỏi máy.
  Future<void> setPhoto(PhotoDraft photo) async {
    final old = state.draft.photo;
    _update(state.draft.copyWith(photo: photo));
    if (old != null && old.base != photo.base) await _photos.discard(old);
    await _syncHeldDraft();
  }

  Future<void> removePhoto() async {
    final old = state.draft.photo;
    if (old == null) return;
    _update(state.draft.copyWith(photo: null));
    await _photos.discard(old);
    await _syncHeldDraft();
  }

  /// Phiếu đang giữ không được trỏ tới ảnh đã xoá.
  Future<void> _syncHeldDraft() async {
    if (_tickets.heldDraft(state.draft.roomCode) != null) {
      await _tickets.holdDraft(state.draft);
    }
  }

  /// "Tôi cũng gặp" cho lỗi đã có người báo.
  Future<void> confirmDuplicate() async {
    final duplicate = state.duplicate;
    if (duplicate == null) return;
    await _tickets.setConfirmed(duplicate.code, true);
    _update(state.draft);
  }

  Future<void> submit() async {
    if (state.submitting || state.symptom == null) return;
    final draft = state.draft;
    emit(state.copyWith(submitting: true, failed: false));
    try {
      final ticket = await _tickets.submit(draft);
      await _tickets.clearDraft();
      if (draft.photo != null) await _photos.keepResultOnly(draft.photo!);
      emit(state.copyWith(submitting: false, sent: ticket));
    } on NoNetworkException {
      await _tickets.holdDraft(draft);
      emit(state.copyWith(submitting: false, offline: true));
    } catch (_) {
      emit(state.copyWith(submitting: false, failed: true));
    }
  }

  /// "Sửa phiếu" ở trang mất mạng.
  void edit() => emit(state.copyWith(offline: false));

  @override
  Future<void> close() async {
    // Rời trang mà chưa gửi: ảnh nháp không nằm trong phiếu đang giữ thì xoá.
    final photo = state.draft.photo;
    if (photo != null && state.sent == null && !state.submitting) {
      final held = _tickets.heldDraft(state.draft.roomCode)?.photo;
      if (held?.base != photo.base) await _photos.discard(photo);
    }
    return super.close();
  }
}
