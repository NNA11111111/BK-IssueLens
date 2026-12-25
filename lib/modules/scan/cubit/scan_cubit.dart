import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../common/mixin/cancelable_base_bloc.dart';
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

  /// Trả về false nếu vẫn chưa có quyền.
  Future<bool> openCamera() async {
    final granted = await askPermission();
    emit(granted ? const ScanState.scanning() : const ScanState.blocked());
    return granted;
  }

  /// Quay lại app từ cài đặt: có quyền rồi thì mở camera luôn.
  Future<void> recheck() async {
    if (state is ScanBlocked && await hasPermission()) {
      emit(const ScanState.scanning());
    }
  }

  /// Nhận các mã thấy trong cùng một khung hình. Có tem của phòng thì ưu tiên,
  /// dù bên cạnh có poster mang mã khác.
  void onCodes(List<String> codes) {
    if (state is! ScanScanning || codes.isEmpty) return;
    for (final raw in codes) {
      final room = _rooms.fromQr(raw);
      if (room != null) return emit(ScanState.found(room));
    }
    emit(const ScanState.wrongCode());
  }

  void scanAgain() => emit(const ScanState.scanning());
}
