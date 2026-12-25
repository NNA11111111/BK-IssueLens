part of 'report_cubit.dart';

@freezed
abstract class ReportState with _$ReportState {
  const ReportState._();

  const factory ReportState({
    required ReportDraft draft,

    /// Phiếu đang mở có cùng lỗi trong phòng.
    TicketModel? duplicate,
    @Default(false) bool submitting,

    /// Lần gửi gần nhất thất bại vì mất mạng.
    @Default(false) bool offline,

    /// Khác null khi đã gửi xong.
    TicketModel? sent,

    /// Lỗi khác lỗi mạng.
    @Default(false) bool failed,
  }) = _ReportState;

  Symptom? get symptom => draft.device.symptom(draft.symptom);
}
