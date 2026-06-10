import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:posts_offline/core/storage/hive_services.dart';

abstract interface class ThemeLocalDataSource {
  ThemeMode getThemeMode();

  Future<void> saveThemeMode(ThemeMode themeMode);
}

class HiveThemeLocalDataSource implements ThemeLocalDataSource {
  static const String _themeModeKey = 'themeMode';
  static const String _lightThemeValue = 'light';
  static const String _darkThemeValue = 'dark';

  Box<dynamic> get _themeBox => HiveService.themeBox;

  @override
  ThemeMode getThemeMode() {
    final savedThemeMode = _themeBox.get(
      _themeModeKey,
      defaultValue: _lightThemeValue,
    );

    return savedThemeMode == _darkThemeValue ? ThemeMode.dark : ThemeMode.light;
  }

  @override
  Future<void> saveThemeMode(ThemeMode themeMode) {
    final value = switch (themeMode) {
      ThemeMode.dark => _darkThemeValue,
      ThemeMode.light || ThemeMode.system => _lightThemeValue,
    };

    return _themeBox.put(_themeModeKey, value);
  }
}
