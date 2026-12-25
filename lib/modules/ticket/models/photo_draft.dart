import 'package:freezed_annotation/freezed_annotation.dart';

part 'photo_draft.freezed.dart';
part 'photo_draft.g.dart';

@freezed
abstract class PhotoDraft with _$PhotoDraft {
  const PhotoDraft._();

  const factory PhotoDraft({
    required String base,

    required String result,
    required int width,
    required int height,
    @Default(0) int faces,

    @Default(false) bool faceCheckFailed,

    @Default(<int>[]) List<int> cells,
  }) = _PhotoDraft;

  factory PhotoDraft.fromJson(Map<String, dynamic> json) =>
      _$PhotoDraftFromJson(json);

  static const columns = 7;

  int get rows => (columns * height / width).round().clamp(1, 40);

  double get aspectRatio => width / height;
}
