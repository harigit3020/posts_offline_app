import 'package:flutter/material.dart';

enum AppColorSeed {
  indigo(Colors.indigo),
  teal(Colors.teal),
  rose(Colors.pink),
  amber(Colors.amber);

  const AppColorSeed(this.color);

  final Color color;
}

enum AppFontStyle {
  defaultFont(null, 'Default'),
  serif('serif', 'Serif'),
  monospace('monospace', 'Monospace');

  const AppFontStyle(this.fontFamily, this.label);

  final String? fontFamily;
  final String label;
}

class ThemeState {
  const ThemeState({
    required this.themeMode,
    required this.colorSeed,
    required this.fontStyle,
  });

  final ThemeMode themeMode;
  final AppColorSeed colorSeed;
  final AppFontStyle fontStyle;

  bool get isDarkMode => themeMode == ThemeMode.dark;

  ThemeState copyWith({
    ThemeMode? themeMode,
    AppColorSeed? colorSeed,
    AppFontStyle? fontStyle,
  }) {
    return ThemeState(
      themeMode: themeMode ?? this.themeMode,
      colorSeed: colorSeed ?? this.colorSeed,
      fontStyle: fontStyle ?? this.fontStyle,
    );
  }
}
