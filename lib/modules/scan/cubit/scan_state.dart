part of 'scan_cubit.dart';

@freezed
sealed class ScanState with _$ScanState {
  const factory ScanState.checking() = ScanChecking;

  const factory ScanState.askPermission() = ScanAskPermission;
  const factory ScanState.blocked() = ScanBlocked;
  const factory ScanState.scanning() = ScanScanning;
  const factory ScanState.found(String code, {RoomModel? room}) = ScanFound;

  const factory ScanState.wrongCode() = ScanWrongCode;
}
