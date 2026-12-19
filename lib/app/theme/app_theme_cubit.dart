import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Owns the app-wide theme preference and restores it on the next launch.
class AppThemeCubit extends Cubit<ThemeMode> {
  AppThemeCubit(this._preferences) : super(_readMode(_preferences));

  static const _storageKey = 'woolet.theme_mode';
  final SharedPreferences _preferences;

  /// Use from a light/dark toggle. Pass the rendered brightness so the toggle
  /// also works when the user is currently following the system appearance.
  void toggle(Brightness brightness) {
    setMode(brightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark);
  }

  /// Use from settings when the user picks Light, Dark, or System.
  void setMode(ThemeMode mode) {
    if (mode == state) return;
    emit(mode);
    unawaited(_preferences.setString(_storageKey, mode.name));
  }

  static ThemeMode _readMode(SharedPreferences preferences) =>
      switch (preferences.getString(_storageKey)) {
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => ThemeMode.light,
      };
}
