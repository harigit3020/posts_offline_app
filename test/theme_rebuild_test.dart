import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posts_offline/core/theme/providers/theme_provider.dart';
import 'package:posts_offline/core/theme/providers/theme_state.dart';

void main() {
  testWidgets('theme switch rebuilds only theme-dependent widgets', (
    tester,
  ) async {
    final themeModeBuilds = _BuildCounter();
    final colorBuilds = _BuildCounter();
    final fontBuilds = _BuildCounter();
    final isolatedBuilds = _BuildCounter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themeProvider.overrideWith(_TestThemeNotifier.new),
        ],
        child: _ThemeRebuildTestApp(
          themeModeBuilds: themeModeBuilds,
          colorBuilds: colorBuilds,
          fontBuilds: fontBuilds,
          isolatedBuilds: isolatedBuilds,
        ),
      ),
    );

    expect(themeModeBuilds.count, 1);
    expect(colorBuilds.count, 1);
    expect(fontBuilds.count, 1);
    expect(isolatedBuilds.count, 1);

    await tester.tap(find.byKey(_ThemeRebuildTestApp.toggleButtonKey));
    await tester.pump();

    expect(themeModeBuilds.count, 2);
    expect(colorBuilds.count, 1);
    expect(fontBuilds.count, 1);
    expect(isolatedBuilds.count, 1);

    await tester.tap(find.byKey(_ThemeRebuildTestApp.colorButtonKey));
    await tester.pump();

    expect(themeModeBuilds.count, 2);
    expect(colorBuilds.count, 2);
    expect(fontBuilds.count, 1);
    expect(isolatedBuilds.count, 1);

    await tester.tap(find.byKey(_ThemeRebuildTestApp.fontButtonKey));
    await tester.pump();

    expect(themeModeBuilds.count, 2);
    expect(colorBuilds.count, 2);
    expect(fontBuilds.count, 2);
    expect(isolatedBuilds.count, 1);
  });
}

class _TestThemeNotifier extends ThemeNotifier {
  @override
  ThemeState build() {
    return const ThemeState(
      themeMode: ThemeMode.light,
      colorSeed: AppColorSeed.indigo,
      fontStyle: AppFontStyle.defaultFont,
    );
  }

  @override
  Future<void> toggleTheme() async {
    state = state.copyWith(
      themeMode: state.isDarkMode ? ThemeMode.light : ThemeMode.dark,
    );
  }

  @override
  Future<void> setColorSeed(AppColorSeed colorSeed) async {
    state = state.copyWith(colorSeed: colorSeed);
  }

  @override
  Future<void> setFontStyle(AppFontStyle fontStyle) async {
    state = state.copyWith(fontStyle: fontStyle);
  }
}

class _ThemeRebuildTestApp extends ConsumerWidget {
  const _ThemeRebuildTestApp({
    required this.themeModeBuilds,
    required this.colorBuilds,
    required this.fontBuilds,
    required this.isolatedBuilds,
  });

  static const toggleButtonKey = Key('theme_toggle_button');
  static const colorButtonKey = Key('theme_color_button');
  static const fontButtonKey = Key('theme_font_button');

  final _BuildCounter themeModeBuilds;
  final _BuildCounter colorBuilds;
  final _BuildCounter fontBuilds;
  final _BuildCounter isolatedBuilds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            _ThemeModeProbe(counter: themeModeBuilds),
            _ThemeColorProbe(counter: colorBuilds),
            _ThemeFontProbe(counter: fontBuilds),
            _ProviderIsolatedProbe(counter: isolatedBuilds),
            IconButton(
              key: toggleButtonKey,
              onPressed: () {
                ref.read(themeProvider.notifier).toggleTheme();
              },
              icon: const Icon(Icons.dark_mode),
            ),
            IconButton(
              key: colorButtonKey,
              onPressed: () {
                ref.read(themeProvider.notifier).setColorSeed(AppColorSeed.teal);
              },
              icon: const Icon(Icons.palette),
            ),
            IconButton(
              key: fontButtonKey,
              onPressed: () {
                ref
                    .read(themeProvider.notifier)
                    .setFontStyle(AppFontStyle.monospace);
              },
              icon: const Icon(Icons.text_fields),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeModeProbe extends ConsumerWidget {
  const _ThemeModeProbe({required this.counter});

  final _BuildCounter counter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This widget selects only the theme mode, so it rebuilds when mode changes.
    final themeMode = ref.watch(
      themeProvider.select((themeState) => themeState.themeMode),
    );

    counter.increment();

    return Text(themeMode.name);
  }
}

class _ThemeColorProbe extends ConsumerWidget {
  const _ThemeColorProbe({required this.counter});

  final _BuildCounter counter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This widget selects only the color preference, so font/mode changes skip it.
    final colorSeed = ref.watch(
      themeProvider.select((themeState) => themeState.colorSeed),
    );

    counter.increment();

    return Text(colorSeed.name);
  }
}

class _ThemeFontProbe extends ConsumerWidget {
  const _ThemeFontProbe({required this.counter});

  final _BuildCounter counter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This widget selects only the font preference, so color/mode changes skip it.
    final fontStyle = ref.watch(
      themeProvider.select((themeState) => themeState.fontStyle),
    );

    counter.increment();

    return Text(fontStyle.label);
  }
}

class _ProviderIsolatedProbe extends ConsumerWidget {
  const _ProviderIsolatedProbe({required this.counter});

  final _BuildCounter counter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This widget does not watch themeProvider, proving unrelated provider
    // branches are not rebuilt by a theme state change.
    counter.increment();

    return const Text('isolated');
  }
}

class _BuildCounter {
  int count = 0;

  void increment() {
    count++;
  }
}
