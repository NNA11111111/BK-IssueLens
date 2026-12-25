import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/locators/locator.dart';
import '../cubit/home_cubit.dart';
import 'home_body.dart';

/// Tìm phòng: quét mã QR hoặc nhập số phòng.
@RoutePage()
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HomeCubit(roomRepository),
      child: const HomeBody(),
    );
  }
}
