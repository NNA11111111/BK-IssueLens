import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/extensions/string_x.dart';
import '../../../core/app/app_router.dart';
import '../../../core/locators/locator.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_cards.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/labeled_input.dart';
import '../../auth/modules/sign_in/cubit/sign_in_cubit.dart';

/// Kỹ thuật viên đăng nhập để nhận việc của tổ.
@RoutePage()
class TechnicianLoginScreen extends StatelessWidget {
  const TechnicianLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignInCubit(),
      child: const _LoginForm(),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _showPassword = false;
  String? _formError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    final email = _email.text.trim();
    final error = email.isEmpty || _password.text.isEmpty
        ? 'Hãy nhập cả email và mật khẩu.'
        : !email.isValidEmail()
        ? 'Email chưa đúng, hãy kiểm tra lại.'
        : null;
    setState(() => _formError = error);
    if (error == null) {
      context.read<SignInCubit>().signIn(email, _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignInCubit, SignInState>(
      listener: (context, state) => state.whenOrNull<void>(
        success: (user) {
          if (user != null) authCubit.login(user);
          context.router.replace(const JobsRoute());
        },
      ),
      builder: (context, state) {
        final loading = state.maybeWhen(
          loading: () => true,
          orElse: () => false,
        );
        final error =
            _formError ??
            state.whenOrNull(
              error: (message) => message ?? 'Chưa đăng nhập được.',
            );
        return AppPage(
          header: const HeroHeader(
            trailing: 'Phòng Cơ sở vật chất',
            title: 'Kỹ thuật viên',
            titleSize: 40,
            subtitle: 'Đăng nhập để nhận việc của tổ',
          ),
          children: [
            AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 18,
                children: [
                  LabeledInput(
                    label: 'Email của Trường',
                    controller: _email,
                    fontSize: 16,
                    enabled: !loading,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.username],
                  ),
                  LabeledInput(
                    label: 'Mật khẩu',
                    controller: _password,
                    fontSize: 16,
                    enabled: !loading,
                    obscureText: !_showPassword,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    onSubmitted: (_) => _submit(),
                  ),
                ],
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: LinkButton(
                _showPassword ? 'Ẩn mật khẩu' : 'Hiện mật khẩu',
                fontSize: 14,
                padding: EdgeInsets.zero,
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
            ),
            if (error != null) NoticeBox.danger(error),
            PrimaryButton('Đăng nhập', loading: loading, onPressed: _submit),
            Text(
              'Quên mật khẩu? Liên hệ quản trị viên hệ thống.',
              style: mutedStyle(14),
            ),
          ],
        );
      },
    );
  }
}
