import 'dart:async';
import 'dart:developer' as developer;

import 'package:posts_offline/core/network/api_exception.dart';
import 'package:posts_offline/core/network/network_info.dart';
import 'package:posts_offline/core/storage/sync_metadata_data_source.dart';
import 'package:posts_offline/core/sync/sync_status.dart';
import 'package:posts_offline/features/posts/data/datasources/posts_local_data_source.dart';
import 'package:posts_offline/features/posts/data/datasources/posts_remote_data_source.dart';
import 'package:posts_offline/features/posts/domain/entities/post.dart';

class SyncService {
  SyncService({
    required NetworkInfo networkInfo,
    required PostsRemoteDataSource remoteDataSource,
    required PostsLocalDataSource localDataSource,
    required SyncMetadataDataSource metadataDataSource,
    required void Function(SyncStatus status) onStatusChanged,
    required void Function(DateTime? time) onLastSyncChanged,
    required void Function(List<Post> posts) onPostsSynced,
  })  : _networkInfo = networkInfo,
        _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _metadataDataSource = metadataDataSource,
        _onStatusChanged = onStatusChanged,
        _onLastSyncChanged = onLastSyncChanged,
        _onPostsSynced = onPostsSynced;

  final NetworkInfo _networkInfo;
  final PostsRemoteDataSource _remoteDataSource;
  final PostsLocalDataSource _localDataSource;
  final SyncMetadataDataSource _metadataDataSource;
  final void Function(SyncStatus status) _onStatusChanged;
  final void Function(DateTime? time) _onLastSyncChanged;
  final void Function(List<Post> posts) _onPostsSynced;

  StreamSubscription<bool>? _connectivitySubscription;
  bool _isSyncing = false;
  bool _wasOnline = false;

  Future<void> start() async {
    if (_connectivitySubscription != null) {
      return;
    }

    try {
      _wasOnline = await _networkInfo.isConnected;
      await _metadataDataSource.saveIsOnline(_wasOnline);
      _onStatusChanged(_wasOnline ? SyncStatus.synced : SyncStatus.offline);
      _onLastSyncChanged(_metadataDataSource.getLastSyncTime());

      _connectivitySubscription = _networkInfo.onConnectivityChanged
          .distinct()
          .listen(_handleConnectivityChange, onError: _handleStreamError);
    } catch (exception, stackTrace) {
      developer.log(
        'Failed to start sync service.',
        error: exception,
        stackTrace: stackTrace,
        name: 'SyncService',
      );
      _onStatusChanged(SyncStatus.failed);
    }
  }

  Future<void> stop() async {
    await _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
  }

  Future<void> synchronize() async {
    if (_isSyncing) {
      developer.log(
        'Sync skipped because another sync is already running.',
        name: 'SyncService',
      );
      return;
    }

    _isSyncing = true;
    _onStatusChanged(SyncStatus.syncing);

    try {
      final isOnline = await _networkInfo.isConnected;

      if (!isOnline) {
        await _metadataDataSource.saveIsOnline(false);
        _onStatusChanged(SyncStatus.offline);
        throw const NoInternetException('Cannot sync while offline.');
      }

      final posts = await _remoteDataSource.fetchPosts();
      await _localDataSource.savePosts(posts);

      final syncedAt = DateTime.now();
      await _metadataDataSource.saveLastSyncTime(syncedAt);
      await _metadataDataSource.saveIsOnline(true);

      _onPostsSynced(posts);
      _onLastSyncChanged(syncedAt);
      _onStatusChanged(SyncStatus.synced);

      developer.log(
        'Posts synchronized successfully at ${syncedAt.toIso8601String()}.',
        name: 'SyncService',
      );
    } on ApiException catch (exception, stackTrace) {
      developer.log(
        exception.message,
        error: exception,
        stackTrace: stackTrace,
        name: 'SyncService',
      );
      _onStatusChanged(exception is NoInternetException
          ? SyncStatus.offline
          : SyncStatus.failed);
    } catch (exception, stackTrace) {
      developer.log(
        'Unexpected error during synchronization.',
        error: exception,
        stackTrace: stackTrace,
        name: 'SyncService',
      );
      _onStatusChanged(SyncStatus.failed);
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _handleConnectivityChange(bool isOnline) async {
    try {
      await _metadataDataSource.saveIsOnline(isOnline);

      if (!isOnline) {
        _wasOnline = false;
        _onStatusChanged(SyncStatus.offline);
        return;
      }

      final reconnected = !_wasOnline;
      _wasOnline = true;

      if (reconnected) {
        await synchronize();
      }
    } catch (exception, stackTrace) {
      developer.log(
        'Failed to handle connectivity change.',
        error: exception,
        stackTrace: stackTrace,
        name: 'SyncService',
      );
      _onStatusChanged(SyncStatus.failed);
    }
  }

  void _handleStreamError(Object error, StackTrace stackTrace) {
    developer.log(
      'Connectivity stream failed.',
      error: error,
      stackTrace: stackTrace,
      name: 'SyncService',
    );
    _onStatusChanged(SyncStatus.failed);
  }
}
