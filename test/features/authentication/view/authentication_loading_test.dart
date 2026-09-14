import 'dart:async';

import 'package:azmoon_saz/app/app.dart';
import 'package:azmoon_saz/app/widgets/app_action.dart';
import 'package:azmoon_saz/features/authentication/cubit/authentication_cubit.dart';
import 'package:azmoon_saz/features/authentication/data/authentication_repository.dart';
import 'package:azmoon_saz/features/authentication/models/account_role.dart';
import 'package:azmoon_saz/features/authentication/models/auth_session.dart';
import 'package:azmoon_saz/features/authentication/view/authentication_page.dart';
import 'package:azmoon_saz/features/settings/cubit/settings_cubit.dart';
import 'package:azmoon_saz/features/settings/data/settings_repository.dart';
import 'package:azmoon_saz/features/settings/models/app_color_scheme.dart';
import 'package:azmoon_saz/features/settings/models/app_locale.dart';
import 'package:azmoon_saz/features/settings/models/app_theme_mode.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('keeps the account scaffold while a form submission is pending', (
    tester,
  ) async {
    final repository = _PendingAuthenticationRepository();
    final authenticationCubit = AuthenticationCubit(repository);
    final settingsCubit = SettingsCubit(_SettingsRepository());
    addTearDown(authenticationCubit.close);
    addTearDown(settingsCubit.close);

    await authenticationCubit.restoreSession();
    await tester.pumpWidget(
      BlocProvider.value(
        value: settingsCubit,
        child: BlocProvider.value(
          value: authenticationCubit,
          child: AzmoonSazApp(authenticationCubit: authenticationCubit),
        ),
      ),
    );
    await tester.pumpAndSettle();

    unawaited(
      authenticationCubit.register(
        email: 'organizer@example.com',
        password: 'AsecurePassword123',
        role: AccountRole.organizer,
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(authenticationCubit.state.status, AuthenticationStatus.loading);
    expect(find.byType(AuthenticationPage), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsWidgets);
  });

  testWidgets('shows a progress indicator inside a loading action', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppAction(label: 'Submit', isLoading: true, onPressed: () {}),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);
  });
}

final class _PendingAuthenticationRepository
    implements AuthenticationRepository {
  final _registration = Completer<AuthSession>();

  @override
  Future<AuthSession?> restoreSession() async => null;

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) => _registration.future;

  @override
  Future<AuthSession> register({
    required String email,
    required String password,
    required AccountRole role,
  }) => _registration.future;

  @override
  Future<void> signOut() async {}

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {}

  @override
  Future<void> updateProfile({required String displayName}) async {}

  @override
  Future<void> revokeAllSessions() async {}

  @override
  Future<void> requestPasswordReset({required String email}) async {}

  @override
  Future<void> confirmPasswordReset({
    required String token,
    required String newPassword,
  }) async {}
}

final class _SettingsRepository implements SettingsRepository {
  @override
  Future<SettingsSnapshot> read() async => const SettingsSnapshot(
    locale: AppLocale.fa,
    themeMode: AppThemeMode.system,
    colorScheme: AppColorScheme.paper,
  );

  @override
  Future<void> saveColorScheme(AppColorScheme colorScheme) async {}

  @override
  Future<void> saveLocale(AppLocale locale) async {}

  @override
  Future<void> saveThemeMode(AppThemeMode themeMode) async {}
}
