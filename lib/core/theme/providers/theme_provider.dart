import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posts_offline/core/theme/data/datasources/theme_local_data_source.dart';
import 'package:posts_offline/core/theme/data/repositories/theme_repository.dart';
import 'package:posts_offline/core/theme/providers/theme_state.dart';

final themeLocalDataSourceProvider = Provider<ThemeLocalDataSource>((ref) {
  return HiveThemeLocalDataSource();
});

final themeRepositoryProvider = Provider<ThemeRepository>((ref) {
  return ThemeRepositoryImpl(ref.watch(themeLocalDataSourceProvider));
});

final themeProvider = NotifierProvider<ThemeNotifier, ThemeState>(
  ThemeNotifier.new,
);

class ThemeNotifier extends Notifier<ThemeState> {
  late final ThemeRepository _themeRepository;

  @override
  ThemeState build() {
    _themeRepository = ref.read(themeRepositoryProvider);

    return ThemeState(
      themeMode: _themeRepository.getThemeMode(),
      colorSeed: _themeRepository.getColorSeed(),
      fontStyle: _themeRepository.getFontStyle(),
    );
  }

  Future<void> toggleTheme() async {
    final nextThemeMode = state.isDarkMode ? ThemeMode.light : ThemeMode.dark;
    final nextState = state.copyWith(themeMode: nextThemeMode);

    state = nextState;
    await _themeRepository.saveThemeMode(nextThemeMode);
  }

  Future<void> setColorSeed(AppColorSeed colorSeed) async {
    if (state.colorSeed == colorSeed) {
      return;
    }

    state = state.copyWith(colorSeed: colorSeed);
    await _themeRepository.saveColorSeed(colorSeed);
  }

  Future<void> setFontStyle(AppFontStyle fontStyle) async {
    if (state.fontStyle == fontStyle) {
      return;
    }

    state = state.copyWith(fontStyle: fontStyle);
    await _themeRepository.saveFontStyle(fontStyle);
  }
}
