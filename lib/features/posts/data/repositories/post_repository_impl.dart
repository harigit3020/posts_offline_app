import 'package:posts_offline/core/network/network_info.dart';
import 'package:posts_offline/features/posts/data/datasources/posts_local_data_source.dart';
import 'package:posts_offline/features/posts/data/datasources/posts_remote_data_source.dart';
import 'package:posts_offline/features/posts/domain/entities/post.dart';
import 'package:posts_offline/features/posts/domain/repositories/post_repository.dart';
import 'package:posts_offline/core/network/api_exception.dart';

class PostRepositoryImpl implements PostRepository {
  const PostRepositoryImpl({
    required PostsRemoteDataSource remoteDataSource,
    required PostsLocalDataSource localDataSource,
    required NetworkInfo networkInfo,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _networkInfo = networkInfo;

  final PostsRemoteDataSource _remoteDataSource;
  final PostsLocalDataSource _localDataSource;
  final NetworkInfo _networkInfo;

  @override
  Future<List<Post>> fetchPosts() async {
    try {
      final isOnline = await _networkInfo.isConnected;

      if (isOnline) {
        final remotePosts = await _remoteDataSource.fetchPosts();
        await _localDataSource.savePosts(remotePosts);

        return remotePosts;
      }

      final cachedPosts = _localDataSource.getCachedPosts();

      if (cachedPosts.isEmpty) {
        throw const EmptyCacheException(
          'No internet connection and no cached posts found.',
        );
      }

      return cachedPosts;
    } on ApiException {
      rethrow;
    } catch (exception) {
      throw UnexpectedException(
        'Unexpected repository error while fetching posts.',
        exception,
      );
    }
  }
}
