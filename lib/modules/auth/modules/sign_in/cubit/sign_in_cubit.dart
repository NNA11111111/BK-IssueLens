import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../../common/constants/constants.dart';
import '../../../../../common/mixin/cancelable_base_bloc.dart';
import '../../../../../core/locators/locator.dart';
import '../../../../../core/utils/logger.dart';
import '../../../../profile/models/user_model.dart';
import '../../../models/request/login_request.dart';

part 'sign_in_state.dart';
part 'sign_in_cubit.freezed.dart';

class SignInCubit extends Cubit<SignInState>
    with CancelableBaseBloc<SignInState> {
  SignInCubit() : super(const SignInState.initial());

  FutureOr<void> signIn(String username, String password) async {
    emit(const SignInState.loading());

    if (AppConstants.isDemo) return _signInDemo(username, password);

    final loginRequest = LoginRequest(email: username, password: password);

    // Gọi AuthService để thực hiện đăng nhập với đối tượng LoginRequest
    final response = await authRepository.login(request: loginRequest);

    // Xử lý kết quả của AuthService
    await response.fold(
      (success) async {
        await authRepository.saveToken(
          success.meta.accessToken,
          success.meta.refreshToken,
        );
        final userInfo = await userRepository.getProfile();

        await userInfo.fold(
          (userInfo) async {
            logger.i('User info fetched successfully after login');
            await authRepository.saveUserInfo(userInfo.userInfo);
            emit(SignInState.success(user: userInfo.userInfo));
          },
          (error) async {
            logger.e('Failed to get user info: $error');
            await authRepository.logout();
            emit(SignInState.error(errorMessage: error.displayMessage));
          },
        );
      },
      (failure) async {
        logger.e('Login error: ${failure.displayMessage}');

        emit(SignInState.error(errorMessage: failure.displayMessage));
      },
    );
  }

  /// Chưa có API: chỉ nhận tài khoản dùng thử khai báo trong .env.
  Future<void> _signInDemo(String email, String password) async {
    final isValid =
        AppConstants.demoTechPassword.isNotEmpty &&
        email.trim().toLowerCase() == AppConstants.demoTechEmail &&
        password == AppConstants.demoTechPassword;
    if (!isValid) {
      emit(
        const SignInState.error(
          errorMessage: 'Email hoặc mật khẩu không đúng.',
        ),
      );
      return;
    }
    final user = UserModel(
      userId: 'demo-to-dien',
      email: AppConstants.demoTechEmail,
      displayName: 'Tổ Điện',
      role: 'technician',
    );
    await authRepository.saveUserInfo(user);
    emit(SignInState.success(user: user));
  }
}
