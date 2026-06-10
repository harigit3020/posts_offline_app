import 'package:flutter/material.dart';
import 'package:posts_offline/core/theme/providers/theme_state.dart';

abstract final class AppTheme {
  static ThemeData lightTheme(ThemeState themeState) {
    return _themeData(
      themeState: themeState,
      brightness: Brightness.light,
    );
  }

  static ThemeData darkTheme(ThemeState themeState) {
    return _themeData(
      themeState: themeState,
      brightness: Brightness.dark,
    );
  }

  static ThemeData _themeData({
    required ThemeState themeState,
    required Brightness brightness,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: themeState.colorSeed.color,
      brightness: brightness,
    );

    return ThemeData(
      colorScheme: colorScheme,
      fontFamily: themeState.fontStyle.fontFamily,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      useMaterial3: true,
    );
  }
}
