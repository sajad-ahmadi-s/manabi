import 'package:dio/dio.dart';

/// A typed, safe-to-display description of an API request failure.
final class ApiFailure implements Exception {
  const ApiFailure({
    required this.code,
    required this.statusCode,
    required this.message,
  });

  factory ApiFailure.fromDio(DioException error) {
    final responseBody = _asStringKeyedMap(error.response?.data);
    final nestedError = _asStringKeyedMap(responseBody['error']);
    final body = nestedError.isEmpty ? responseBody : nestedError;
    final code = body['code'];
    final message = body['message'];
    return ApiFailure(
      code: code is String && code.isNotEmpty ? code : _fallbackCode(error),
      statusCode: error.response?.statusCode,
      message: message is String && message.isNotEmpty
          ? message
          : 'The request could not be completed.',
    );
  }

  final String code;
  final int? statusCode;
  final String message;

  static Map<String, Object?> _asStringKeyedMap(Object? value) {
    if (value is! Map) return const <String, Object?>{};
    return value.map((key, item) => MapEntry(key.toString(), item));
  }

  static String _fallbackCode(DioException error) => switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError => 'network_unavailable',
    DioExceptionType.cancel => 'request_cancelled',
    _ => 'request_failed',
  };
}
