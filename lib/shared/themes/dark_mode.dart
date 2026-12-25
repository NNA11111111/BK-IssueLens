import 'package:flutter/material.dart';

import '../../common/generated/colors.gen.dart';
import '../../common/generated/fonts.gen.dart';

ThemeData darkMode = ThemeData(
  useMaterial3: true,
  fontFamily: FontFamily.beVietnamPro,
  brightness: Brightness.dark,

  colorScheme: ColorScheme.dark(
    primary: ColorName.primary,
    onPrimary: ColorName.onPrimary,
    primaryContainer: ColorName.primary300Dark,
    secondary: ColorName.secondary,
    onSecondary: ColorName.ink,
    secondaryContainer: ColorName.basicDark,
    tertiaryContainer: ColorName.basicLight,

    surface: ColorName.surfaceDark,
    onSurface: ColorName.textBodyDark,
    surfaceContainerHighest: ColorName.surfaceMutedDark,

    error: ColorName.error,
    onError: ColorName.onPrimary,
    outline: ColorName.borderDark,
    outlineVariant: ColorName.borderDark,
  ),

  scaffoldBackgroundColor: ColorName.backgroundDark,
  dividerColor: ColorName.borderDark,

  textTheme: ThemeData.dark().textTheme.apply(
    fontFamily: FontFamily.beVietnamPro,
    bodyColor: ColorName.textBodyDark,
    displayColor: ColorName.inkDark,
  ),

  appBarTheme: const AppBarTheme(
    backgroundColor: ColorName.surfaceDark,
    foregroundColor: ColorName.inkDark,
    elevation: 0,
  ),

  cardTheme: CardThemeData(
    color: ColorName.surfaceDark,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: ColorName.borderDark, width: 1),
    ),
  ),

  chipTheme: ChipThemeData(
    backgroundColor: ColorName.chipBgDark,
    selectedColor: ColorName.chipSelectedBgDark,
    labelStyle: const TextStyle(color: ColorName.textBodyDark),
    secondaryLabelStyle: const TextStyle(color: ColorName.chipSelectedTextDark),
    side: const BorderSide(color: ColorName.borderDark),
  ),
);
