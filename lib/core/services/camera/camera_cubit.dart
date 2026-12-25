import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';

part 'camera_state.dart';
part 'camera_cubit.freezed.dart';

typedef Cropper = Future<String?> Function(String sourcePath);

@singleton
class CameraCubit extends Cubit<CameraState> {
  final ImagePicker _picker = ImagePicker();

  CameraCubit() : super(const CameraState());

  File? get getImageFile => state.imageFile;

  void setImageFile(File imageFile) {
    emit(state.copyWith(imageFile: imageFile));
  }

  void clearImageFile() {
    emit(state.copyWith(imageFile: null));
  }

  void dismissPermissionDialog() {
    if (state.showGalleryPermissionDialog) {
      emit(state.copyWith(showGalleryPermissionDialog: false));
    }
  }

  void setProcessing(bool value) => emit(state.copyWith(isProcessing: value));

  void toggleFlash(bool value) => emit(state.copyWith(isFlashOn: value));

  void setFlash(bool value) => emit(state.copyWith(isFlashOn: value));

  void toggleCamera() =>
      emit(state.copyWith(isRearCamera: !state.isRearCamera));

  void setRearCamera(bool value) => emit(state.copyWith(isRearCamera: value));

  void setScanMode(ScanMode mode) => emit(state.copyWith(scanMode: mode));

  Future<void> processCapturedPath(
    String filePath, {
    required Cropper cropper,
  }) async {
    try {
      final cropped = await cropper(filePath);
      if (cropped != null) {
        emit(state.copyWith(resultPath: cropped));
      }
    } finally {
      emit(state.copyWith(isProcessing: false));
    }
  }

  Future<void> pickFromGallery({required Cropper cropper}) async {
    emit(state.copyWith(isProcessing: true));

    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery);
      if (picked != null) {
        final cropped = await cropper(picked.path);
        if (cropped != null) {
          emit(state.copyWith(resultPath: cropped));
        }
      }
    } catch (e) {
      emit(state.copyWith(showGalleryPermissionDialog: true));
    } finally {
      emit(state.copyWith(isProcessing: false));
    }
  }

  void consumeResult() {
    if (state.resultPath != null) {
      emit(state.copyWith(resultPath: null));
    }
  }

  void triggerCapture() {
    emit(state.copyWith(shouldCapture: true));
  }

  void resetCaptureFlag() {
    if (state.shouldCapture) {
      emit(state.copyWith(shouldCapture: false));
    }
  }
}
