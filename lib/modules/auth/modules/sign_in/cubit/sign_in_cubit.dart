import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../../common/mixin/cancelable_base_bloc.dart';
import '../../../../../core/locators/locator.dart';
import '../../../../../core/services/api_service/api_client.dart';
import '../../../../profile/models/user_model.dart';

part 'sign_in_state.dart';
part 'sign_in_cubit.freezed.dart';

class SignInCubit extends Cubit<SignInState>
    with CancelableBaseBloc<SignInState> {
  SignInCubit() : super(const SignInState.initial());

  FutureOr<void> signIn(String username, String password) async {
    emit(const SignInState.loading());
    try {
      final user = await authRepository.login(username, password);
      emit(SignInState.success(user: user));
    } catch (error) {
      emit(SignInState.error(errorMessage: problemOf(error)));
    }
  }
}
