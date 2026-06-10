import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:posts_offline/core/network/dio_client.dart';
import 'package:posts_offline/core/network/network_info.dart';
import 'package:posts_offline/features/posts/data/datasources/posts_local_data_source.dart';
import 'package:posts_offline/features/posts/data/datasources/posts_remote_data_source.dart';
import 'package:posts_offline/features/posts/data/repositories/post_repository_impl.dart';
import 'package:posts_offline/features/posts/domain/entities/post.dart';
import 'package:posts_offline/features/posts/domain/repositories/post_repository.dart';

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

final networkInfoProvider = Provider<NetworkInfo>((ref) {
  return ConnectivityNetworkInfo();
});

final postsRemoteDataSourceProvider = Provider<PostsRemoteDataSource>((ref) {
  return PostsRemoteDataSourceImpl(ref.watch(dioClientProvider));
});

final postsLocalDataSourceProvider = Provider<PostsLocalDataSource>((ref) {
  return HivePostsLocalDataSource();
});

final postRepositoryProvider = Provider<PostRepository>((ref) {
  return PostRepositoryImpl(
    remoteDataSource: ref.watch(postsRemoteDataSourceProvider),
    localDataSource: ref.watch(postsLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final postsProvider = AsyncNotifierProvider<PostsNotifier, List<Post>>(
  PostsNotifier.new,
);

class PostsNotifier extends AsyncNotifier<List<Post>> {
  late final PostRepository _postRepository;

  @override
  Future<List<Post>> build() async {
    _postRepository = ref.read(postRepositoryProvider);
    return _loadPosts();
  }

  Future<void> loadPosts() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_loadPosts);
  }

  Future<void> refreshPosts() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_loadPosts);
  }

  void setSyncedPosts(List<Post> posts) {
    state = AsyncData(posts);
  }

  Future<List<Post>> _loadPosts() {
    return _postRepository.fetchPosts();
  }
}
