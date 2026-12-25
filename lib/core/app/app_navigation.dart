import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

import 'app_router.dart';

/// Các bước chuyển trang dùng ở nhiều nơi.
extension AppNavigation on BuildContext {
  /// Về trang tìm phòng.
  void goHome() => router.root.popUntilRouteWithName(MainRoute.name);

  /// Mở trang phòng ngay trên trang tìm phòng, bỏ các trang ở giữa.
  void goToRoom(String code) => router.root.pushAndPopUntil(
    RoomRoute(code: code),
    predicate: (route) => route.settings.name == MainRoute.name,
  );
}
