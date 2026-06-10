import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:posts_offline/core/theme/providers/theme_provider.dart';
import 'package:posts_offline/core/theme/providers/theme_state.dart';

void main() {
  testWidgets('theme switch rebuilds only theme-dependent widgets', (
    tester,
  ) async {
    final themeBuilds = _BuildCounter();
    final isolatedBuilds = _BuildCounter();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themeProvider.overrideWith(_TestThemeNotifier.new),
        ],
        child: _ThemeRebuildTestApp(
          themeBuilds: themeBuilds,
          isolatedBuilds: isolatedBuilds,
        ),
      ),
    );

    expect(themeBuilds.count, 1);
    expect(isolatedBuilds.count, 1);

    await tester.tap(find.byKey(_ThemeRebuildTestApp.toggleButtonKey));
    await tester.pump();

    expect(themeBuilds.count, 2);
    expect(isolatedBuilds.count, 1);
  });
}

class _TestThemeNotifier extends ThemeNotifier {
  @override
  ThemeState build() {
    return const ThemeState(themeMode: ThemeMode.light);
  }

  @override
  Future<void> toggleTheme() async {
    state = state.copyWith(
      themeMode: state.isDarkMode ? ThemeMode.light : ThemeMode.dark,
    );
  }
}

class _ThemeRebuildTestApp extends ConsumerWidget {
  const _ThemeRebuildTestApp({
    required this.themeBuilds,
    required this.isolatedBuilds,
  });

  static const toggleButtonKey = Key('theme_toggle_button');

  final _BuildCounter themeBuilds;
  final _BuildCounter isolatedBuilds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            _ThemeDependentProbe(counter: themeBuilds),
            _ProviderIsolatedProbe(counter: isolatedBuilds),
            IconButton(
              key: toggleButtonKey,
              onPressed: () {
                ref.read(themeProvider.notifier).toggleTheme();
              },
              icon: const Icon(Icons.dark_mode),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeDependentProbe extends ConsumerWidget {
  const _ThemeDependentProbe({required this.counter});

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
