import 'package:freezed_annotation/freezed_annotation.dart';

import 'device_type.dart';

part 'ticket_model.freezed.dart';
part 'ticket_model.g.dart';

enum TicketStatus {
  waiting,

  assigned,
  doing,
  paused,
  done,
  dropped;

  bool get isOpen => this != done && this != dropped;
}

enum TicketPriority {
  urgent('Khẩn'),
  high('Cao'),
  normal('Vừa'),
  low('Thấp');

  const TicketPriority(this.label);

  final String label;
}

@freezed
abstract class TicketModel with _$TicketModel {
  const TicketModel._();

  const factory TicketModel({
    required String code,
    required String roomCode,
    required DeviceType device,

    required String symptom,
    required String name,
    required DateTime reportedAt,
    @Default(TicketPriority.normal) TicketPriority priority,
    @Default(TicketStatus.waiting) TicketStatus status,
    String? team,
    @Default(1) int confirmCount,
    @Default(false) bool confirmedByMe,

    @Default(false) bool mine,

    @Default(false) bool notify,
    DateTime? assignedAt,
    DateTime? startedAt,
    DateTime? closedAt,
    String? pauseReason,
    String? dropReason,

    String? photo,
    String? afterPhoto,
    @Default('') String note,
    @Default('') String closeNote,
    @Default(<String, int>{}) Map<String, int> usedParts,
    String? aiSummary,
    String? bring,

    @Default(false) bool reopened,

    @Default(false) bool verified,
    String? place,
  }) = _TicketModel;

  factory TicketModel.fromJson(Map<String, dynamic> json) =>
      _$TicketModelFromJson(json);

  factory TicketModel.fromApi(Map<String, dynamic> json) {
    final ticket = TicketModel.fromJson(json);
    final ai = json['ai'] as Map<String, dynamic>?;
    final bring = (ai?['bring'] as List?)?.join(', ');
    return ticket.copyWith(
      reportedAt: ticket.reportedAt.toLocal(),
      assignedAt: ticket.assignedAt?.toLocal(),
      startedAt: ticket.startedAt?.toLocal(),
      closedAt: ticket.closedAt?.toLocal(),
      photo: json['hasPhoto'] == true ? '/tickets/${ticket.code}/photo' : null,
      afterPhoto: json['hasAfterPhoto'] == true
          ? '/tickets/${ticket.code}/after-photo'
          : null,
      place: json['block'] == null
          ? null
          : 'Khu ${json['block']}, tầng ${json['floor']}',
      aiSummary: ai?['summary'] as String?,
      bring: bring == null || bring.isEmpty ? null : bring,
    );
  }

  SafetyRisk? get danger => device.symptom(symptom)?.danger;

  bool get canUndoReopen =>
      reopened && closedAt != null && status == TicketStatus.waiting;
}
