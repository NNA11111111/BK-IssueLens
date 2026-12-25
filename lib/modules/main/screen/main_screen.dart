import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../core/app/app_router.dart';
import '../../../core/services/rating_app/rating_app_controller.dart';
import '../../../data/local/shared_prefs/storage.dart';

/// Trang gốc của app. Thiết kế không có thanh điều hướng dưới nên chỉ chứa
/// trang tìm phòng.
@RoutePage()
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const Duration _ratingDialogDelay = Duration(milliseconds: 500);

  @override
  void initState() {
    super.initState();
    _checkAndShowRatingDialog();
  }

  @override
  Widget build(BuildContext context) {
    return const AutoTabsRouter(routes: [HomeRoute()]);
  }

  void _checkAndShowRatingDialog() {
    if (!Storage.isSecondLaunch) return;

    Future.delayed(_ratingDialogDelay, () async {
      if (mounted) {
        final rateController = RateAppController(context);
        await rateController.showRateDialog();
      }
    });
  }
}
