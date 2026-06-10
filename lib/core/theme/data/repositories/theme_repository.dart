import 'package:flutter/material.dart';
import 'package:posts_offline/core/theme/data/datasources/theme_local_data_source.dart';
import 'package:posts_offline/core/theme/providers/theme_state.dart';

abstract interface class ThemeRepository {
  ThemeMode getThemeMode();

  Future<void> saveThemeMode(ThemeMode themeMode);

  AppColorSeed getColorSeed();

  Future<void> saveColorSeed(AppColorSeed colorSeed);

  AppFontStyle getFontStyle();

  Future<void> saveFontStyle(AppFontStyle fontStyle);
}

class ThemeRepositoryImpl implements ThemeRepository {
  const ThemeRepositoryImpl(this._localDataSource);

  final ThemeLocalDataSource _localDataSource;

  @override
  ThemeMode getThemeMode() => _localDataSource.getThemeMode();

  @override
  Future<void> saveThemeMode(ThemeMode themeMode) {
    return _localDataSource.saveThemeMode(themeMode);
  }

  @override
  AppColorSeed getColorSeed() => _localDataSource.getColorSeed();

  @override
  Future<void> saveColorSeed(AppColorSeed colorSeed) {
    return _localDataSource.saveColorSeed(colorSeed);
  }

  @override
  AppFontStyle getFontStyle() => _localDataSource.getFontStyle();

  @override
  Future<void> saveFontStyle(AppFontStyle fontStyle) {
    return _localDataSource.saveFontStyle(fontStyle);
  }
}
