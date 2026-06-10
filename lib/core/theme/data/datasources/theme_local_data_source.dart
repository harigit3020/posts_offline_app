import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:posts_offline/core/storage/hive_services.dart';
import 'package:posts_offline/core/theme/providers/theme_state.dart';

abstract interface class ThemeLocalDataSource {
  ThemeMode getThemeMode();

  Future<void> saveThemeMode(ThemeMode themeMode);

  AppColorSeed getColorSeed();

  Future<void> saveColorSeed(AppColorSeed colorSeed);

  AppFontStyle getFontStyle();

  Future<void> saveFontStyle(AppFontStyle fontStyle);
}

class HiveThemeLocalDataSource implements ThemeLocalDataSource {
  static const String _themeModeKey = 'themeMode';
  static const String _colorSeedKey = 'colorSeed';
  static const String _fontStyleKey = 'fontStyle';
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

  @override
  AppColorSeed getColorSeed() {
    final savedColorSeed = _themeBox.get(
      _colorSeedKey,
      defaultValue: AppColorSeed.indigo.name,
    );

    return AppColorSeed.values.firstWhere(
      (colorSeed) => colorSeed.name == savedColorSeed,
      orElse: () => AppColorSeed.indigo,
    );
  }

  @override
  Future<void> saveColorSeed(AppColorSeed colorSeed) {
    return _themeBox.put(_colorSeedKey, colorSeed.name);
  }

  @override
  AppFontStyle getFontStyle() {
    final savedFontStyle = _themeBox.get(
      _fontStyleKey,
      defaultValue: AppFontStyle.defaultFont.name,
    );

    return AppFontStyle.values.firstWhere(
      (fontStyle) => fontStyle.name == savedFontStyle,
      orElse: () => AppFontStyle.defaultFont,
    );
  }

  @override
  Future<void> saveFontStyle(AppFontStyle fontStyle) {
    return _themeBox.put(_fontStyleKey, fontStyle.name);
  }
}
