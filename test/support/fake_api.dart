import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';

typedef Json = Map<String, dynamic>;

const techEmail = 'tech@example.test';
const techPassword = 'test-only';

class FakeApi implements HttpClientAdapter {
  FakeApi() {
    reset();
  }

  bool online = true;
  String? session;
  late List<Json> tickets;

  static const _rooms = {
    'E201': ('E', 2),
    'E104': ('E', 1),
    'F108': ('F', 1),
    'F207': ('F', 2),
    'B305': ('B', 3),
    'C204': ('C', 2),
  };

  void reset() {
    online = true;
    session = null;
    tickets = [
      _ticket(
        'E201-0145',
        'cooling',
        'Không lạnh',
        'Điều hòa không lạnh',
        status: 'doing',
        team: 'Điện lạnh',
        confirmCount: 6,
      ),
      _ticket(
        'E201-0139',
        'projector',
        'Hình nhòe',
        'Máy chiếu bị nhòe',
        confirmCount: 2,
      ),
      _ticket(
        'F108-0146',
        'cooling',
        'Chảy nước',
        'Điều hòa chảy nước',
        priority: 'high',
        confirmCount: 9,
      ),
      _ticket('C204-0136', 'furniture', 'Gãy, lỏng', 'Bàn ghế gãy, lỏng'),
      _ticket(
        'B305-0144',
        'light',
        'Nhấp nháy',
        'Đèn nhấp nháy',
        status: 'assigned',
        team: 'Điện',
        confirmCount: 3,
      ),
      _ticket(
        'B305-0098',
        'light',
        'Không sáng',
        'Đèn không sáng',
        status: 'done',
        team: 'Điện',
        mine: true,
        usedParts: {'Bóng tuýp 1,2 m': 1},
      ),
    ];
  }

  Json ticket(String code) => tickets.firstWhere((t) => t['code'] == code);

  static Json _ticket(
    String code,
    String device,
    String symptom,
    String name, {
    String priority = 'normal',
    String status = 'waiting',
    String? team,
    int confirmCount = 1,
    bool mine = false,
    Json usedParts = const {},
  }) {
    final reported = DateTime.now().subtract(const Duration(hours: 3));
    String at(int minutes) =>
        reported.add(Duration(minutes: minutes)).toUtc().toIso8601String();
    return {
      'code': code,
      'roomCode': code.split('-').first,
      'device': device,
      'symptom': symptom,
      'name': name,
      'priority': priority,
      'status': status,
      'team': team,
      'confirmCount': confirmCount,
      'confirmedByMe': mine,
      'mine': mine,
      'hasPhoto': false,
      'hasAfterPhoto': false,
      'note': '',
      'block': code[0],
      'floor': int.parse(code[1]),
      'reopened': false,
      'pauseReason': null,
      'closeNote': '',
      'usedParts': usedParts,
      'reportedAt': at(0),
      'assignedAt': team == null ? null : at(10),
      'startedAt': const ['doing', 'done'].contains(status) ? at(20) : null,
      'closedAt': status == 'done' ? at(50) : null,
    };
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (!online) throw const SocketException('offline');
    await requestStream?.drain<void>();
    final path = options.uri.pathSegments;
    if (path.last.endsWith('photo')) {
      return ResponseBody.fromBytes(base64Decode(_pixel), 200);
    }
    final signedIn =
        session != null &&
        options.headers['Authorization'] == 'Bearer $session';
    final (status, body) = path.first == 'admin' && !signedIn
        ? _error(401, 'Bạn cần đăng nhập.')
        : _answer(options.method, path, options.data);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  static const _pixel =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==';

  (int, Object?) _answer(String method, List<String> path, Object? data) {
    switch ((method, path)) {
      case ('POST', ['auth', 'login']):
        final form = data as Json;
        if (form['email'] != techEmail || form['password'] != techPassword) {
          return _error(401, 'Email hoặc mật khẩu không đúng.');
        }
        session = 'session';
        return (
          200,
          {
            'token': session,
            'account': {
              'email': techEmail,
              'name': 'Tổ Điện',
              'role': 'technician',
              'team': 'Điện',
            },
          },
        );
      case ('POST', ['auth', 'logout']):
        session = null;
        return (204, null);
      case ('GET', ['admin', 'tickets']):
        return (
          200,
          [
            for (final t in tickets)
              if (t['team'] == 'Điện') t,
          ],
        );
      case ('PATCH', ['admin', 'tickets', final code]):
        return _change(ticket(code), data as Json);
      case ('POST', ['admin', 'tickets', final code, 'close']):
        final form = data as FormData;
        final fields = Map.fromEntries(form.fields);
        if (form.files.single.key != 'photo') return _error(422, 'Thiếu ảnh.');
        return (
          200,
          ticket(code)..addAll({
            'status': 'done',
            'closedAt': DateTime.now().toUtc().toIso8601String(),
            'hasAfterPhoto': true,
            'usedParts': jsonDecode(fields['usedParts']!),
            'closeNote': fields['note'],
          }),
        );
      case ('GET', ['rooms', final code]):
        final room = _rooms[code];
        if (room == null) return _error(404, 'Không tìm thấy phòng này.');
        return (
          200,
          {
            'code': code,
            'block': room.$1,
            'floor': room.$2,
            'kind': 'phòng lý thuyết',
            'tickets': [
              for (final t in tickets)
                if (t['roomCode'] == code && t['status'] != 'done') t,
            ],
          },
        );
      case ('POST', ['tickets']):
        return _send(Map.fromEntries((data as FormData).fields));
      case (_, ['tickets', final code, final action]):
        final ticket = _find(code);
        if (ticket == null) return _error(404, 'Không tìm thấy phiếu này.');
        if (action == 'reopen') {
          final reopened = method == 'POST';
          ticket.addAll({
            'status': reopened ? 'waiting' : 'done',
            'reopened': reopened,
          });
        }
        if (action == 'confirm') {
          ticket['confirmedByMe'] = method == 'POST';
          ticket['confirmCount'] += method == 'POST' ? 1 : -1;
        }
        return (200, ticket);
    }
    return _error(404, 'Not Found');
  }

  (int, Object?) _change(Json ticket, Json change) {
    switch ((change['action'], ticket['status'])) {
      case ('accept', 'assigned' || 'paused'):
        ticket.addAll({'status': 'doing', 'pauseReason': null});
      case ('pause', 'doing'):
        ticket.addAll({'status': 'paused', 'pauseReason': change['reason']});
      case ('giveBack', _):
        ticket.addAll({'status': 'waiting', 'team': null});
      default:
        return _error(409, 'Phiếu vừa đổi trạng thái.');
    }
    return (200, ticket);
  }

  (int, Json) _send(Map<String, String> form) {
    for (final t in tickets) {
      if (t['status'] != 'done' &&
          t['roomCode'] == form['roomCode'] &&
          t['device'] == form['device'] &&
          t['symptom'] == form['symptom']) {
        return (200, {'duplicate': true, 'ticket': t});
      }
    }
    final sent = _ticket(
      '${form['roomCode']}-0${147 + tickets.length - 6}',
      form['device']!,
      form['symptom']!,
      form['symptom']!,
      mine: true,
    );
    tickets.add(sent);
    return (201, {'duplicate': false, 'ticket': sent});
  }

  Json? _find(String code) {
    for (final t in tickets) {
      if ((t['code'] as String).replaceAll('-', '') == code) return t;
      if (t['code'] == code) return t;
    }
    return null;
  }

  static (int, Json) _error(int status, String detail) =>
      (status, {'detail': detail});

  @override
  void close({bool force = false}) {}
}
