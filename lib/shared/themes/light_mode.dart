import 'package:flutter/material.dart';

import '../../common/generated/colors.gen.dart';
import '../../common/generated/fonts.gen.dart';

ThemeData lightMode = ThemeData(
  useMaterial3: true,
  fontFamily: FontFamily.beVietnamPro,
  brightness: Brightness.light,

  colorScheme: ColorScheme.light(
    primary: ColorName.primary,
    onPrimary: ColorName.onPrimary,
    primaryContainer: ColorName.primary300Light,
    secondary: ColorName.secondary,
    onSecondary: ColorName.ink,
    secondaryContainer: ColorName.basicLight,
    tertiaryContainer: ColorName.basicDark,
    surface: ColorName.surfaceLight,
    onSurface: ColorName.textBodyLight,
    surfaceContainerHighest: ColorName.surfaceMutedLight,

    error: ColorName.error,
    onError: ColorName.onPrimary,
    outline: ColorName.borderLight,
    outlineVariant: ColorName.neutral,
  ),

  scaffoldBackgroundColor: ColorName.backgroundLight,
  dividerColor: ColorName.borderLight,

  textTheme: ThemeData.light().textTheme.apply(
    fontFamily: FontFamily.beVietnamPro,
    bodyColor: ColorName.textBodyLight,
    displayColor: ColorName.inkLight,
  ),

  appBarTheme: const AppBarTheme(
    backgroundColor: ColorName.surfaceLight,
    foregroundColor: ColorName.inkLight,
    elevation: 0,
  ),

  cardTheme: CardThemeData(
    color: ColorName.surfaceLight,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: ColorName.borderLight, width: 1),
    ),
  ),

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
