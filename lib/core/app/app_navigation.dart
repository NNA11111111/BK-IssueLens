import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

import 'app_router.dart';

extension AppNavigation on BuildContext {
  void goHome() => router.root.popUntilRouteWithName(MainRoute.name);

  void goToRoom(String code) => router.root.pushAndPopUntil(
    RoomRoute(code: code),
    predicate: (route) => route.settings.name == MainRoute.name,
  );
}
