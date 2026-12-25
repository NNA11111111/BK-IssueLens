import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';

import '../../../data/local/shared_prefs/storage.dart';

part 'switch_theme_state.dart';
part 'switch_theme_cubit.freezed.dart';

@singleton
class SwitchThemeCubit extends Cubit<SwitchThemeState> {
  SwitchThemeCubit()
    : super(
        Storage.themeMode == 0
            ? const SwitchThemeState(themeMode: ThemeMode.dark)
            : const SwitchThemeState(themeMode: ThemeMode.light),
      );

  void toggleTheme() {
    if (state.themeMode == ThemeMode.light) {
      Storage.setThemeMode(0);
      emit(state.copyWith(themeMode: ThemeMode.dark));
    } else {
      Storage.setThemeMode(1);
      emit(state.copyWith(themeMode: ThemeMode.light));
    }
  }

  void setThemeMode(ThemeMode mode) {
    Storage.setThemeMode(mode == ThemeMode.light ? 1 : 0);
    emit(state.copyWith(themeMode: mode));
  }
}
