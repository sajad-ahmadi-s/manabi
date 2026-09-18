import 'package:dio/dio.dart';

import 'package:azmoon_saz/core/network/api_client.dart';
import 'package:azmoon_saz/core/network/api_failure.dart';
import 'package:azmoon_saz/core/network/api_models.dart';
import 'package:azmoon_saz/features/authentication/models/account_role.dart';
import 'package:azmoon_saz/features/authentication/models/auth_session.dart';
import 'package:azmoon_saz/features/authentication/data/authentication_repository.dart';

/// Uses the API as the source of truth for account and session lifecycle.
final class RemoteAuthenticationRepository implements AuthenticationRepository {
  RemoteAuthenticationRepository(this._client);

  final ApiClient _client;

  @override
  Future<AuthSession?> restoreSession() async {
    if (await _client.credentials() == null) return null;
    try {
      final account = await _client.api.me();
      final accessToken = await _client.accessToken();
      if (accessToken == null) throw const SessionNotFoundFailure();
      return _sessionFromAccount(account, accessToken);
    } on DioException catch (error) {
      final failure = ApiFailure.fromDio(error);
      if (failure.statusCode == 401) {
        if (error.requestOptions.extra[ApiClient.refreshUnavailableExtraKey] ==
            true) {
          throw const AuthenticationRemoteFailure();
        }
        await _client.clearCredentials();
        throw const SessionNotFoundFailure();
      }
      throw const AuthenticationRemoteFailure();
    } on AuthenticationFailure {
      rethrow;
    } on Object {
      throw const AuthenticationRemoteFailure();
    }
  }

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final session = await _client.api.login(
        ApiLoginRequest(email: email.trim(), password: password),
      );
      await _client.persistSession(session);
      return _sessionFromAccount(session.account, session.accessToken);
    } on DioException catch (error) {
      throw _authenticationFailure(ApiFailure.fromDio(error));
    } on AuthenticationFailure {
      rethrow;
    } on Object {
      throw const AuthenticationRemoteFailure();
    }
  }

  @override
  Future<AuthSession> register({
    required String email,
    required String password,
    required AccountRole role,
  }) async {
    final normalizedEmail = email.trim();
    try {
      final session = await _client.api.register(
        ApiRegisterRequest(
          email: normalizedEmail,
          password: password,
          displayName: _displayNameFromEmail(normalizedEmail),
          role: switch (role) {
            AccountRole.organizer => ApiAccountRole.organizer,
            AccountRole.student => ApiAccountRole.student,
          },
        ),
      );
      await _client.persistSession(session);
      return _sessionFromAccount(session.account, session.accessToken);
    } on DioException catch (error) {
      throw _authenticationFailure(ApiFailure.fromDio(error));
    } on AuthenticationFailure {
      rethrow;
    } on Object {
      throw const AuthenticationRemoteFailure();
    }
  }

  @override
  Future<void> signOut() async {
    final credentials = await _client.credentials();
    try {
      if (credentials != null) {
        await _client.api.logout(
          ApiRefreshRequest(refreshToken: credentials.refreshToken),
        );
      }
    } on DioException catch (error) {
      throw _authenticationFailure(ApiFailure.fromDio(error));
    } finally {
      await _client.clearCredentials();
    }
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _client.api.changePassword(
        ApiChangePasswordRequest(
          currentPassword: currentPassword,
          newPassword: newPassword,
        ),
      );
      await _client.clearCredentials();
    } on DioException catch (error) {
      throw _authenticationFailure(ApiFailure.fromDio(error));
    } on AuthenticationFailure {
      rethrow;
    } on Object {
      throw const AuthenticationRemoteFailure();
    }
  }

  @override
  Future<void> updateProfile({required String displayName}) async {
    try {
      await _client.api.updateProfile(
        ApiUpdateProfileRequest(displayName: displayName.trim()),
      );
    } on DioException catch (error) {
      throw _authenticationFailure(ApiFailure.fromDio(error));
    } on Object {
      throw const AuthenticationRemoteFailure();
    }
  }

  @override
  Future<void> revokeAllSessions() async {
    try {
      await _client.api.revokeAllSessions();
      await _client.clearCredentials();
    } on DioException catch (error) {
      throw _authenticationFailure(ApiFailure.fromDio(error));
    } on Object {
      throw const AuthenticationRemoteFailure();
    }
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    try {
      await _client.api.requestPasswordReset(
        ApiPasswordResetRequest(email: email.trim()),
      );
    } on DioException catch (error) {
      throw _authenticationFailure(ApiFailure.fromDio(error));
    } on Object {
      throw const AuthenticationRemoteFailure();
    }
  }

  @override
  Future<void> confirmPasswordReset({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _client.api.confirmPasswordReset(
        ApiPasswordResetConfirmRequest(token: token, newPassword: newPassword),
      );
    } on DioException catch (error) {
      throw _authenticationFailure(ApiFailure.fromDio(error));
    } on Object {
      throw const AuthenticationRemoteFailure();
    }
  }

  AuthSession _sessionFromAccount(ApiAccount account, String accessToken) =>
      AuthSession(
        userId: account.id,
        email: account.email,
        displayName: account.displayName,
        role: switch (account.role) {
          ApiAccountRole.organizer => AccountRole.organizer,
          ApiAccountRole.student => AccountRole.student,
        },
        sessionToken: accessToken,
      );

  String _displayNameFromEmail(String email) {
    final separator = email.indexOf('@');
    return separator > 0 ? email.substring(0, separator) : email;
  }

  AuthenticationFailure _authenticationFailure(ApiFailure failure) =>
      switch (failure.code) {
        'email_already_used' => const AccountAlreadyExistsFailure(),
        'invalid_session' => const InvalidCredentialsFailure(),
        'invalid_request' => const InvalidAccountDetailsFailure(),
        _ => const AuthenticationRemoteFailure(),
      };
}
