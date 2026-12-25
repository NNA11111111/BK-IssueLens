import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../common/mixin/cancelable_base_bloc.dart';
import '../../../core/services/api_service/api_client.dart';
import '../../room/models/room_model.dart';
import '../../room/repositories/room_repository.dart';

part 'scan_state.dart';
part 'scan_cubit.freezed.dart';

class ScanCubit extends Cubit<ScanState> with CancelableBaseBloc<ScanState> {
  ScanCubit(this._rooms) : super(const ScanState.checking());

  final RoomRepository _rooms;

  @visibleForTesting
  Future<bool> Function() hasPermission = () => Permission.camera.isGranted;

  @visibleForTesting
  Future<bool> Function() askPermission = () =>
      Permission.camera.request().isGranted;

  Future<void> init() async {
    emit(
      await hasPermission()
          ? const ScanState.scanning()
          : const ScanState.askPermission(),
    );
  }

  Future<bool> openCamera() async {
    final granted = await askPermission();
    emit(granted ? const ScanState.scanning() : const ScanState.blocked());
    return granted;
  }

  Future<void> recheck() async {
    if (state is ScanBlocked && await hasPermission()) {
      emit(const ScanState.scanning());
    }
  }

  Future<void> onCodes(List<String> codes) async {
    if (state is! ScanScanning || codes.isEmpty) return;
    final code = codes.map(RoomRepository.codeFromQr).nonNulls.firstOrNull;
    if (code == null) return emit(const ScanState.wrongCode());
    final found = ScanState.found(code);
    emit(found);
    try {
      final room = await _rooms.load(code);
      if (state == found) emit(ScanState.found(code, room: room));
    } on ApiException catch (error) {
      if (state == found && error.status == 404) {
        emit(const ScanState.wrongCode());
      }
    } on NoNetworkException {
      return;
    }
  }

  void scanAgain() => emit(const ScanState.scanning());
}
