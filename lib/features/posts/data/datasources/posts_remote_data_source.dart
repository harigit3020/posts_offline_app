import 'package:dio/dio.dart';
import 'package:posts_offline/features/posts/data/models/post_model.dart';
import 'package:posts_offline/core/network/api_exception.dart';
import 'package:posts_offline/core/network/dio_client.dart';

abstract interface class PostsRemoteDataSource {
  Future<List<PostModel>> fetchPosts();
}

class PostsRemoteDataSourceImpl implements PostsRemoteDataSource {
  const PostsRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<PostModel>> fetchPosts() async {
    try {
      final response = await _dioClient.dio.get<List<dynamic>>('/posts');
      final data = response.data;

      if (data == null) {
        throw const DataParsingException('Posts response body is empty.');
      }

      return data
          .map(
            (json) => PostModel.fromJson(
              Map<String, dynamic>.from(json as Map),
            ),
          )
          .toList(growable: false);
    } on DioException catch (exception) {
      throw _mapDioException(exception);
    } on TypeError catch (exception) {
      throw DataParsingException(
        'Posts response has an invalid format.',
        exception,
      );
    } on ApiException {
      rethrow;
    } catch (exception) {
      throw UnexpectedException(
        'Unexpected error while fetching posts.',
        exception,
      );
    }
  }

  ApiException _mapDioException(DioException exception) {
    return switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => NetworkException(
        'Unable to connect to the posts API.',
        exception,
      ),
      DioExceptionType.badResponse => ServerException(
        'Posts API returned status code ${exception.response?.statusCode}.',
        exception,
      ),
      DioExceptionType.cancel => NetworkException(
        'Posts request was cancelled.',
        exception,
      ),
      DioExceptionType.badCertificate => NetworkException(
        'Posts API certificate could not be verified.',
        exception,
      ),
      DioExceptionType.unknown => UnexpectedException(
        'Unknown network error while fetching posts.',
        exception,
      ),
    };
  }
}
