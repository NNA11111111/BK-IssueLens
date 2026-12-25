import 'package:auto_route/auto_route.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rvc_mobile_application/app.dart';
import 'package:rvc_mobile_application/core/app/app_router.dart';
import 'package:rvc_mobile_application/core/locators/di/getit_utils.dart';
import 'package:rvc_mobile_application/core/locators/locator.dart';
import 'package:rvc_mobile_application/data/local/shared_prefs/storage.dart';
import 'package:rvc_mobile_application/modules/ticket/repositories/ticket_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api.dart';

export 'fake_api.dart' show techEmail, techPassword;

final api = FakeApi();

Future<void> setUpTestApp() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  final secrets = <Object?, Object?>{};
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (call) async {
      final key = call.arguments['key'];
      return switch (call.method) {
        'read' => secrets[key],
        'write' => secrets[key] = call.arguments['value'],
        'delete' => secrets.remove(key),
        _ => null,
      };
    },
  );
  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/connectivity'),
    (_) async => ['wifi'],
  );
  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
    (_) async => null,
  );
  dotenv.testLoad(
    mergeWith: {'API_URL_FUNCTION': 'http://api.test'},
  );
  await Storage.setup();
  await GetItUtils.setup();
  getIt<Dio>(instanceName: 'baseDioClient').httpClientAdapter = api;

  final font = FontLoader('BeVietnamPro');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    font.addFont(
      rootBundle.load('assets/fonts/BeVietnamPro/BeVietnamPro-$weight.ttf'),
    );
  }
  await font.load();
}

Future<TicketRepository> newTickets() async {
  api.reset();
  await Storage.setMyTickets(null);
  await Storage.setReportDraft(null);
  return TicketRepository(apiClient, photoService);
}

extension PumpApp on WidgetTester {
  Future<void> openApp(
    PageRouteInfo route, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(() {
      view.reset();
      platformDispatcher.clearTextScaleFactorTestValue();
    });
    await pumpWidget(const App());
    if (router.current.name != SplashRoute.name) {
      router.replaceAll([const SplashRoute()]);
    }
    await settle();
    await settle();
    expect(router.current.name, MainRoute.name);
    if (route is! MainRoute) {
      router.push(route);
      await settle();
    }
  }

  Future<void> settle() async {
    for (var i = 0; i < 12; i++) {
      await pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapText(String text) async {
    final target = find.text(text).hitTestable();
    for (var i = 0; i < 10 && target.evaluate().isEmpty; i++) {
      await drag(
        find.byType(CustomScrollView).hitTestable().last,
        const Offset(0, -200),
      );
      await settle();
    }
    await tap(target.last);
    await settle();
  }

  Future<void> closeApp() async {
    await pumpWidget(const SizedBox());
    await pump(const Duration(seconds: 5));
  }
}
