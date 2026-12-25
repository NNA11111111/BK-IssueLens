import 'package:injectable/injectable.dart';

import '../../../common/constants/constants.dart';
import '../../../core/services/api_service/api_client.dart';
import '../../ticket/models/ticket_model.dart';
import '../../ticket/repositories/ticket_repository.dart';
import '../models/room_model.dart';

@lazySingleton
class RoomRepository {
  RoomRepository(this._api, this._tickets);

  final ApiClient _api;
  final TicketRepository _tickets;
  final _rooms = <String, RoomModel>{};

  static String normalize(String input) =>
      input.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

  static String? codeFromQr(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'https') return null;
    if (uri.host != AppConstants.linkHost) return null;
    final path = uri.pathSegments;
    if (path.length != 2 || path.first != 'r') return null;
    final code = normalize(path.last);
    return code.isEmpty ? null : code;
  }

  RoomModel? find(String code) => _rooms[normalize(code)];

  Future<RoomModel> load(String input) async {
    final json = await _api.send('GET', '/rooms/${normalize(input)}');
    final room = RoomModel.fromJson(json);
    _rooms[room.code] = room;
    await _tickets.replaceOpenInRoom(room.code, [
      for (final ticket in json['tickets'] as List)
        TicketModel.fromApi(ticket as Map<String, dynamic>),
    ]);
    return room;
  }
}
