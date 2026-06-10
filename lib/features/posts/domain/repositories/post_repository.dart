import 'package:posts_offline/features/posts/domain/entities/post.dart';

abstract interface class PostRepository {
  Future<List<Post>> fetchPosts();
}
