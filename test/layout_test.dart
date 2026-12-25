import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rvc_mobile_application/core/app/app_router.dart';
import 'package:rvc_mobile_application/core/locators/locator.dart';
import 'package:rvc_mobile_application/data/local/shared_prefs/storage.dart';
import 'package:rvc_mobile_application/modules/profile/models/user_model.dart';

import 'support/test_app.dart';

/// Mọi trang không cần camera phải vẽ được, không tràn khung, từ máy nhỏ cỡ
/// chữ lớn tới máy tính bảng. Tràn khung làm test báo lỗi.
void main() {
  setUpAll(() async {
    await setUpTestApp();
    await Storage.setUser(
      UserModel(userId: 'test', email: techEmail, displayName: 'Tổ Điện'),
    );
  });

  final pages = <String, PageRouteInfo>{
    'tìm phòng': const MainRoute(),
    'phòng có lỗi': RoomRoute(code: 'E201'),
    'phòng trống': RoomRoute(code: 'F207'),
    'phòng lạ': RoomRoute(code: 'X000'),
    'báo lỗi': ReportRoute(roomCode: 'E201'),
    'đã gửi': ReportSentRoute(code: 'E201-0145'),
    'theo dõi': TicketRoute(code: 'E201-0145'),
    'đã sửa xong': TicketRoute(code: 'B305-0098'),
    'phiếu lạ': TicketRoute(code: 'E201-9999'),
    'phiếu của tôi': const MyTicketsRoute(),
    'quyền riêng tư': const PrivacyRoute(),
    'đăng nhập': const TechnicianLoginRoute(),
    'việc của tổ': const JobsRoute(),
    'chi tiết việc': JobDetailRoute(code: 'B305-0144'),
    'đóng phiếu': CloseJobRoute(code: 'B305-0144'),
  };
  const screens = {
    'nhỏ, chữ lớn': (Size(320, 568), 1.3),
    'thường': (Size(390, 844), 1.0),
    'máy tính bảng': (Size(800, 1280), 1.0),
  };

  for (final MapEntry(key: screen, value: (size, scale)) in screens.entries) {
    for (final MapEntry(key: name, value: route) in pages.entries) {
      testWidgets('$name trên máy $screen', (t) async {
        await t.openApp(route, size: size, textScale: scale);
        expect(router.current.name, route.routeName);
        // Cuộn hết trang để phần dưới cũng được dựng.
        for (var i = 0; i < 6; i++) {
          await t.drag(
            find.byType(CustomScrollView).hitTestable().last,
            const Offset(0, -300),
          );
          await t.pump(const Duration(milliseconds: 100));
        }
        expect(t.takeException(), isNull);
        await t.closeApp();
      });
    }
  }
}
