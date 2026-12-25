import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

import '../../../core/services/api_service/api_client.dart';
import '../../../core/services/photo/photo_service.dart';
import '../../../data/local/shared_prefs/storage.dart';
import '../../room/repositories/room_repository.dart';
import '../models/device_type.dart';
import '../models/report_draft.dart';
import '../models/ticket_model.dart';

@lazySingleton
class TicketRepository {
  TicketRepository(this._api, this._photos) {
    _subject = BehaviorSubject.seeded(_load());
  }

  final ApiClient _api;
  final PhotoService _photos;
  late final BehaviorSubject<List<TicketModel>> _subject;

  @visibleForTesting
  DateTime Function() now = DateTime.now;

  Stream<List<TicketModel>> watch() => _subject.stream;

  List<TicketModel> get all => _subject.value;

  TicketModel? find(String input) {
    final key = RoomRepository.normalize(input);
    for (final t in all) {
      if (RoomRepository.normalize(t.code) == key) return t;
    }
    return null;
  }

  static List<TicketModel> openInRoom(List<TicketModel> all, String roomCode) {
    return all.where((t) => t.roomCode == roomCode && t.status.isOpen).toList()
      ..sort((a, b) {
        final byPriority = a.priority.index.compareTo(b.priority.index);
        return byPriority != 0
            ? byPriority
            : b.reportedAt.compareTo(a.reportedAt);
      });
  }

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

  Future<TicketModel> submit(ReportDraft draft) async {
    final photo = draft.photo;
    final sent = await _api.send(
      'POST',
      '/tickets',
      data: FormData.fromMap({
        'roomCode': draft.roomCode,
        'device': draft.device.name,
        'symptom': draft.symptom,
        'note': draft.note.trim(),
        if (photo != null)
          'photo': await MultipartFile.fromFile(
            _photos.file(photo.result).path,
            filename: photo.result,
          ),
      }),
    );
    return _receive(sent['ticket'] as Map<String, dynamic>);
  }

  Future<TicketModel> load(String input) async {
    final code = RoomRepository.normalize(input);
    try {
      return await _receive(await _api.send('GET', '/tickets/$code/status'));
    } on ApiException catch (error) {
      if (error.status == 404) {
        await _save([
          for (final t in all)
            if (RoomRepository.normalize(t.code) != code) t,
        ]);
      }
      rethrow;
    }
  }

  Future<void> refreshMine() async {
    await Future.wait([
      for (final t in all)
        if (t.mine) load(t.code).then((_) {}, onError: (_) {}),
    ]);
  }

  Future<void> replaceOpenInRoom(
    String roomCode,
    List<TicketModel> open,
  ) async {
    final codes = {for (final t in open) t.code};
    bool gone(TicketModel t) =>
        t.roomCode == roomCode && t.status.isOpen && !codes.contains(t.code);
    final closedMine = all.where((t) => t.mine && gone(t)).toList();
    await _save([
      for (final t in all)
        if (!codes.contains(t.code) && !gone(t)) t,
      for (final t in open) _keepLocal(t),
      ...closedMine,
    ]);
    for (final t in closedMine) {
      await load(t.code).then((_) {}, onError: (_) {});
    }
  }

  Future<void> setConfirmed(String code, bool confirmed) async {
    await _receive(
      await _api.send(confirmed ? 'POST' : 'DELETE', '/tickets/$code/confirm'),
    );
  }

  TicketModel _keepLocal(TicketModel fresh) {
    final old = find(fresh.code);
    return old == null
        ? fresh
        : fresh.copyWith(notify: old.notify, verified: old.verified);
  }

  Future<TicketModel> _receive(Map<String, dynamic> json) async {
    final ticket = _keepLocal(TicketModel.fromApi(json));
    await _save([
      for (final t in all)
        if (t.code != ticket.code) t,
      ticket,
    ]);
    return ticket;
  }

  Future<void> setNotify(String code, bool notify) =>
      _update(code, (t) => t.copyWith(notify: notify));

  Future<void> verify(String code) =>
      _update(code, (t) => t.copyWith(verified: true));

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

  List<TicketModel> _load() {
    final json = Storage.myTickets;
    if (json == null) return [];
    try {
      return (jsonDecode(json) as List)
          .map((e) => TicketModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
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
    await Storage.setMyTickets(
      jsonEncode([
        for (final t in tickets)
          if (t.mine) t.toJson(),
      ]),
    );
  }
}
