import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../modules/home/page/home_page.dart';
import '../../modules/privacy/screen/privacy_screen.dart';
import '../../modules/profile/pages/profile_page.dart';
import '../../modules/report/screen/capture_screen.dart';
import '../../modules/report/screen/mask_screen.dart';
import '../../modules/report/screen/report_screen.dart';
import '../../modules/report/screen/report_sent_screen.dart';
import '../../modules/room/screen/room_screen.dart';
import '../../modules/scan/screen/scan_screen.dart';
import '../../modules/settings/screen/settings_screen.dart';

import '../../modules/splash/presentation/splash_screen.dart';
import '../../modules/main/screen/main_screen.dart';
import '../../modules/technician/screen/close_job_screen.dart';
import '../../modules/technician/screen/job_detail_screen.dart';
import '../../modules/technician/screen/jobs_screen.dart';
import '../../modules/technician/screen/technician_login_screen.dart';
import '../../modules/ticket/models/photo_draft.dart';
import '../../modules/ticket/screen/my_tickets_screen.dart';
import '../../modules/ticket/screen/ticket_screen.dart';

import 'route_path.dart';

part 'app_router.gr.dart';

@singleton
@AutoRouterConfig(
  replaceInRouteName: 'Screen|Page,Route',
) //HomePage -> HomeRoute
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    CustomRoute(
      page: SplashRoute.page,
      path: Routers.splashScreen,
      transitionsBuilder:
          TransitionsBuilders.fadeIn, // Sử dụng hiệu ứng fade-in
      duration: Duration(milliseconds: 500), // Thời gian chuyển cảnh
    ), // Màn hình splash đầu tiên

    AutoRoute(
      page: MainRoute.page,
      path: Routers.mainScreen,
      children: [
        AutoRoute(page: HomeRoute.page, path: Routers.homePage),
        AutoRoute(page: ProfileRoute.page, path: Routers.profilePage),
      ],
    ),

    AutoRoute(page: SettingsRoute.page, path: Routers.settingsScreen),

    // Người báo hỏng
    AutoRoute(page: ScanRoute.page, path: Routers.scanScreen),
    AutoRoute(page: RoomRoute.page, path: Routers.roomScreen),
    AutoRoute(page: ReportRoute.page, path: Routers.reportScreen),
    AutoRoute(page: CaptureRoute.page, path: Routers.captureScreen),
    AutoRoute(page: MaskRoute.page, path: Routers.maskScreen),
    AutoRoute(page: ReportSentRoute.page, path: Routers.reportSentScreen),
    AutoRoute(page: TicketRoute.page, path: Routers.ticketScreen),
    AutoRoute(page: MyTicketsRoute.page, path: Routers.myTicketsScreen),
    AutoRoute(page: PrivacyRoute.page, path: Routers.privacyScreen),

    // Kỹ thuật viên
    AutoRoute(
      page: TechnicianLoginRoute.page,
      path: Routers.technicianLoginScreen,
    ),
    AutoRoute(page: JobsRoute.page, path: Routers.jobsScreen),
    AutoRoute(page: JobDetailRoute.page, path: Routers.jobDetailScreen),
    AutoRoute(page: CloseJobRoute.page, path: Routers.closeJobScreen),
  ];
}
