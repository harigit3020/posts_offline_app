import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posts_offline/core/sync/sync_providers.dart';

class NetworkStatusBanner extends ConsumerWidget {
  const NetworkStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // This widget watches only connectivity so post list changes do not rebuild it.
    final connectivityState = ref.watch(connectivityStatusProvider);
    final status = connectivityState.valueOrNull;
    final isOnline = status == ConnectivityStatus.online;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isOnline
              ? colorScheme.primaryContainer
              : colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          _statusText(connectivityState, isOnline),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isOnline
                    ? colorScheme.onPrimaryContainer
                    : colorScheme.onErrorContainer,
                fontWeight: FontWeight.w600,
              ),
        ),
      ),
    );
  }

  String _statusText(
    AsyncValue<ConnectivityStatus> connectivityState,
    bool isOnline,
  ) {
    if (connectivityState.isLoading && connectivityState.valueOrNull == null) {
      return 'Checking connection...';
    }

    if (connectivityState.hasError) {
      return '🔴 Offline - Showing cached data';
    }

    return isOnline ? '🟢 Online' : '🔴 Offline - Showing cached data';
  }
}
