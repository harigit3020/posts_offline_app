import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posts_offline/core/storage/sync_metadata_data_source.dart';
import 'package:posts_offline/core/sync/sync_service.dart';
import 'package:posts_offline/core/sync/sync_status.dart';
import 'package:posts_offline/features/posts/presentation/providers/posts_provider.dart';

enum ConnectivityStatus {
  online,
  offline,
}

final syncMetadataDataSourceProvider = Provider<SyncMetadataDataSource>((ref) {
  return HiveSyncMetadataDataSource();
});

final connectivityStatusProvider =
    StreamProvider<ConnectivityStatus>((ref) async* {
  final networkInfo = ref.watch(networkInfoProvider);
  final isConnected = await networkInfo.isConnected;

  yield isConnected ? ConnectivityStatus.online : ConnectivityStatus.offline;

  yield* networkInfo.onConnectivityChanged.map(
    (isOnline) =>
        isOnline ? ConnectivityStatus.online : ConnectivityStatus.offline,
  );
});

final syncStatusProvider = NotifierProvider<SyncStatusNotifier, SyncStatus>(
  SyncStatusNotifier.new,
);

class SyncStatusNotifier extends Notifier<SyncStatus> {
  @override
  SyncStatus build() {
    return SyncStatus.offline;
  }

  void setStatus(SyncStatus status) {
    state = status;
  }
}

final lastSyncProvider = NotifierProvider<LastSyncNotifier, DateTime?>(
  LastSyncNotifier.new,
);

class LastSyncNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() {
    return ref.read(syncMetadataDataSourceProvider).getLastSyncTime();
  }

  void setLastSyncTime(DateTime? time) {
    state = time;
  }
}

final syncServiceProvider = Provider<SyncService>((ref) {
  final service = SyncService(
    networkInfo: ref.watch(networkInfoProvider),
    remoteDataSource: ref.watch(postsRemoteDataSourceProvider),
    localDataSource: ref.watch(postsLocalDataSourceProvider),
    metadataDataSource: ref.watch(syncMetadataDataSourceProvider),
    onStatusChanged: (status) {
      ref.read(syncStatusProvider.notifier).setStatus(status);
    },
    onLastSyncChanged: (time) {
      ref.read(lastSyncProvider.notifier).setLastSyncTime(time);
    },
    onPostsSynced: (posts) {
      ref.read(postsProvider.notifier).setSyncedPosts(posts);
    },
  );

  unawaited(service.start());
  ref.onDispose(() {
    unawaited(service.stop());
  });

  return service;
});
