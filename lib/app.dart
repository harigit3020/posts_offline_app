import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posts_offline/core/sync/sync_providers.dart';
import 'package:posts_offline/core/theme/app_theme.dart';
import 'package:posts_offline/core/theme/providers/theme_provider.dart';
import 'package:posts_offline/features/posts/presentation/pages/posts_page.dart';

class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(syncServiceProvider);

    final themeMode = ref.watch(
      themeProvider.select((themeState) => themeState.themeMode),
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: const PostsPage(),
    );
  }
}
