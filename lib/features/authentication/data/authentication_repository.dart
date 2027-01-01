import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/models/auth_session.dart';

sealed class AuthenticationFailure implements Exception {
  const AuthenticationFailure(this.message);

  final String message;
}

final class AccountAlreadyExistsFailure extends AuthenticationFailure {
  const AccountAlreadyExistsFailure()
    : super('An account with this email already exists.');
}

final class InvalidCredentialsFailure extends AuthenticationFailure {
  const InvalidCredentialsFailure()
    : super('The email or password is incorrect.');
}

final class InvalidAccountDetailsFailure extends AuthenticationFailure {
  const InvalidAccountDetailsFailure()
    : super('The account details do not meet the requirements.');
}

final class SessionNotFoundFailure extends AuthenticationFailure {
  const SessionNotFoundFailure()
    : super('The local session is no longer valid.');
}

final class AuthenticationRemoteFailure extends AuthenticationFailure {
  const AuthenticationRemoteFailure()
    : super('The account service could not be reached.');
}

abstract interface class AuthenticationRepository {
  Future<AuthSession?> restoreSession();
  Future<AuthSession> signIn({required String email, required String password});
  Future<AuthSession> register({
    required String email,
    required String password,
    required AccountRole role,
    String displayName = '',
  });
  Future<void> signOut();
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
  Future<void> updateProfile({required String displayName});
  Future<void> revokeAllSessions();
  Future<void> requestPasswordReset({required String email});
  Future<void> confirmPasswordReset({
    required String token,
    required String newPassword,
  });
}

final class LocalAuthenticationRepository implements AuthenticationRepository {
  LocalAuthenticationRepository(this._preferences);

  static const _usersKey = 'local_auth.users';
  static const _sessionKey = 'local_auth.session';
  static const _seedPassword = 'password';
  static const _seedAccounts = [
    ('teacher@gmail.com', AccountRole.organizer),
    ('student1@gmail.com', AccountRole.student),
    ('student2@gmail.com', AccountRole.student),
    ('student3@gmail.com', AccountRole.student),
    ('student4@gmail.com', AccountRole.student),
    ('student5@gmail.com', AccountRole.student),
  ];
  final SharedPreferencesAsync _preferences;

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final token = await _preferences.getString(_sessionKey);
    final users = await _ensureSeedAccounts();
    final user = users
        .where((value) => value['sessionToken'] == token)
        .firstOrNull;
    if (user == null || user['passwordHash'] != _hash(currentPassword)) {
      throw const InvalidCredentialsFailure();
    }
    if (newPassword.length < 12 ||
        !RegExp(r'[A-Za-z]').hasMatch(newPassword) ||
        !RegExp(r'\d').hasMatch(newPassword)) {
      throw const InvalidAccountDetailsFailure();
    }
    user['passwordHash'] = _hash(newPassword);
    await _writeUsers(users);
  }

  @override
  Future<void> updateProfile({required String displayName}) async {
    final token = await _preferences.getString(_sessionKey);
    final users = await _ensureSeedAccounts();
    final user = users
        .where((value) => value['sessionToken'] == token)
        .firstOrNull;
    if (user == null || displayName.trim().isEmpty) {
      throw const SessionNotFoundFailure();
    }
    user['displayName'] = displayName.trim();
    await _writeUsers(users);
  }

  @override
  Future<void> revokeAllSessions() async {
    await signOut();
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    throw const AuthenticationRemoteFailure();
  }

  @override
  Future<void> confirmPasswordReset({
    required String token,
    required String newPassword,
  }) async {
    throw const InvalidCredentialsFailure();
  }

  @override
  Future<AuthSession?> restoreSession() async {
    final users = await _ensureSeedAccounts();
    final token = await _preferences.getString(_sessionKey);
    if (token == null || token.isEmpty) return null;
    final user = users
        .where((value) => value['sessionToken'] == token)
        .firstOrNull;
    if (user == null) {
      await signOut();
      return null;
    }
    return _sessionFromUser(user);
  }

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final users = await _ensureSeedAccounts();
    final user = users
        .where((value) => value['email'] == normalizedEmail)
        .firstOrNull;
    if (user == null || user['passwordHash'] != _hash(password)) {
      throw const InvalidCredentialsFailure();
    }
    final session = _sessionFromUser(user);
    await _preferences.setString(_sessionKey, session.sessionToken);
    return session;
  }

  @override
  Future<AuthSession> register({
    required String email,
    required String password,
    required AccountRole role,
    String displayName = '',
  }) async {
    final normalizedEmail = _normalizeEmail(email);
    final users = await _ensureSeedAccounts();
    if (users.any((value) => value['email'] == normalizedEmail)) {
      throw const AccountAlreadyExistsFailure();
    }
    final user = <String, String>{
      'id': 'local-${DateTime.now().microsecondsSinceEpoch}',
      'email': normalizedEmail,
      'displayName': displayName.trim().isEmpty
          ? normalizedEmail.split('@').first
          : displayName.trim(),
      'passwordHash': _hash(password),
      'role': role.name,
      'sessionToken': _newToken(),
    };
    users.add(user);
    await _writeUsers(users);
    await _preferences.setString(_sessionKey, user['sessionToken']!);
    return _sessionFromUser(user);
  }

  @override
  Future<void> signOut() => _preferences.remove(_sessionKey);

  Future<List<Map<String, String>>> _readUsers() async {
    final raw = await _preferences.getString(_usersKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];
    return decoded
        .whereType<Map>()
        .map(
          (value) => value.map(
            (key, item) => MapEntry(key.toString(), item.toString()),
          ),
        )
        .toList();
  }

  Future<void> _writeUsers(List<Map<String, String>> users) =>
      _preferences.setString(_usersKey, jsonEncode(users));

  Future<List<Map<String, String>>> _ensureSeedAccounts() async {
    final users = await _readUsers();
    var changed = false;
    for (final (email, role) in _seedAccounts) {
      final normalizedEmail = _normalizeEmail(email);
      if (users.any((value) => value['email'] == normalizedEmail)) continue;
      users.add({
        'id': 'local-seed-${normalizedEmail.replaceAll('@', '-at-')}',
        'email': normalizedEmail,
        'displayName': normalizedEmail.split('@').first,
        'passwordHash': _hash(_seedPassword),
        'role': role.name,
        'sessionToken': _newToken(),
      });
      changed = true;
    }
    if (changed) await _writeUsers(users);
    return users;
  }

  AuthSession _sessionFromUser(Map<String, String> user) => AuthSession(
    userId: user['id']!,
    email: user['email']!,
    displayName: user['displayName'] ?? user['email']!.split('@').first,
    role: AccountRole.values.byName(user['role']!),
    sessionToken: user['sessionToken']!,
  );

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  String _hash(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  String _newToken() => base64UrlEncode(
    utf8.encode(
      '${DateTime.now().microsecondsSinceEpoch}:${_hash(_randomSeed())}',
    ),
  );

  String _randomSeed() => DateTime.now().toIso8601String();
}

extension on Iterable<Map<String, String>> {
  Map<String, String>? get firstOrNull => isEmpty ? null : first;
}
