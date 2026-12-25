import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  AppConstants._();
  static const nameApp = 'BK-IssueLens';

  static String get linkHost =>
      dotenv.env['LINK_HOST'] ?? 'bk-issuelens.example';
  static final String baseUrlFunction = dotenv.env['API_URL_FUNCTION'] ?? '';

  static bool get isDemo => demoTechPassword.isNotEmpty;
  static String get demoTechEmail => dotenv.env['DEMO_TECH_EMAIL'] ?? '';
  static String get demoTechPassword => dotenv.env['DEMO_TECH_PASSWORD'] ?? '';

  static const String androidPackageName = "com.fau.skinsoft";
  static const String iosPackageName = "com.fau.skinsoft";
  static const String appStoreId = '6754014248';
  static const titleHome = 'Home';
  static const titleProfile = 'Profile';
}
