import 'package:freezed_annotation/freezed_annotation.dart';

import 'device_type.dart';

part 'ticket_model.freezed.dart';
part 'ticket_model.g.dart';

enum TicketStatus {
  /// Chờ cán bộ giao cho một tổ.
  waiting,

  /// Đã giao cho tổ, chưa ai nhận.
  assigned,
  doing,
  paused,
  done;

  bool get isOpen => this != done;
}

enum TicketPriority {
  urgent('Khẩn'),
  high('Cao'),
  normal('Vừa'),
  low('Thấp');

  const TicketPriority(this.label);

  final String label;
}

/// Phiếu báo hỏng.
@freezed
abstract class TicketModel with _$TicketModel {
  const TicketModel._();

  const factory TicketModel({
    /// Số phòng và 4 chữ số, ví dụ E201-0147.
    required String code,
    required String roomCode,
    required DeviceType device,

    /// Nhãn triệu chứng, khớp với [Symptom.label].
    required String symptom,
    required String name,
    required DateTime reportedAt,
    @Default(TicketPriority.normal) TicketPriority priority,
    @Default(TicketStatus.waiting) TicketStatus status,
    String? team,
    @Default(1) int confirmCount,
    @Default(false) bool confirmedByMe,

    /// Phiếu gửi từ máy này.
    @Default(false) bool mine,

    /// Người báo muốn nhận thông báo khi sửa xong.
    @Default(false) bool notify,
    DateTime? assignedAt,
    DateTime? startedAt,
    DateTime? closedAt,
    String? pauseReason,

    /// Đường dẫn asset (assets/...) hoặc tên file trong kho ảnh của app.
    String? photo,
    String? afterPhoto,
    @Default('') String note,
    @Default('') String closeNote,
    @Default(<String, int>{}) Map<String, int> usedParts,
    String? aiSummary,
    String? bring,

    /// Người báo bấm "Vẫn còn lỗi" sau khi phiếu đã đóng.
    @Default(false) bool reopened,

    /// Người báo xác nhận đã hết lỗi.
    @Default(false) bool verified,
  }) = _TicketModel;

  factory TicketModel.fromJson(Map<String, dynamic> json) =>
      _$TicketModelFromJson(json);

  SafetyRisk? get danger => device.symptom(symptom)?.danger;

  /// Vừa mở lại và chưa ai sửa tiếp, nên còn hoàn tác được.
  bool get canUndoReopen =>
      reopened && closedAt != null && status == TicketStatus.assigned;
}
