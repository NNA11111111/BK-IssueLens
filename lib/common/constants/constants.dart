import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  AppConstants._();
  static const nameApp = 'BK-IssueLens';

  /// Tên miền trong tem QR ở cửa phòng và trong đường dẫn theo dõi phiếu.
  static const linkHost = 'bk-issuelens.example';
  static final String baseUrlFunction = dotenv.env['API_URL_FUNCTION'] ?? '';

  /// Chưa cấu hình API thì app chạy bằng dữ liệu mẫu trên máy.
  static bool get isDemo => baseUrlFunction.isEmpty;
  static String get demoTechEmail => dotenv.env['DEMO_TECH_EMAIL'] ?? '';
  static String get demoTechPassword => dotenv.env['DEMO_TECH_PASSWORD'] ?? '';

  static const String androidPackageName = "com.fau.skinsoft";
  static const String iosPackageName = "com.fau.skinsoft";
  static const String appStoreId = '6754014248';
  static const titleHome = 'Home';
  static const titleProfile = 'Profile';
}
