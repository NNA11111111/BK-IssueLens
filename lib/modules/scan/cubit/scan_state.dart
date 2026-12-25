part of 'scan_cubit.dart';

@freezed
sealed class ScanState with _$ScanState {
  /// Đang xem máy đã có quyền camera chưa.
  const factory ScanState.checking() = ScanChecking;

  /// Giải thích trước khi xin quyền.
  const factory ScanState.askPermission() = ScanAskPermission;
  const factory ScanState.blocked() = ScanBlocked;
  const factory ScanState.scanning() = ScanScanning;
  const factory ScanState.found(RoomModel room) = ScanFound;

  /// Mã QR không phải tem báo hỏng.
  const factory ScanState.wrongCode() = ScanWrongCode;
}
