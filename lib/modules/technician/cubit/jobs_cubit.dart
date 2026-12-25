import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../core/services/api_service/api_client.dart';
import '../../../core/services/dialog/dialog_service.dart';
import '../../../core/services/photo/photo_service.dart';
import '../../../data/local/shared_prefs/storage.dart';
import '../../ticket/models/photo_draft.dart';
import '../../ticket/models/ticket_model.dart';
import '../repositories/job_repository.dart';

part 'jobs_state.dart';
part 'jobs_cubit.freezed.dart';

@lazySingleton
class JobsCubit extends Cubit<JobsState> {
  JobsCubit(this._jobs, this._photos) : super(const JobsState());

  final JobRepository _jobs;
  final PhotoService _photos;
  int _changes = 0;

  String get team => Storage.user?.team ?? '';

  Future<void> open() {
    emit(const JobsState());
    return refresh();
  }

  Future<void> refresh() async {
    final changes = _changes;
    try {
      final jobs = await _jobs.load();
      if (changes != _changes) return;
      emit(state.copyWith(jobs: jobs, loading: false, problem: null));
    } catch (error) {
      emit(
        state.copyWith(
          loading: false,
          problem: problemOf(error),
          signedOut: error is ApiException && error.status == 401,
        ),
      );
    }
  }

  void pickTab(JobTab tab) => emit(state.copyWith(tab: tab, message: null));

  void clearMessage() => emit(state.copyWith(message: null));

  Future<void> start(String code) =>
      _try(() async => _show(await _jobs.change(code, 'accept'), JobTab.doing));

  Future<void> pause(String code, String reason) => _try(
    () async => _show(
      await _jobs.change(code, 'pause', reason: reason),
      JobTab.doing,
    ),
  );

  Future<bool> giveBack(String code) => _try(
    () async => _show(
      await _jobs.change(code, 'giveBack'),
      JobTab.fresh,
      'Đã trả phiếu $code về cán bộ điều phối.',
    ),
  );

  Future<bool> finish(
    String code, {
    required PhotoDraft photo,
    required Map<String, int> usedParts,
    required String note,
  }) => _try(() async {
    final ticket = await _jobs.close(
      code,
      photo: photo.result,
      usedParts: usedParts,
      note: note,
    );
    _show(
      ticket,
      JobTab.done,
      'Đã đóng phiếu $code. Người báo sẽ thấy ảnh sau sửa.',
    );
    await _photos.discard(photo);
  });

  Future<bool> _try(Future<void> Function() change) async {
    try {
      await change();
      return true;
    } catch (error) {
      await DialogService.toast(problemOf(error));
      if (error is ApiException) await refresh();
      return false;
    }
  }

  void _show(TicketModel ticket, JobTab tab, [String? message]) {
    _changes++;
    emit(
      state.copyWith(
        jobs: [
          for (final t in state.jobs)
            if (t.code != ticket.code) t,
          if (ticket.team == team) ticket,
        ],
        tab: tab,
        message: message,
      ),
    );
  }
}
