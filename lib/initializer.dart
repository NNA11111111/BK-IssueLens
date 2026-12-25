// ignore_for_file: avoid_print

import 'dart:async';
import 'dart:isolate';
import 'dart:ui';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:talker_bloc_logger/talker_bloc_logger_observer.dart';
import 'package:talker_flutter/talker_flutter.dart';

import 'core/locators/di/getit_utils.dart';
import 'core/locators/locator.dart';
import 'core/services/notification/ticket_watch.dart';
import 'data/local/shared_prefs/storage.dart';
import 'shared/widgets/app_text.dart';
import 'core/services/switch_theme/switch_theme_cubit.dart';

class Initializer {
  Initializer._();
  static final Initializer _singleton = Initializer._();

  static Initializer get instance => _singleton;

  void init(VoidCallback runApp) {
    runZonedGuarded<Future<void>>(
      () async {
        WidgetsFlutterBinding.ensureInitialized();

        await dotenv.load(fileName: '.env');

        await _initFirebase();

        await Storage.setup();

        await GetItUtils.setup();

        await photoService.setup();

        await TicketWatch.setup();

        await _setupErrorHooks(talker);

        Bloc.observer = TalkerBlocObserver(talker: talker);

        await preferredOrientations();

        await ScreenUtil.ensureScreenSize();

        final themeCubit = getIt<SwitchThemeCubit>();
        _initStatusBar(themeCubit);

        ErrorWidget.builder = (details) {
          return Material(
            color: Colors.transparent,
            child: Center(
              child: AppText(
                kDebugMode ? details.exceptionAsString() : 'Đã xảy ra lỗi',
                textAlign: TextAlign.center,
              ),
            ),
          );
        };

        runApp();
      },
      (Object error, StackTrace stack) {
        if (getIt.isRegistered<Talker>()) {
          getIt<Talker>().handle(error, stack);
        } else {
          FlutterError.dumpErrorToConsole(
            FlutterErrorDetails(exception: error, stack: stack),
          );
          if (kDebugMode) {
            print('Unhandled (pre-DI) error: $error');
          }
        }
      },
    );
  }

  Future<void> _initFirebase() async {
    try {
      await Firebase.initializeApp();
      await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true);
    } catch (error) {
      if (kDebugMode) print('Firebase is not configured, skipped: $error');
    }
  }

  void _initStatusBar(SwitchThemeCubit themeCubit) {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: SystemUiOverlay.values,
    );

    _updateSystemUIOverlayStyle(themeCubit.state.themeMode);
  }

  void _updateSystemUIOverlayStyle(ThemeMode themeMode) {
    final isDarkMode = themeMode == ThemeMode.dark;

    SystemChrome.setSystemUIOverlayStyle(
      isDarkMode
          ? SystemUiOverlayStyle.dark.copyWith(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.light,
              systemNavigationBarColor: const Color(0xFF121212),
              systemNavigationBarIconBrightness: Brightness.light,
            )
          : SystemUiOverlayStyle.light.copyWith(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.dark,
              systemNavigationBarColor: const Color(0xFFFFFFFF),
              systemNavigationBarIconBrightness: Brightness.dark,
            ),
    );
  }

  void updateStatusBarTheme(ThemeMode themeMode) {
    _updateSystemUIOverlayStyle(themeMode);
  }

  static Future<void> preferredOrientations() async {
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  Future<void> _setupErrorHooks(
    Talker talker, {
    bool catchFlutterErrors = true,
  }) async {
    if (catchFlutterErrors) {
      FlutterError.onError = (FlutterErrorDetails details) async {
        _reportError(details.exception, details.stack, talker);
        if (kDebugMode) FlutterError.presentError(details);
      };
    }

    PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
      _reportError(error, stack, talker);
      return true;
    };

    if (!kIsWeb) {
      Isolate.current.addErrorListener(
        RawReceivePort((dynamic pair) async {
          final isolateError = pair as List<dynamic>;
          final err = isolateError.isNotEmpty ? isolateError.first : null;
          final st = isolateError.length > 1 ? isolateError.last : null;
          _reportError(
            err?.toString(),
            st == null ? null : StackTrace.fromString(st.toString()),
            talker,
          );
        }).sendPort,
      );
    }
  }

  void _reportError(dynamic error, StackTrace? stackTrace, Talker talker) {
    talker.error('Unhandled Exception', error, stackTrace);
  }
}
