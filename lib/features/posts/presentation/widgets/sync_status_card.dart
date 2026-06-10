import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posts_offline/core/sync/sync_providers.dart';
import 'package:posts_offline/core/sync/sync_status.dart';

class SyncStatusCard extends ConsumerWidget {
  const SyncStatusCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Split sync status and timestamp watches to avoid coupling this card to posts data.
    final syncStatus = ref.watch(syncStatusProvider);
    final lastSyncTime = ref.watch(lastSyncProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Card(
        elevation: 0,
        color: colorScheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                _statusIcon(syncStatus),
                color: _statusColor(colorScheme, syncStatus),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status: ${_statusLabel(syncStatus)}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Last sync: ${_formatLastSync(lastSyncTime)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _statusIcon(SyncStatus status) {
    return switch (status) {
      SyncStatus.syncing => Icons.sync,
      SyncStatus.synced => Icons.check_circle_outline,
      SyncStatus.offline => Icons.cloud_off_outlined,
      SyncStatus.failed => Icons.error_outline,
    };
  }

  Color _statusColor(ColorScheme colorScheme, SyncStatus status) {
    return switch (status) {
      SyncStatus.syncing => colorScheme.primary,
      SyncStatus.synced => colorScheme.tertiary,
      SyncStatus.offline => colorScheme.outline,
      SyncStatus.failed => colorScheme.error,
    };
  }

  String _statusLabel(SyncStatus status) {
    return switch (status) {
      SyncStatus.syncing => 'Syncing',
      SyncStatus.synced => 'Synced',
      SyncStatus.offline => 'Offline',
      SyncStatus.failed => 'Failed',
    };
  }

  String _formatLastSync(DateTime? time) {
    if (time == null) {
      return 'Never';
    }

    final localTime = time.toLocal();
    final date =
        '${localTime.year}-${_twoDigits(localTime.month)}-${_twoDigits(localTime.day)}';
    final clock =
        '${_twoDigits(localTime.hour)}:${_twoDigits(localTime.minute)}';

    return '$date $clock';
  }

  String _twoDigits(int value) {
    return value.toString().padLeft(2, '0');
  }
}
