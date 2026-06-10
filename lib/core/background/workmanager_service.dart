import 'dart:developer' as developer;
import 'dart:io';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:posts_offline/core/network/dio_client.dart';
import 'package:posts_offline/core/network/network_info.dart';
import 'package:posts_offline/core/storage/hive_services.dart';
import 'package:posts_offline/core/storage/sync_metadata_data_source.dart';
import 'package:posts_offline/core/sync/sync_service.dart';
import 'package:posts_offline/core/sync/sync_status.dart';
import 'package:posts_offline/features/posts/data/datasources/posts_local_data_source.dart';
import 'package:posts_offline/features/posts/data/datasources/posts_remote_data_source.dart';
import 'package:posts_offline/features/posts/data/repositories/post_repository_impl.dart';
import 'package:posts_offline/features/posts/domain/entities/post.dart';
import 'package:workmanager/workmanager.dart';

class WorkmanagerService {
  WorkmanagerService._();

  static const String postsSyncTask = 'posts_sync';
  static const Duration syncFrequency = Duration(minutes: 15);

  static Future<void> initialize() async {
    if (!Platform.isAndroid && !Platform.isIOS) {
      developer.log(
        'Workmanager is only configured for Android and iOS.',
        name: 'WorkmanagerService',
      );
      return;
    }

    try {
      await Workmanager().initialize(callbackDispatcher);
      await registerPostsSyncTask();
    } catch (exception, stackTrace) {
      developer.log(
        'Failed to initialize Workmanager.',
        error: exception,
        stackTrace: stackTrace,
        name: 'WorkmanagerService',
      );
    }
  }

  static Future<void> registerPostsSyncTask() async {
    // Android enforces a 15-minute minimum interval for periodic work.
    // iOS scheduling is opportunistic: exact intervals are not guaranteed,
    // and additional Info.plist/AppDelegate setup is required by Workmanager.
    await Workmanager().registerPeriodicTask(
      postsSyncTask,
      postsSyncTask,
      frequency: syncFrequency,
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();

    if (taskName != WorkmanagerService.postsSyncTask &&
        taskName != Workmanager.iOSBackgroundTask) {
      developer.log(
        'Ignoring unknown background task: $taskName',
        name: 'WorkmanagerService',
      );
      return true;
    }

    try {
      await HiveService.init();

      final networkInfo = ConnectivityNetworkInfo();
      final remoteDataSource = PostsRemoteDataSourceImpl(DioClient());
      final localDataSource = HivePostsLocalDataSource();
      final metadataDataSource = HiveSyncMetadataDataSource();
      final postRepository = PostRepositoryImpl(
        remoteDataSource: remoteDataSource,
        localDataSource: localDataSource,
        networkInfo: networkInfo,
      );
      var syncStatus = SyncStatus.syncing;

      final syncService = SyncService(
        networkInfo: networkInfo,
        postRepository: postRepository,
        metadataDataSource: metadataDataSource,
        onStatusChanged: (status) {
          syncStatus = status;
          developer.log(
            'Background sync status: ${status.name}',
            name: 'WorkmanagerService',
          );
        },
        onLastSyncChanged: (time) {
          developer.log(
            'Background last sync: ${time?.toIso8601String()}',
            name: 'WorkmanagerService',
          );
        },
        onPostsSynced: (List<Post> posts) {
          developer.log(
            'Background synced ${posts.length} posts.',
            name: 'WorkmanagerService',
          );
        },
      );

      await syncService.synchronize();

      if (syncStatus == SyncStatus.failed || syncStatus == SyncStatus.offline) {
        return false;
      }

      developer.log(
        'Background posts sync completed.',
        name: 'WorkmanagerService',
      );

      return true;
    } catch (exception, stackTrace) {
      developer.log(
        'Background posts sync failed.',
        error: exception,
        stackTrace: stackTrace,
        name: 'WorkmanagerService',
      );

      return false;
    }
  });
}
