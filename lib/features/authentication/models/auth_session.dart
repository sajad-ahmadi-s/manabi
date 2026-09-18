import 'package:azmoon_saz/features/authentication/models/account_role.dart';

final class AuthSession {
  const AuthSession({
    required this.userId,
    required this.email,
    required this.displayName,
    required this.role,
    required this.sessionToken,
  });

  final String userId;
  final String email;
  final String displayName;
  final AccountRole role;
  final String sessionToken;

  AuthSession copyWith({String? displayName}) => AuthSession(
    userId: userId,
    email: email,
    displayName: displayName ?? this.displayName,
    role: role,
    sessionToken: sessionToken,
  );
}
