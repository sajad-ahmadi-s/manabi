import 'package:manabi/features/authentication/logic/account_input.dart';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:manabi/features/authentication/data/authentication_repository.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/models/auth_session.dart';

part 'authentication_state.dart';
part 'authentication_cubit.mapper.dart';

final class AuthenticationCubit extends Cubit<AuthenticationState> {
  AuthenticationCubit(this._repository) : super(const AuthenticationState());

  AuthenticationCubit.localDemo(
    LocalAuthenticationRepository repository,
    AuthSession session,
  ) : _repository = repository,
      super(
        AuthenticationState(
          status: AuthenticationStatus.success,
          session: session,
        ),
      );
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
      if (isClosed || request != _restoreRequest) return;
      emit(
        state.copyWith(status: AuthenticationStatus.success, session: session),
      );
    } on AuthenticationFailure catch (error) {
      if (isClosed || request != _restoreRequest) return;
      emit(
        state.copyWith(
          status: AuthenticationStatus.error,
          session: error is AuthenticationRemoteFailure ? state.session : null,
          errorMessage: _errorCode(error),
        ),
      );
    }
  }

  void clearEntryError() {
    if (state.status == AuthenticationStatus.error && state.session == null) {
      emit(
        state.copyWith(
          status: AuthenticationStatus.success,
          errorMessage: null,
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
    String displayName = '',
  }) async {
    if (state.status == AuthenticationStatus.loading) return;
    if (displayName.trim().isNotEmpty && !validDisplayName(displayName)) {
      emit(
        state.copyWith(
          status: AuthenticationStatus.error,
          errorMessage: 'invalid_name',
        ),
      );
      return;
    }
    if (!validAccountEmail(email) || !validNewPassword(password)) {
      emit(
        state.copyWith(
          status: AuthenticationStatus.error,
          errorMessage: 'invalid_account_details',
        ),
      );
      return;
    }
    await _run(
      () => _repository.register(
        email: email,
        password: password,
        role: role,
        displayName: displayName.trim(),
      ),
    );
  }

  Future<void> signOut() async {
    ++_restoreRequest;
    try {
      await _repository.signOut();
      if (isClosed) return;
      emit(state.copyWith(session: null, status: AuthenticationStatus.success));
    } on AuthenticationFailure catch (error) {
      if (isClosed) return;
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
    } on SessionNotFoundFailure catch (error) {
      if (!isClosed) await signOut();
      return error;
    } on AuthenticationFailure catch (error) {
      return error;
    }
  }

  Future<AuthenticationFailure?> updateProfile({
    required String displayName,
  }) async {
    if (!validDisplayName(displayName)) {
      return const InvalidAccountDetailsFailure();
    }
    try {
      await _repository.updateProfile(displayName: displayName);
      if (isClosed) return null;
      final session = state.session;
      if (session != null) {
        emit(
          state.copyWith(
            session: session.copyWith(displayName: displayName.trim()),
          ),
        );
      }
      return null;
    } on SessionNotFoundFailure catch (error) {
      if (!isClosed) await signOut();
      return error;
    } on AuthenticationFailure catch (error) {
      return error;
    }
  }

  Future<AuthenticationFailure?> revokeAllSessions() async {
    try {
      await _repository.revokeAllSessions();
      if (isClosed) return null;
      ++_restoreRequest;
      emit(state.copyWith(session: null, status: AuthenticationStatus.success));
      return null;
    } on SessionNotFoundFailure catch (error) {
      if (!isClosed) await signOut();
      return error;
    } on AuthenticationFailure catch (error) {
      return error;
    }
  }

  Future<AuthenticationFailure?> requestPasswordReset({
    required String email,
  }) async {
    if (!validAccountEmail(email)) return const InvalidAccountDetailsFailure();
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
    final resetToken = passwordResetToken(token);
    if (resetToken == null || !validNewPassword(newPassword)) {
      return const InvalidAccountDetailsFailure();
    }
    try {
      await _repository.confirmPasswordReset(
        token: resetToken,
        newPassword: newPassword,
      );
      return null;
    } on AuthenticationFailure catch (error) {
      return error;
    }
  }

  Future<void> _run(Future<AuthSession> Function() action) async {
    if (state.status == AuthenticationStatus.loading) return;
    ++_restoreRequest;
    emit(
      state.copyWith(status: AuthenticationStatus.loading, errorMessage: null),
    );
    try {
      final session = await action();
      if (isClosed) return;
      emit(
        state.copyWith(status: AuthenticationStatus.success, session: session),
      );
    } on AuthenticationFailure catch (error) {
      if (isClosed) return;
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
