import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:azmoon_saz/features/authentication/data/authentication_repository.dart';
import 'package:azmoon_saz/features/authentication/models/account_role.dart';
import 'package:azmoon_saz/features/authentication/models/auth_session.dart';

part 'authentication_state.dart';
part 'authentication_cubit.mapper.dart';

final class AuthenticationCubit extends Cubit<AuthenticationState> {
  AuthenticationCubit(this._repository) : super(const AuthenticationState());

  final AuthenticationRepository _repository;
  int _restoreRequest = 0;

  Future<void> restoreSession() async {
    final request = ++_restoreRequest;
    emit(
      state.copyWith(
        status: AuthenticationStatus.restoring,
        errorMessage: null,
      ),
    );
    try {
      final session = await _repository.restoreSession();
      if (request != _restoreRequest) return;
      emit(
        state.copyWith(status: AuthenticationStatus.success, session: session),
      );
    } on AuthenticationFailure catch (error) {
      if (request != _restoreRequest) return;
      emit(
        state.copyWith(
          status: AuthenticationStatus.error,
          errorMessage: _errorCode(error),
        ),
      );
    }
  }

  Future<void> signIn({required String email, required String password}) async {
    await _run(() => _repository.signIn(email: email, password: password));
  }

  Future<void> register({
    required String email,
    required String password,
    required AccountRole role,
  }) async {
    await _run(
      () => _repository.register(email: email, password: password, role: role),
    );
  }

  Future<void> signOut() async {
    try {
      await _repository.signOut();
      emit(state.copyWith(session: null, status: AuthenticationStatus.success));
    } on AuthenticationFailure catch (error) {
      emit(
        state.copyWith(
          session: null,
          status: AuthenticationStatus.error,
          errorMessage: _errorCode(error),
        ),
      );
    }
  }

  Future<AuthenticationFailure?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return null;
    } on AuthenticationFailure catch (error) {
      return error;
    }
  }

  Future<AuthenticationFailure?> updateProfile({
    required String displayName,
  }) async {
    try {
      await _repository.updateProfile(displayName: displayName);
      final session = state.session;
      if (session != null) {
        emit(
          state.copyWith(
            session: session.copyWith(displayName: displayName.trim()),
          ),
        );
      }
      return null;
    } on AuthenticationFailure catch (error) {
      return error;
    }
  }

  Future<AuthenticationFailure?> revokeAllSessions() async {
    try {
      await _repository.revokeAllSessions();
      emit(state.copyWith(session: null, status: AuthenticationStatus.success));
      return null;
    } on AuthenticationFailure catch (error) {
      return error;
    }
  }

  Future<AuthenticationFailure?> requestPasswordReset({
    required String email,
  }) async {
    try {
      await _repository.requestPasswordReset(email: email);
      return null;
    } on AuthenticationFailure catch (error) {
      return error;
    }
  }

  Future<AuthenticationFailure?> confirmPasswordReset({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _repository.confirmPasswordReset(
        token: token,
        newPassword: newPassword,
      );
      return null;
    } on AuthenticationFailure catch (error) {
      return error;
    }
  }

  Future<void> _run(Future<AuthSession> Function() action) async {
    emit(
      state.copyWith(status: AuthenticationStatus.loading, errorMessage: null),
    );
    try {
      final session = await action();
      emit(
        state.copyWith(status: AuthenticationStatus.success, session: session),
      );
    } on AuthenticationFailure catch (error) {
      emit(
        state.copyWith(
          status: AuthenticationStatus.error,
          errorMessage: _errorCode(error),
        ),
      );
    }
  }

  String _errorCode(AuthenticationFailure error) => switch (error) {
    AccountAlreadyExistsFailure() => 'account_exists',
    InvalidCredentialsFailure() => 'invalid_credentials',
    InvalidAccountDetailsFailure() => 'invalid_account_details',
    SessionNotFoundFailure() => 'session_missing',
    AuthenticationRemoteFailure() => 'network_unavailable',
  };
}
