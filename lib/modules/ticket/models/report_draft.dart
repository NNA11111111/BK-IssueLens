import 'package:freezed_annotation/freezed_annotation.dart';

import 'device_type.dart';
import 'photo_draft.dart';

part 'report_draft.freezed.dart';
part 'report_draft.g.dart';

/// Nội dung người dùng đang điền ở trang báo lỗi. Được giữ lại trên máy khi
/// gửi không được vì mất mạng.
@freezed
abstract class ReportDraft with _$ReportDraft {
  const factory ReportDraft({
    required String roomCode,
    @Default(DeviceType.electric) DeviceType device,
    String? symptom,
    PhotoDraft? photo,
    @Default('') String note,
  }) = _ReportDraft;

  factory ReportDraft.fromJson(Map<String, dynamic> json) =>
      _$ReportDraftFromJson(json);
}
