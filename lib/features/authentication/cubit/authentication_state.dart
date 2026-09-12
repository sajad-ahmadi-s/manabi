part of 'authentication_cubit.dart';

enum AuthenticationStatus { initial, restoring, loading, success, error }

@MappableClass()
final class AuthenticationState with AuthenticationStateMappable {
  const AuthenticationState({
    this.status = AuthenticationStatus.initial,
    this.session,
    this.errorMessage,
  });

  final AuthenticationStatus status;
  final AuthSession? session;
  final String? errorMessage;
}
