import 'package:posts_offline/features/posts/data/datasources/posts_remote_data_source.dart';
import 'package:posts_offline/features/posts/domain/entities/post.dart';
import 'package:posts_offline/features/posts/domain/repositories/post_repository.dart';
import 'package:posts_offline/core/network/api_exception.dart';

class PostRepositoryImpl implements PostRepository {
  const PostRepositoryImpl(this._remoteDataSource);

  final PostsRemoteDataSource _remoteDataSource;

  @override
  Future<List<Post>> fetchPosts() async {
    try {
      return await _remoteDataSource.fetchPosts();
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
