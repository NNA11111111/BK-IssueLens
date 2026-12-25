import 'package:auto_route/auto_route.dart';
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

const techEmail = 'tech@example.test';
const techPassword = 'test-only';

/// Chuẩn bị một lần cho mỗi file test: DI, bộ nhớ giả và font thật để đo chữ.
Future<void> setUpTestApp() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('plugins.it_nomads.com/flutter_secure_storage'),
    (_) async => null,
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
    mergeWith: {
      'API_URL_FUNCTION': '',
      'DEMO_TECH_EMAIL': techEmail,
      'DEMO_TECH_PASSWORD': techPassword,
    },
  );
  await Storage.setup();
  await GetItUtils.setup();

  final font = FontLoader('BeVietnamPro');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    font.addFont(
      rootBundle.load('assets/fonts/BeVietnamPro/BeVietnamPro-$weight.ttf'),
    );
  }
  await font.load();
}

/// Kho phiếu riêng với dữ liệu mẫu, cho test không cần giao diện.
Future<TicketRepository> newTickets({bool online = true}) async {
  await Storage.setTickets(null);
  await Storage.setReportDraft(null);
  return TicketRepository()..isOnline = () async => online;
}

extension PumpApp on WidgetTester {
  /// Mở app thật (router, theme, DI) ngay tại [route].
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
    // Trang chào tự chuyển sang trang đầu sau 1 giây.
    await settle();
    await settle();
    expect(router.current.name, MainRoute.name);
    if (route is! MainRoute) {
      router.push(route);
      await settle();
    }
  }

  /// Không dùng pumpAndSettle vì vòng tròn chờ quay mãi.
  Future<void> settle() async {
    for (var i = 0; i < 12; i++) {
      await pump(const Duration(milliseconds: 100));
    }
  }

  /// Chạm vào [text]. Phần chưa cuộn tới có thể chưa được dựng nên cuộn dần
  /// xuống để tìm.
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

  /// Đóng app và chạy hết các Timer còn lại.
  Future<void> closeApp() async {
    await pumpWidget(const SizedBox());
    await pump(const Duration(seconds: 5));
  }
}
