import 'package:hive/hive.dart';
import 'package:posts_offline/core/network/api_exception.dart';
import 'package:posts_offline/core/storage/hive_services.dart';

abstract interface class SyncMetadataDataSource {
  DateTime? getLastSyncTime();

  Future<void> saveLastSyncTime(DateTime time);

  bool getIsOnline();

  Future<void> saveIsOnline(bool isOnline);
}

class HiveSyncMetadataDataSource implements SyncMetadataDataSource {
  static const String lastSyncTimeKey = 'last_sync_time';
  static const String isOnlineKey = 'is_online';

  Box<dynamic> get _metadataBox => HiveService.metadataBox;

  @override
  DateTime? getLastSyncTime() {
    try {
      final value = _metadataBox.get(lastSyncTimeKey);

      if (value is String) {
        return DateTime.tryParse(value);
      }

      return null;
    } on HiveError catch (exception) {
      throw CacheException('Unable to read last sync time.', exception);
    } catch (exception) {
      throw CacheException(
        'Unexpected error while reading sync time.',
        exception,
      );
    }
  }

  @override
  Future<void> saveLastSyncTime(DateTime time) {
    try {
      return _metadataBox.put(lastSyncTimeKey, time.toIso8601String());
    } on HiveError catch (exception) {
      throw CacheException('Unable to save last sync time.', exception);
    } catch (exception) {
      throw CacheException(
        'Unexpected error while saving sync time.',
        exception,
      );
    }
  }

  @override
  bool getIsOnline() {
    try {
      return _metadataBox.get(isOnlineKey, defaultValue: false) == true;
    } on HiveError catch (exception) {
      throw CacheException('Unable to read connectivity metadata.', exception);
    } catch (exception) {
      throw CacheException(
        'Unexpected error while reading connectivity metadata.',
        exception,
      );
    }
  }

  @override
  Future<void> saveIsOnline(bool isOnline) {
    try {
      return _metadataBox.put(isOnlineKey, isOnline);
    } on HiveError catch (exception) {
      throw CacheException('Unable to save connectivity metadata.', exception);
    } catch (exception) {
      throw CacheException(
        'Unexpected error while saving connectivity metadata.',
        exception,
      );
    }
  }
}
