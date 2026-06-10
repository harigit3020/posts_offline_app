import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posts_offline/core/theme/providers/theme_provider.dart';
import 'package:posts_offline/core/theme/providers/theme_state.dart';
import 'package:posts_offline/features/posts/presentation/providers/posts_provider.dart';
import 'package:posts_offline/features/posts/presentation/widgets/network_status_banner.dart';
import 'package:posts_offline/features/posts/presentation/widgets/post_list_item.dart';
import 'package:posts_offline/features/posts/presentation/widgets/sync_status_card.dart';

class PostsPage extends ConsumerWidget {
  const PostsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsState = ref.watch(postsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
        actions: const [_ThemeToggleButton(), _ThemeSettingsButton()],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(postsProvider.notifier).refreshPosts(),
        child: postsState.when(
          loading: () => const _LoadingPostsView(),
          error: (error, stackTrace) => _PostsErrorView(error: error),
          data: (posts) {
            if (posts.isEmpty) {
              return const _EmptyPostsView();
            }

            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 16),
              itemCount: posts.length + 2,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return const NetworkStatusBanner();
                }

                if (index == 1) {
                  return const SyncStatusCard();
                }

                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: PostListItem(post: posts[index - 2]),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _ThemeSettingsButton extends StatelessWidget {
  const _ThemeSettingsButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Theme settings',
      icon: const Icon(Icons.palette_outlined),
      onPressed: () {
        showDialog<void>(
          context: context,
          builder: (context) => const _ThemeSettingsDialog(),
        );
      },
    );
  }
}

class _ThemeSettingsDialog extends ConsumerWidget {
  const _ThemeSettingsDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedColorSeed = ref.watch(
      themeProvider.select((themeState) => themeState.colorSeed),
    );
    final selectedFontStyle = ref.watch(
      themeProvider.select((themeState) => themeState.fontStyle),
    );

    return AlertDialog(
      title: const Text('Theme'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Color', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final colorSeed in AppColorSeed.values)
                ChoiceChip(
                  label: Text(colorSeed.name),
                  selected: selectedColorSeed == colorSeed,
                  avatar: CircleAvatar(backgroundColor: colorSeed.color),
                  onSelected: (_) {
                    ref.read(themeProvider.notifier).setColorSeed(colorSeed);
                  },
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Font', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          DropdownButtonFormField<AppFontStyle>(
            value: selectedFontStyle,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: [
              for (final fontStyle in AppFontStyle.values)
                DropdownMenuItem(
                  value: fontStyle,
                  child: Text(fontStyle.label),
                ),
            ],
            onChanged: (fontStyle) {
              if (fontStyle == null) {
                return;
              }

              ref.read(themeProvider.notifier).setFontStyle(fontStyle);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class _ThemeToggleButton extends ConsumerWidget {
  const _ThemeToggleButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(
      themeProvider.select((themeState) => themeState.isDarkMode),
    );

    return IconButton(
      tooltip: isDarkMode ? 'Switch to light mode' : 'Switch to dark mode',
      icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
      onPressed: () => ref.read(themeProvider.notifier).toggleTheme(),
    );
  }
}

class _LoadingPostsView extends StatelessWidget {
  const _LoadingPostsView();

  @override
  Widget build(BuildContext context) {
    return const CustomScrollView(
      physics: AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: NetworkStatusBanner()),
        SliverToBoxAdapter(child: SyncStatusCard()),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
    );
  }
}

class _PostsErrorView extends ConsumerWidget {
  const _PostsErrorView({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        const SliverToBoxAdapter(child: NetworkStatusBanner()),
        const SliverToBoxAdapter(child: SyncStatusCard()),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: colorScheme.error, size: 40),
                const SizedBox(height: 12),
                Text(
                  'Unable to load posts',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () {
                    ref.read(postsProvider.notifier).loadPosts();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyPostsView extends StatelessWidget {
  const _EmptyPostsView();

  @override
  Widget build(BuildContext context) {
    return const CustomScrollView(
      physics: AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: NetworkStatusBanner()),
        SliverToBoxAdapter(child: SyncStatusCard()),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: Text('No posts found.')),
        ),
      ],
    );
  }
}
