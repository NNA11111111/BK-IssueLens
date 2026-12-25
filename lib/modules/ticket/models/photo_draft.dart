import 'package:freezed_annotation/freezed_annotation.dart';

part 'photo_draft.freezed.dart';
part 'photo_draft.g.dart';

/// Ảnh vừa chụp, đã che mặt, chưa gửi.
@freezed
abstract class PhotoDraft with _$PhotoDraft {
  const PhotoDraft._();

  const factory PhotoDraft({
    /// Ảnh đã che mặt, chưa có các ô che thêm.
    required String base,

    /// Ảnh sẽ gửi đi: [base] cộng các ô che thêm.
    required String result,
    required int width,
    required int height,
    @Default(0) int faces,

    /// Máy không chạy được bước tìm khuôn mặt.
    @Default(false) bool faceCheckFailed,

    /// Các ô người dùng che thêm, đánh số từ trái sang phải, trên xuống dưới.
    @Default(<int>[]) List<int> cells,
  }) = _PhotoDraft;

  factory PhotoDraft.fromJson(Map<String, dynamic> json) =>
      _$PhotoDraftFromJson(json);

  static const columns = 7;

  /// Số hàng sao cho ô gần vuông.
  int get rows => (columns * height / width).round().clamp(1, 40);

  double get aspectRatio => width / height;
}
