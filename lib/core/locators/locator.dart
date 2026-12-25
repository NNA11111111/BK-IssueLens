import 'package:auto_route/auto_route.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../modules/auth/cubits/auth_cubit.dart';
import '../../modules/auth/repositories/auth_repository.dart';
import '../../modules/auth/repositories/token_repository.dart';
import '../../modules/profile/repositories/user_repository.dart';
import '../../modules/room/repositories/room_repository.dart';
import '../../modules/technician/cubit/jobs_cubit.dart';
import '../../modules/ticket/repositories/ticket_repository.dart';
import '../../modules/splash/cubit/splash_cubit.dart';
import '../services/api_service/api_client.dart';
import '../services/camera/camera_cubit.dart';
import '../services/notification/notification_service.dart';
import '../services/photo/photo_service.dart';
import '../services/switch_theme/switch_theme_cubit.dart';

import '../app/app_router.dart';
import '../language/lang_cubit.dart';
import 'di/getit_utils.dart';

final router = getIt<AppRouter>();

final autoRouteObserver = getIt<AutoRouteObserver>();

final authRepository = getIt<AuthRepository>();
final tokenRepository = getIt<TokenRepository>();
final userRepository = getIt<UserRepository>();
final roomRepository = getIt<RoomRepository>();
final ticketRepository = getIt<TicketRepository>();

final themeCubit = getIt<SwitchThemeCubit>();
final langCubit = getIt<LangCubit>();
final splashCubit = getIt<SplashCubit>();
final authCubit = getIt<AuthCubit>();
final cameraCubit = getIt<CameraCubit>();
final jobsCubit = getIt<JobsCubit>();

final talker = getIt<Talker>();

final apiClient = getIt<ApiClient>();
final photoService = getIt<PhotoService>();
final notificationService = getIt<NotificationService>();
