part of 'report_cubit.dart';

@freezed
abstract class ReportState with _$ReportState {
  const ReportState._();

  const factory ReportState({
    required ReportDraft draft,

    TicketModel? duplicate,
    @Default(false) bool submitting,

    @Default(false) bool offline,

    TicketModel? sent,

    @Default(false) bool failed,
  }) = _ReportState;

  Symptom? get symptom => draft.device.symptom(draft.symptom);
}
