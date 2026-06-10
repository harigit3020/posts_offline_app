import 'package:flutter/material.dart';
import 'package:posts_offline/core/theme/data/datasources/theme_local_data_source.dart';

abstract interface class ThemeRepository {
  ThemeMode getThemeMode();

  Future<void> saveThemeMode(ThemeMode themeMode);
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
}
