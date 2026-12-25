import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../core/services/api_service/api_client.dart';
import '../../../core/services/photo/photo_service.dart';
import '../../ticket/models/ticket_model.dart';

@lazySingleton
class JobRepository {
  JobRepository(this._api, this._photos);

  final ApiClient _api;
  final PhotoService _photos;

  Future<List<TicketModel>> load() async => [
    for (final json in await _api.list('/admin/tickets'))
      TicketModel.fromApi(json as Map<String, dynamic>),
  ];

  Future<TicketModel> change(
    String code,
    String action, {
    String reason = '',
  }) async => TicketModel.fromApi(
    await _api.send(
      'PATCH',
      '/admin/tickets/$code',
      data: {'action': action, 'reason': reason},
    ),
  );

  Future<TicketModel> close(
    String code, {
    required String photo,
    required Map<String, int> usedParts,
    required String note,
  }) async => TicketModel.fromApi(
    await _api.send(
      'POST',
      '/admin/tickets/$code/close',
      data: FormData.fromMap({
        'photo': await MultipartFile.fromFile(
          _photos.file(photo).path,
          filename: photo,
        ),
        'usedParts': jsonEncode(usedParts),
        'note': note.trim(),
      }),
    ),
  );
}
