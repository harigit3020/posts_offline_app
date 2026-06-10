import 'package:hive/hive.dart';
import 'package:posts_offline/core/network/api_exception.dart';
import 'package:posts_offline/core/storage/hive_services.dart';
import 'package:posts_offline/features/posts/data/models/post_model.dart';

abstract interface class PostsLocalDataSource {
  Future<void> savePosts(List<PostModel> posts);

  List<PostModel> getCachedPosts();

  Future<void> clearCachedPosts();
}

class HivePostsLocalDataSource implements PostsLocalDataSource {
  Box<PostModel> get _postsBox => HiveService.postsBox;

  @override
  Future<void> savePosts(List<PostModel> posts) async {
    try {
      await _postsBox.clear();
      await _postsBox.putAll({
        for (final post in posts) post.id: post,
      });
    } on HiveError catch (exception) {
      throw CacheException('Unable to save posts to cache.', exception);
    } catch (exception) {
      throw CacheException(
        'Unexpected cache error while saving posts.',
        exception,
      );
    }
  }

  @override
  List<PostModel> getCachedPosts() {
    try {
      return _postsBox.values.toList(growable: false);
    } on HiveError catch (exception) {
      throw CacheException('Unable to read posts from cache.', exception);
    } catch (exception) {
      throw CacheException(
        'Unexpected cache error while reading posts.',
        exception,
      );
    }
  }

  @override
  Future<void> clearCachedPosts() async {
    try {
      await _postsBox.clear();
    } on HiveError catch (exception) {
      throw CacheException('Unable to clear posts cache.', exception);
    } catch (exception) {
      throw CacheException(
        'Unexpected cache error while clearing posts.',
        exception,
      );
    }
  }
}
