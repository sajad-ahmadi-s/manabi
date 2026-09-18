import 'dart:async';
import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:azmoon_saz/core/network/api_configuration.dart';
import 'package:azmoon_saz/core/network/api_credentials_store.dart';
import 'package:azmoon_saz/core/network/api_models.dart';
import 'package:azmoon_saz/core/network/azmoon_saz_api.dart';

/// Builds the authenticated API client used by every remote repository.
final class ApiClient {
  static const refreshUnavailableExtraKey = 'azmoon_saz.refresh_unavailable';

  ApiClient({
    required ApiConfiguration configuration,
    required ApiCredentialsStore credentialsStore,
  }) : _credentialsStore = credentialsStore,
       _baseUrl = configuration.requiredBaseUri.toString() {
    final options = BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: const {
        Headers.acceptHeader: Headers.jsonContentType,
        'X-Client-Type': 'native',
      },
    );
    _dio = Dio(options);
    final refreshDio = Dio(options);
    final refresher = _TokenRefresher(
      credentialsStore: credentialsStore,
      refreshDio: refreshDio,
    );
    _dio.interceptors.add(
      _AuthenticationInterceptor(
        dio: _dio,
        credentialsStore: credentialsStore,
        refresher: refresher,
      ),
    );
    if (!kReleaseMode) {
      _dio.interceptors.add(_dioLogger());
      refreshDio.interceptors.add(_dioLogger());
    }
    api = AzmoonSazApi(_dio);
  }

  LogInterceptor _dioLogger() => LogInterceptor(
    requestHeader: true,
    requestBody: true,
    responseHeader: true,
    responseBody: true,
    logPrint: (message) =>
        developer.log(message.toString(), name: 'AzmoonSaz.Network'),
  );

  late final Dio _dio;
  final ApiCredentialsStore _credentialsStore;
  final String _baseUrl;
  late final AzmoonSazApi api;

  Future<void> persistSession(ApiSession session) async {
    final refreshToken = session.refreshToken;
    if (session.accessToken.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty) {
      throw StateError('The API response did not contain a complete session.');
    }
    await _credentialsStore.write(
      ApiCredentials(
        accessToken: session.accessToken,
        refreshToken: refreshToken,
      ),
    );
  }

  Future<String?> accessToken() async =>
      (await _credentialsStore.read())?.accessToken;

  Future<ApiCredentials?> credentials() => _credentialsStore.read();

  Future<void> clearCredentials() => _credentialsStore.clear();
}

final class _TokenRefresher {
  _TokenRefresher({required this.credentialsStore, required this.refreshDio});

  final ApiCredentialsStore credentialsStore;
  final Dio refreshDio;
  Future<String?>? _inFlight;

  Future<String?> refresh() {
    final running = _inFlight;
    if (running != null) return running;
    final started = _refresh();
    _inFlight = started;
    return started.whenComplete(() => _inFlight = null);
  }

  Future<String?> _refresh() async {
    final current = await credentialsStore.read();
    if (current == null) return null;
    try {
      final response = await refreshDio.post<Map<String, dynamic>>(
        '/v1/auth/refresh',
        data: {'refresh_token': current.refreshToken},
      );
      final data = response.data;
      if (data == null) {
        await credentialsStore.clear();
        return null;
      }
      final session = ApiSession.fromJson(data);
      final refreshToken = session.refreshToken;
      if (session.accessToken.isEmpty ||
          refreshToken == null ||
          refreshToken.isEmpty) {
        await credentialsStore.clear();
        return null;
      }
      await credentialsStore.write(
        ApiCredentials(
          accessToken: session.accessToken,
          refreshToken: refreshToken,
        ),
      );
      return session.accessToken;
    } on DioException catch (error) {
      if (error.response?.statusCode == 400 ||
          error.response?.statusCode == 401) {
        await credentialsStore.clear();
      }
      return null;
    }
  }
}

final class _AuthenticationInterceptor extends QueuedInterceptor {
  _AuthenticationInterceptor({
    required this.dio,
    required this.credentialsStore,
    required this.refresher,
  });

  static const _retriedKey = 'azmoon_saz.retried_after_refresh';

  final Dio dio;
  final ApiCredentialsStore credentialsStore;
  final _TokenRefresher refresher;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.headers['X-Client-Type'] = 'native';
    if (!_isAuthenticationEndpoint(options)) {
      final credentials = await credentialsStore.read();
      if (credentials != null) {
        options.headers['Authorization'] = 'Bearer ${credentials.accessToken}';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final options = error.requestOptions;
    if (error.response?.statusCode != 401 ||
        _isAuthenticationEndpoint(options) ||
        options.extra[_retriedKey] == true ||
        options.data is FormData) {
      handler.next(error);
      return;
    }

    final credentials = await credentialsStore.read();
    final sentAuthorization = options.headers['Authorization'];
    final currentAuthorization = credentials == null
        ? null
        : 'Bearer ${credentials.accessToken}';
    final accessToken = sentAuthorization != currentAuthorization
        ? credentials?.accessToken
        : await refresher.refresh();
    if (accessToken == null) {
      if (credentials != null && await credentialsStore.read() != null) {
        options.extra[ApiClient.refreshUnavailableExtraKey] = true;
      }
      handler.next(error);
      return;
    }

    final retryOptions = options.copyWith(
      headers: {...options.headers, 'Authorization': 'Bearer $accessToken'},
      extra: {...options.extra, _retriedKey: true},
    );
    try {
      handler.resolve(await dio.fetch<dynamic>(retryOptions));
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  bool _isAuthenticationEndpoint(RequestOptions options) =>
      options.path.startsWith('/v1/auth/');
}
