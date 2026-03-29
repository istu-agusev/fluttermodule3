import 'package:dio/dio.dart';
import '../exceptions/api_exception.dart';
import 'dio_client.dart';

class PostApiClient {
  final Dio _dio = DioClient().dio;

  Future<List<Map<String, dynamic>>> getPosts() async {
    try {
      final res = await _dio.get('/posts');
      return List<Map<String, dynamic>>.from(res.data);
    } on DioException catch (e) {
      throw ApiException(e.message ?? 'Load error', e.response?.statusCode);
    }
  }

  Future<Map<String, dynamic>> createPost(
      String title,
      String body,
      int userId,
      ) async {
    try {
      final res = await _dio.post(
        '/posts',
        data: {'title': title, 'body': body, 'userId': userId},
      );
      return Map<String, dynamic>.from(res.data);
    } on DioException catch (e) {
      throw ApiException('Create failed', e.response?.statusCode);
    }
  }

  Future<Map<String, dynamic>> updatePost(
      int id, {
        String? title,
        String? body,
      }) async {
    try {
      final res = await _dio.put(
        '/posts/$id',
        data: {
          if (title != null) 'title': title,
          if (body != null) 'body': body,
        },
      );
      return Map<String, dynamic>.from(res.data);
    } on DioException catch (e) {
      throw ApiException('Update failed', e.response?.statusCode);
    }
  }

  Future<bool> deletePost(int id) async {
    try {
      final res = await _dio.delete('/posts/$id');
      return res.statusCode == 200;
    } on DioException catch (e) {
      throw ApiException('Delete failed', e.response?.statusCode);
    }
  }
}