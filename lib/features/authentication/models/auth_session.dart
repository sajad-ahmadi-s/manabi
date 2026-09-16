import 'package:azmoon_saz/features/authentication/models/account_role.dart';

final class AuthSession {
  const AuthSession({
    required this.userId,
    required this.email,
    required this.role,
    required this.sessionToken,
  });

  final String userId;
  final String email;
  final AccountRole role;
  final String sessionToken;
}
