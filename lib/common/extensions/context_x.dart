import 'package:flutter/material.dart';

class AppTextTheme {
  final TextTheme _textTheme;

  const AppTextTheme(this._textTheme);

  TextStyle get regular => _textTheme.bodyMedium ?? const TextStyle();

  TextStyle get small => _textTheme.bodySmall ?? const TextStyle();

  TextStyle get large => _textTheme.bodyLarge ?? const TextStyle();

  TextStyle get titleLarge => _textTheme.titleLarge ?? const TextStyle();

  TextStyle get titleMedium => _textTheme.titleMedium ?? const TextStyle();

  TextStyle get titleSmall => _textTheme.titleSmall ?? const TextStyle();

  TextStyle get headlineLarge => _textTheme.headlineLarge ?? const TextStyle();

  TextStyle get headlineMedium =>
      _textTheme.headlineMedium ?? const TextStyle();

  TextStyle get headlineSmall => _textTheme.headlineSmall ?? const TextStyle();

  TextStyle get labelLarge => _textTheme.labelLarge ?? const TextStyle();

  TextStyle get labelMedium => _textTheme.labelMedium ?? const TextStyle();

  TextStyle get labelSmall => _textTheme.labelSmall ?? const TextStyle();
}

extension BuildContextThemeExtension on BuildContext {
  AppTextTheme get textTheme => AppTextTheme(Theme.of(this).textTheme);

  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  ThemeData get theme => Theme.of(this);

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  bool get isLightMode => Theme.of(this).brightness == Brightness.light;

  Color get defaultTextColor => colorScheme.onSurface;

  Color get defaultBackgroundColor => colorScheme.surface;

  Color get primaryColor => colorScheme.primary;

  Color get secondaryColor => colorScheme.secondary;

  Size get screenSize => MediaQuery.of(this).size;

  double get screenWidth => screenSize.width;

  double get screenHeight => screenSize.height;

  EdgeInsets get safeAreaPadding => MediaQuery.of(this).padding;

  bool get isKeyboardVisible => MediaQuery.of(this).viewInsets.bottom > 0;
}
