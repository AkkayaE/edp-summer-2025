import 'package:dio/dio.dart';

import '../models/remote_note.dart';

/// Thin wrapper around [Dio] that talks to the mock REST API.
///
/// Only the repository layer uses this service — providers and views never
/// touch Dio directly.
class ApiService {
  ApiService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: 'https://jsonplaceholder.typicode.com',
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 10),
              ),
            );

  final Dio _dio;

  /// Fetches sample notes from the mock API.
  ///
  /// Throws an [ApiException] with a human readable message on failure so
  /// the UI can display errors gracefully.
  Future<List<RemoteNote>> fetchRemoteNotes({int limit = 5}) async {
    try {
      final response = await _dio.get<List<dynamic>>(
        '/posts',
        queryParameters: {'_limit': limit},
      );
      final data = response.data ?? const [];
      return data
          .map((item) => RemoteNote.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException(_messageForDioError(e));
    }
  }

  String _messageForDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return 'The server took too long to respond. Please try again.';
      case DioExceptionType.connectionError:
        return 'Could not reach the server. Check your internet connection.';
      case DioExceptionType.badResponse:
        return 'Server returned an error (${e.response?.statusCode}).';
      default:
        return 'Unexpected network error: ${e.message}';
    }
  }
}

/// Domain-level exception carrying a UI friendly message.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
