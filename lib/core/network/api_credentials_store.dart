import 'dart:async';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final class ApiCredentials {
  const ApiCredentials({
    required this.accessToken,
    this.refreshToken,
    this.accountId,
  });

  final String accessToken;
  final String? refreshToken;
  final String? accountId;
}

abstract interface class ApiCredentialsStore {
  Future<ApiCredentials?> read();
  Future<void> write(ApiCredentials credentials);
  Future<void> clear();
}

/// The browser owns the HttpOnly refresh cookie. Access lasts for this page.
final class BrowserApiCredentialsStore implements ApiCredentialsStore {
  ApiCredentials? _current;

  @override
  Future<ApiCredentials?> read() async => _current;

  @override
  Future<void> write(ApiCredentials credentials) async {
    _current = ApiCredentials(
      accessToken: credentials.accessToken,
      accountId: credentials.accountId,
    );
  }

  @override
  Future<void> clear() async {
    _current = null;
  }
}

/// Stores bearer and refresh tokens in the operating system's secure store.
final class SecureApiCredentialsStore implements ApiCredentialsStore {
  SecureApiCredentialsStore(this._storage);

  static const _accessTokenKey = 'azmoon_saz.api.access_token';
  static const _refreshTokenKey = 'azmoon_saz.api.refresh_token';

  final FlutterSecureStorage _storage;

  @override
  Future<ApiCredentials?> read() async {
    final values = await Future.wait([
      _storage.read(key: _accessTokenKey),
      _storage.read(key: _refreshTokenKey),
    ]);
    final accessToken = values[0];
    final refreshToken = values[1];
    if (accessToken == null ||
        accessToken.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty) {
      await clear();
      return null;
    }
    return ApiCredentials(accessToken: accessToken, refreshToken: refreshToken);
  }

  @override
  Future<void> write(ApiCredentials credentials) => Future.wait([
    _storage.write(key: _accessTokenKey, value: credentials.accessToken),
    _storage.write(key: _refreshTokenKey, value: credentials.refreshToken),
  ]);

  @override
  Future<void> clear() => Future.wait([
    _storage.delete(key: _accessTokenKey),
    _storage.delete(key: _refreshTokenKey),
  ]);
}
