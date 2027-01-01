import 'dart:async';
import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'package:manabi/core/network/api_configuration.dart';
import 'package:manabi/core/network/api_credentials_store.dart';
import 'package:manabi/core/network/api_models.dart';
import 'package:manabi/core/network/azmoon_saz_api.dart';

/// Builds the authenticated API client used by every remote repository.
final class ApiClient {
  static const refreshUnavailableExtraKey = 'azmoon_saz.refresh_unavailable';

  ApiClient({
    required ApiConfiguration configuration,
    required ApiCredentialsStore credentialsStore,
    HttpClientAdapter? adapter,
  }) : _credentialsStore = credentialsStore,
       _baseUrl = configuration.requiredBaseUri.toString() {
    final options = BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      extra: const {if (kIsWeb) 'withCredentials': true},
      headers: const {
        Headers.acceptHeader: Headers.jsonContentType,
        if (!kIsWeb) 'X-Client-Type': 'native',
      },
    );
    _dio = Dio(options);
    final refreshDio = Dio(options);
    if (adapter != null) {
      _dio.httpClientAdapter = adapter;
      refreshDio.httpClientAdapter = adapter;
    }
    _refresher = _TokenRefresher(
      credentialsStore: credentialsStore,
      api: AzmoonSazApi(refreshDio),
    );
    _dio.interceptors.add(
      _AuthenticationInterceptor(
        dio: _dio,
        credentialsStore: credentialsStore,
        refresher: _refresher,
      ),
    );
    if (!kReleaseMode) {
      _dio.interceptors.add(_dioLogger());
      refreshDio.interceptors.add(_dioLogger());
    }
    api = AzmoonSazApi(_dio);
  }

  LogInterceptor _dioLogger() => LogInterceptor(
    requestHeader: false,
    responseHeader: false,
    logPrint: (message) =>
        developer.log(message.toString(), name: 'AzmoonSaz.Network'),
  );

  late final Dio _dio;
  late final _TokenRefresher _refresher;
  final ApiCredentialsStore _credentialsStore;
  final String _baseUrl;
  late final AzmoonSazApi api;

  Future<void> persistSession(ApiSession session) async {
    await _credentialsStore.write(_sessionCredentials(session));
  }

  Future<bool> restoreCredentials() async {
    if (await _credentialsStore.read() != null) return true;
    return kIsWeb && await _refresher.refresh() != null;
  }

  Future<String?> accessToken() async =>
      (await _credentialsStore.read())?.accessToken;

  Future<ApiCredentials?> credentials() => _credentialsStore.read();

  Future<void> logout() async {
    final current = await _credentialsStore.read();
    if (current == null && !kIsWeb) return;
    await api.logout(ApiRefreshRequest(refreshToken: current?.refreshToken));
  }

  Future<void> clearCredentials() => _credentialsStore.clear();
}

ApiCredentials _sessionCredentials(ApiSession session) {
  final refresh = session.refreshToken;
  if (session.accessToken.isEmpty ||
      (!kIsWeb && (refresh == null || refresh.isEmpty))) {
    throw StateError('The API response did not contain a complete session.');
  }
  return ApiCredentials(
    accountId: session.account.id,
    accessToken: session.accessToken,
    refreshToken: kIsWeb ? null : refresh,
  );
}

final class _TokenRefresher {
  _TokenRefresher({required this.credentialsStore, required this.api});

  final ApiCredentialsStore credentialsStore;
  final AzmoonSazApi api;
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
    if (!kIsWeb && current == null) return null;
    try {
      final session = await api.refresh(
        ApiRefreshRequest(refreshToken: current?.refreshToken),
      );
      // A late refresh must not restore a signed-out or replaced session.
      if ((await credentialsStore.read())?.accessToken !=
          current?.accessToken) {
        return null;
      }
      // Another browser tab can replace the shared refresh cookie.
      if (current?.accountId != null &&
          current?.accountId != session.account.id) {
        await credentialsStore.clear();
        return null;
      }
      await credentialsStore.write(_sessionCredentials(session));
      return session.accessToken;
    } on DioException catch (error) {
      if (error.response?.statusCode != 400 &&
          error.response?.statusCode != 401) {
        rethrow;
      }
      if ((await credentialsStore.read())?.accessToken ==
          current?.accessToken) {
        await credentialsStore.clear();
      }
      return null;
    }
  }
}

final class _AuthenticationInterceptor extends Interceptor {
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
    if (credentials == null || sentAuthorization == null) {
      handler.next(error);
      return;
    }
    final String? accessToken;
    try {
      accessToken = sentAuthorization != 'Bearer ${credentials.accessToken}'
          ? credentials.accessToken
          : await refresher.refresh();
    } on Object catch (cause, stack) {
      options.extra[ApiClient.refreshUnavailableExtraKey] = true;
      handler.next(error.copyWith(error: cause, stackTrace: stack));
      return;
    }
    if (accessToken == null) {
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
