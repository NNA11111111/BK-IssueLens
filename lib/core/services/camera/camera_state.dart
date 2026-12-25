part of 'camera_cubit.dart';

enum ScanMode { scanProduct, analyzeSkin }

@freezed
abstract class CameraState with _$CameraState {
  const factory CameraState({
    File? imageFile,

    @Default(false) bool isProcessing,
    @Default(false) bool showGalleryPermissionDialog,
    String? resultPath,
    @Default(false) bool isFlashOn,
    @Default(true) bool isRearCamera,
    @Default(ScanMode.scanProduct) ScanMode scanMode,
    @Default(false) bool shouldCapture,
  }) = _CameraState;
}
