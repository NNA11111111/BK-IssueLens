import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../core/services/notification/notification_service.dart';
import '../../../data/local/shared_prefs/storage.dart';
import '../../ticket/models/photo_draft.dart';
import '../../ticket/models/ticket_model.dart';
import '../../ticket/repositories/ticket_repository.dart';

part 'jobs_state.dart';
part 'jobs_cubit.freezed.dart';

/// Việc của tổ. Dùng chung cho ba trang: danh sách, chi tiết, đóng phiếu.
@lazySingleton
class JobsCubit extends Cubit<JobsState> {
  JobsCubit(this._tickets, this._notifications) : super(const JobsState()) {
    _tickets.watch().listen((_) => _refresh());
  }

  final TicketRepository _tickets;
  final NotificationService _notifications;

  /// Tài khoản kỹ thuật viên mang tên tổ: "Tổ Điện" thì tổ là "Điện".
  String get team =>
      (Storage.user?.displayName ?? '').replaceFirst(RegExp('^Tổ '), '');

  void _refresh() => emit(
    state.copyWith(jobs: _tickets.all.where((t) => t.team == team).toList()),
  );

  /// Gọi khi vừa đăng nhập hoặc mở trang danh sách.
  void open() {
    emit(const JobsState());
    _refresh();
  }

  void pickTab(JobTab tab) => emit(state.copyWith(tab: tab, message: null));

  void clearMessage() => emit(state.copyWith(message: null));

  /// Nhận việc hoặc sửa tiếp.
  Future<void> start(String code) async {
    await _tickets.start(code);
    emit(state.copyWith(tab: JobTab.doing));
  }

  Future<void> pause(String code, String reason) =>
      _tickets.pause(code, reason);

  Future<void> giveBack(String code) async {
    await _tickets.giveBack(code);
    emit(
      state.copyWith(
        tab: JobTab.fresh,
        message: 'Đã trả phiếu $code về cán bộ điều phối.',
      ),
    );
  }

  Future<void> finish(
    String code, {
    required PhotoDraft photo,
    required Map<String, int> usedParts,
    required String note,
  }) async {
    final ticket = await _tickets.close(
      code,
      afterPhoto: photo.result,
      usedParts: usedParts,
      note: note,
    );
    emit(
      state.copyWith(
        tab: JobTab.done,
        message: 'Đã đóng phiếu $code. Người báo sẽ thấy ảnh sau sửa.',
      ),
    );
    if (ticket != null && ticket.mine && ticket.notify) {
      await _notifications.showRepaired(ticket);
    }
  }
}
