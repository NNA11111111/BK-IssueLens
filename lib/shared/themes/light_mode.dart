import 'package:flutter/material.dart';

import '../../common/generated/colors.gen.dart';
import '../../common/generated/fonts.gen.dart';

ThemeData lightMode = ThemeData(
  useMaterial3: true,
  fontFamily: FontFamily.beVietnamPro,
  brightness: Brightness.light,

  // ColorScheme cho Light Mode
  colorScheme: ColorScheme.light(
    // === Primary Colors ===
    primary: ColorName.primary, // #0A62A8 - Màu chính
    onPrimary: ColorName.onPrimary, // #FFFFFF - Chữ trên primary
    primaryContainer: ColorName.primary300Light, // #E1EEF9 - Container primary
    // === Secondary Colors ===
    secondary: ColorName.secondary, // #FFC72C - Màu thứ cấp
    onSecondary: ColorName.ink, // #10263B - Chữ trên secondary
    secondaryContainer: ColorName.basicLight,
    tertiaryContainer: ColorName.basicDark,
    // === Background & Surface ===
    surface: ColorName.surfaceLight, // #FFFFFF - Card/Panel
    onSurface: ColorName.textBodyLight, // #10263B - Chữ trên surface
    surfaceContainerHighest:
        ColorName.surfaceMutedLight, // #F1F6FB - Surface muted
    // === Background ===
    // Dùng surface vì Material 3 không có background trong ColorScheme
    // Nếu cần background riêng, set trong scaffoldBackgroundColor

    // === Error ===
    error: ColorName.error, // #C21F1A
    onError: ColorName.onPrimary, // #FFFFFF
    // === Outline (Border/Divider) ===
    outline: ColorName.borderLight, // #CFDCE8
    outlineVariant: ColorName.neutral, // #CFDCE8
  ),

  // Màu nền scaffold
  scaffoldBackgroundColor: ColorName.backgroundLight, // #F1F6FB
  // Màu divider
  dividerColor: ColorName.borderLight,

  // TextTheme - dùng màu từ colors.xml
  textTheme: ThemeData.light().textTheme.apply(
    fontFamily: FontFamily.beVietnamPro,
    bodyColor: ColorName.textBodyLight, // #10263B - Body text
    displayColor: ColorName.inkLight, // #10263B - Tiêu đề
  ),

  // AppBar Theme
  appBarTheme: const AppBarTheme(
    backgroundColor: ColorName.surfaceLight,
    foregroundColor: ColorName.inkLight,
    elevation: 0,
  ),

  // Card Theme
  cardTheme: CardThemeData(
    color: ColorName.surfaceLight,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: ColorName.borderLight, width: 1),
    ),
  ),

  // Chip Theme
  chipTheme: ChipThemeData(
    backgroundColor: ColorName.chipBgLight,
    selectedColor: ColorName.chipSelectedBgLight,
    labelStyle: const TextStyle(color: ColorName.textBodyLight),
    secondaryLabelStyle: const TextStyle(
      color: ColorName.chipSelectedTextLight,
    ),
    side: const BorderSide(color: ColorName.borderLight),
  ),
);
