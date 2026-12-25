import 'dart:async';
import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../core/app/app_router.dart';
import '../../../core/locators/locator.dart';
import '../../../core/utils/logger.dart';
import '../../../core/utils/utility.dart';
import '../../../data/local/shared_prefs/storage.dart';
import '../../profile/models/user_model.dart';

part 'splash_state.dart';
part 'splash_cubit.freezed.dart';

@singleton
class SplashCubit extends Cubit<SplashState> {
  StreamSubscription<int>? _tickerSubscription;
  static const int _splashDuration = 1;
  Timer? _timer;

  SplashCubit() : super(SplashState.initial());

  @override
  Future<void> close() {
    _tickerSubscription?.cancel();
    _timer?.cancel();
    return super.close();
  }

  void initialize(BuildContext context) async {
    final isConnected = await _checkInternetConnection();
    if (!isConnected) {
      logger.i('SPLASH CUBIT: No internet connection');
    }

    if (Storage.userDefault == null) {
      logger.i('SPLASH CUBIT: Creating new userDefault');
      await _createUserDefault();
    }

    _openApp(context);

    await Storage.incrementAppLaunchCount();

    await _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      logger.i('SPLASH CUBIT: Loading initial products and filters...');
      await Future.wait([]);

      logger.i(
        'SPLASH CUBIT: Initial products and filters loaded successfully',
      );
    } catch (e) {
      logger.e('SPLASH CUBIT: Failed to load initial data: ${e.toString()}');
    }
  }

  Future<bool> _checkInternetConnection() async {
    final List<ConnectivityResult> connectivityResult = await (Connectivity()
        .checkConnectivity());

    return connectivityResult.contains(ConnectivityResult.mobile) ||
        connectivityResult.contains(ConnectivityResult.wifi);
  }

  void _startSplashTimer(BuildContext context, PageRouteInfo route) {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      int remaining = _splashDuration - timer.tick;
      if (remaining > 0) {
        emit(_RunInProgress(remaining));
      } else {
        _moveToApp(context, route);
      }
    });
  }

  void _moveToApp(BuildContext context, PageRouteInfo route) {
    context.router.replace(route);
    _timer?.cancel();
    notificationService.openLaunchTicket();
  }

  Future<void> _createUserDefault() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    String deviceName = "";
    String deviceId = "";

    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      deviceName = androidInfo.model;
      deviceId = await Utility.getStableId();
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      deviceName = iosInfo.name;
      deviceId = await Utility.getStableId();
    }

    final userDefault = UserModel(userId: deviceId, displayName: deviceName);

    logger.i(
      'SPLASH BLOC: Creating new userDefault with Device Name: $deviceName',
    );
    logger.i('SPLASH BLOC: Creating new userDefault with Device ID: $deviceId');

    Storage.setDeviceId(deviceId);
    Storage.setDeviceName(deviceName);
    Storage.setUserDefault(userDefault);
  }

  void _openApp(BuildContext context) {
    final user = Storage.user;
    if (user != null) authCubit.login(user);
    _startSplashTimer(context, const MainRoute());
  }
}
