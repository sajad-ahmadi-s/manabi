import 'dart:convert';
import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Writes complete API traffic to the developer console outside release builds.
///
/// This intentionally includes request headers and bodies to simplify local API
/// integration debugging. It must remain disabled for release builds.
final class AzmoonSazNetworkLogInterceptor extends Interceptor {
  const AzmoonSazNetworkLogInterceptor({this.logSink});

  final void Function(String message, {Object? error, StackTrace? stackTrace})?
  logSink;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _log(
      'REQUEST ${options.method} ${options.uri}\n'
      'headers: ${_format(options.headers)}\n'
      'body: ${_format(options.data)}',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    final options = response.requestOptions;
    _log(
      'RESPONSE ${response.statusCode} ${options.method} ${options.uri}\n'
      'headers: ${_format(response.headers.map)}\n'
      'body: ${_format(response.data)}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final options = err.requestOptions;
    final response = err.response;
    _log(
      'ERROR ${response?.statusCode ?? '-'} ${options.method} ${options.uri}\n'
      'headers: ${_format(response?.headers.map)}\n'
      'body: ${_format(response?.data)}',
      error: err,
      stackTrace: err.stackTrace,
    );
    handler.next(err);
  }

  void _log(String message, {Object? error, StackTrace? stackTrace}) {
    final sink = logSink;
    if (sink != null) {
      sink(message, error: error, stackTrace: stackTrace);
      return;
    }
    if (kReleaseMode) return;
    developer.log(
      message,
      name: 'AzmoonSaz.Network',
      error: error,
      stackTrace: stackTrace,
    );
  }

  String _format(Object? value) {
    if (value == null) return 'null';
    if (value is Uint8List) return '<binary ${value.length} bytes>';
    if (value is List<int>) return '<binary ${value.length} bytes>';
    if (value is FormData) {
      final fields = {for (final field in value.fields) field.key: field.value};
      final files = value.files
          .map(
            (file) =>
                '${file.key}: ${file.value.filename ?? file.value.length}',
          )
          .join(', ');
      return 'FormData(fields: ${_format(fields)}; files: $files)';
    }
    try {
      return jsonEncode(value);
    } on Object {
      return value.toString();
    }
  }
}
