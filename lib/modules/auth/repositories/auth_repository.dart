import 'package:injectable/injectable.dart';
import 'package:result_dart/result_dart.dart';

import '../../../core/services/api_service/api_client.dart';
import '../../../core/services/api_service/api_error.dart';
import '../../../core/services/api_service/api_service.dart';
import '../../../data/local/shared_prefs/storage.dart';
import '../../profile/models/user_model.dart';
import '../api/auth_service.dart';
import '../models/request/signup_request.dart';
import '../models/response/base_response.dart';

@LazySingleton()
class AuthRepository {
  AuthRepository(this._authClient, this._api);

  final AuthService _authClient;
  final ApiClient _api;

  Future<UserModel> login(String email, String password) async {
    final json = await _api.send(
      'POST',
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    await Storage.setAccessToken(json['token'] as String);
    final account = json['account'] as Map<String, dynamic>;
    if (account['role'] != 'technician') {
      await logout();
      throw const ApiException(
        403,
        'Tài khoản này dành cho trang web của cán bộ.',
      );
    }
    final user = UserModel(
      email: account['email'] as String,
      displayName: account['name'] as String,
      role: account['role'] as String,
      team: account['team'] as String,
    );
    await Storage.setUser(user);
    return user;
  }

  Future<Result<BaseResponse, ApiError>> signup({
    required SignUpRequest request,
  }) async {
    return _authClient.signup(request).tryGet((response) => response);
  }

  Future<void> logout() async {
    try {
      await _api.run('POST', '/auth/logout');
    } catch (_) {
    } finally {
      await Storage.clearInfoUser();
    }
  }
}
