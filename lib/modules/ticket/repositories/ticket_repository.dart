import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

import '../../../data/local/shared_prefs/storage.dart';
import '../../room/repositories/room_repository.dart';
import '../models/device_type.dart';
import '../models/report_draft.dart';
import '../models/ticket_model.dart';
import 'ticket_seed.dart';

/// Máy đang mất mạng nên chưa gửi được phiếu.
class NoNetworkException implements Exception {
  const NoNetworkException();
}

/// Nguồn dữ liệu phiếu, dùng chung cho người báo và kỹ thuật viên.
///
/// Dự án chưa có API cho phiếu nên dữ liệu lưu trên máy, lần đầu mở app có sẵn
/// phiếu mẫu. Phần việc của cán bộ điều phối (thuộc bản Web) được làm thay
/// trong [submit]: phiếu mới được xếp mức và giao thẳng cho tổ phụ trách.
/// Khi có API chỉ cần thay phần thân của lớp này.
@lazySingleton
class TicketRepository {
  TicketRepository() {
    _subject = BehaviorSubject.seeded(_load());
  }

  late final BehaviorSubject<List<TicketModel>> _subject;

  @visibleForTesting
  Future<bool> Function() isOnline = _checkOnline;

  @visibleForTesting
  DateTime Function() now = DateTime.now;

  static Future<bool> _checkOnline() async {
    final result = await Connectivity().checkConnectivity();
    return result.any((r) => r != ConnectivityResult.none);
  }

  /// Phát danh sách hiện tại ngay khi lắng nghe, rồi phát lại mỗi khi đổi.
  Stream<List<TicketModel>> watch() => _subject.stream;

  List<TicketModel> get all => _subject.value;

  TicketModel? find(String input) {
    final key = RoomRepository.normalize(input);
    for (final t in all) {
      if (RoomRepository.normalize(t.code) == key) return t;
    }
    return null;
  }

  /// Lỗi chưa sửa xong của một phòng, việc gấp và mới lên trước.
  static List<TicketModel> openInRoom(List<TicketModel> all, String roomCode) {
    return all.where((t) => t.roomCode == roomCode && t.status.isOpen).toList()
      ..sort((a, b) {
        final byPriority = a.priority.index.compareTo(b.priority.index);
        return byPriority != 0
            ? byPriority
            : b.reportedAt.compareTo(a.reportedAt);
      });
  }

  /// Phiếu còn mở có cùng thiết bị và triệu chứng trong phòng.
  TicketModel? findDuplicate(
    String roomCode,
    DeviceType device,
    String? symptom,
  ) {
    for (final t in openInRoom(all, roomCode)) {
      if (t.device == device && t.symptom == symptom) return t;
    }
    return null;
  }

  /// Gửi phiếu mới. Ném [NoNetworkException] khi máy mất mạng.
  Future<TicketModel> submit(ReportDraft draft) async {
    final symptom = draft.device.symptom(draft.symptom);
    if (symptom == null) throw ArgumentError.value(draft.symptom, 'symptom');
    if (!await isOnline()) throw const NoNetworkException();

    final time = now();
    // Nước rò gần ổ điện là việc của Tổ Điện dù nhóm Nước chưa có tổ.
    final team = symptom.danger != null ? 'Điện' : draft.device.team;
    final ticket = TicketModel(
      code: '${draft.roomCode}-${_nextNumber()}',
      roomCode: draft.roomCode,
      device: draft.device,
      symptom: symptom.label,
      name: symptom.issueName,
      reportedAt: time,
      priority: symptom.danger != null
          ? TicketPriority.urgent
          : TicketPriority.normal,
      status: team == null ? TicketStatus.waiting : TicketStatus.assigned,
      team: team,
      assignedAt: team == null ? null : time,
      mine: true,
      confirmedByMe: true,
      photo: draft.photo?.result,
      note: draft.note.trim(),
    );
    await _save([...all, ticket]);
    return ticket;
  }

  /// Số phiếu tăng dần trên toàn trường.
  String _nextNumber() {
    final last = all
        .map((t) => int.tryParse(t.code.split('-').last) ?? 0)
        .fold(0, (a, b) => a > b ? a : b);
    return '${last + 1}'.padLeft(4, '0');
  }

  Future<void> setConfirmed(String code, bool confirmed) => _update(code, (t) {
    if (t.confirmedByMe == confirmed) return t;
    return t.copyWith(
      confirmedByMe: confirmed,
      confirmCount: t.confirmCount + (confirmed ? 1 : -1),
    );
  });

  Future<void> setNotify(String code, bool notify) =>
      _update(code, (t) => t.copyWith(notify: notify));

  Future<void> verify(String code) =>
      _update(code, (t) => t.copyWith(verified: true));

  /// "Vẫn còn lỗi": phiếu quay về đầu hàng đợi của tổ đã sửa.
  Future<void> reopen(String code) => _update(
    code,
    (t) => t.copyWith(status: TicketStatus.assigned, reopened: true),
  );

  Future<void> undoReopen(String code) => _update(
    code,
    (t) => t.canUndoReopen
        ? t.copyWith(status: TicketStatus.done, reopened: false)
        : t,
  );

  // ===== Kỹ thuật viên =====

  Future<void> start(String code) => _update(
    code,
    (t) => t.copyWith(
      status: TicketStatus.doing,
      startedAt: now(),
      pauseReason: null,
    ),
  );

  Future<void> pause(String code, String reason) => _update(
    code,
    (t) => t.copyWith(status: TicketStatus.paused, pauseReason: reason),
  );

  /// Trả phiếu về cho cán bộ điều phối chuyển tổ khác.
  Future<void> giveBack(String code) => _update(
    code,
    (t) => t.copyWith(
      status: TicketStatus.waiting,
      team: null,
      assignedAt: null,
      startedAt: null,
      pauseReason: null,
    ),
  );

  Future<TicketModel?> close(
    String code, {
    required String afterPhoto,
    required Map<String, int> usedParts,
    String note = '',
  }) async {
    await _update(
      code,
      (t) => t.copyWith(
        status: TicketStatus.done,
        closedAt: now(),
        afterPhoto: afterPhoto,
        usedParts: usedParts,
        closeNote: note.trim(),
        reopened: false,
        verified: false,
      ),
    );
    return find(code);
  }

  // ===== Phiếu chưa gửi =====

  /// Phiếu đang giữ của phòng [roomCode], nếu có.
  ReportDraft? heldDraft(String roomCode) {
    final json = Storage.reportDraft;
    if (json == null) return null;
    try {
      final draft = ReportDraft.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );
      return draft.roomCode == roomCode ? draft : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> holdDraft(ReportDraft draft) =>
      Storage.setReportDraft(jsonEncode(draft.toJson()));

  Future<void> clearDraft() => Storage.setReportDraft(null);

  // ===== Lưu trữ =====

  List<TicketModel> _load() {
    final json = Storage.tickets;
    if (json != null) {
      try {
        return (jsonDecode(json) as List)
            .map((e) => TicketModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        // Dữ liệu hỏng hoặc khác phiên bản: dùng lại phiếu mẫu.
      }
    }
    return seedTickets(DateTime.now());
  }

  Future<void> _update(
    String code,
    TicketModel Function(TicketModel) change,
  ) async {
    await _save([
      for (final t in all)
        if (t.code == code) change(t) else t,
    ]);
  }

  Future<void> _save(List<TicketModel> tickets) async {
    _subject.add(tickets);
    await Storage.setTickets(
      jsonEncode(tickets.map((t) => t.toJson()).toList()),
    );
  }
}
