import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../../data/local/shared_prefs/storage.dart';

class NoNetworkException implements Exception {
  const NoNetworkException();
}

class ApiException implements Exception {
  const ApiException(this.status, this.message);

  final int status;
  final String message;
}

String problemOf(Object error) => switch (error) {
  NoNetworkException() => 'Máy đang mất mạng. Có mạng lại thì thử lại nhé.',
  ApiException(:final message) => message,
  _ => 'Có lỗi xảy ra. Hãy thử lại sau ít phút.',
};

@lazySingleton
class ApiClient {
  ApiClient(@Named('baseDioClient') this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> send(
    String method,
    String path, {
    Object? data,
  }) => _request(path, Options(method: method), data);

  Future<List<dynamic>> list(String path) => _request(path, Options());

  Future<void> run(String method, String path) =>
      _request<void>(path, Options(method: method));

  Future<Uint8List> bytes(String path) =>
      _request(path, Options(responseType: ResponseType.bytes));

  Future<T> _request<T>(String path, Options options, [Object? data]) async {
    final token = await Storage.getAccessToken();
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: data,
        options: options.copyWith(
          headers: {
            'X-Device-Id': Storage.reporterId,
            if (token != null) 'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data as T;
    } on DioException catch (error) {
      final response = error.response;
      if (response == null) throw const NoNetworkException();
      final body = response.data;
      throw ApiException(
        response.statusCode!,
        body is Map && body['detail'] is String
            ? body['detail'] as String
            : 'Máy chủ đang bận. Hãy thử lại sau ít phút.',
      );
    }
  }
}
