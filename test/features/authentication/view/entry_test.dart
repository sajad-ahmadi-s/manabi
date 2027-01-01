import 'dart:async';

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:manabi/features/authentication/widgets/account_action.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/authentication/data/authentication_repository.dart';
import 'package:manabi/features/authentication/logic/account_input.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/models/auth_session.dart';
import 'package:manabi/features/authentication/view/access_denied_page.dart';
import 'package:manabi/features/authentication/view/authentication_page.dart';
import 'package:manabi/features/demo/logic/classroom.dart';

final class _Accounts extends Fake implements AuthenticationRepository {
  AuthSession? session;
  final pending = Completer<AuthSession>();
  int registrations = 0;
  int resets = 0;
  int confirmations = 0;
  int revoked = 0;
  int signedOut = 0;
  String? name;
  AccountRole? role;
  @override
  Future<AuthSession?> restoreSession() async => session;
  @override
  Future<AuthSession> register({
    required String email,
    required String password,
    required AccountRole role,
    String displayName = '',
  }) {
    registrations++;
    name = displayName;
    this.role = role;
    return pending.future;
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    if (++resets == 1) throw const AuthenticationRemoteFailure();
  }

  @override
  Future<void> confirmPasswordReset({
    required String token,
    required String newPassword,
  }) async {
    expect(token, 'fixture-token');
    if (++confirmations == 1) throw const InvalidAccountDetailsFailure();
  }

  @override
  Future<void> updateProfile({required String displayName}) async {
    if (displayName == 'expired') throw const SessionNotFoundFailure();
    name = displayName;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    if (currentPassword != 'correct') throw const InvalidCredentialsFailure();
  }

  @override
  Future<void> signOut() async {
    signedOut++;
  }

  @override
  Future<void> revokeAllSessions() async {
    revoked++;
  }
}

void main() {
  late _Accounts accounts;
  late AuthenticationCubit auth;
  Future<void> open(
    WidgetTester tester, {
    bool signedIn = false,
    String language = 'en',
  }) async {
    accounts = _Accounts();
    if (signedIn) accounts.session = classroomSession(AccountRole.student);
    auth = AuthenticationCubit(accounts);
    addTearDown(auth.close);
    await auth.restoreSession();
    await tester.pumpWidget(
      BlocProvider.value(
        value: auth,
        child: UiTheme(
          data: const UiThemeData.paper(),
          child: MaterialApp(
            locale: Locale(language),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AuthenticationPage(),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final target = find.text(label).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  Finder field(int i) => find.byType(EditableText).at(i);
  Finder dialogField(int i) => find
      .descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(EditableText),
      )
      .at(i);

  test('input checks support Persian, length and email boundaries', () {
    expect(validNewPassword('عبور۱۲۳۴۵۶۷۸۹'), isTrue);
    expect(validNewPassword('password 1234'), isFalse);
    expect(validNewPassword('short1'), isFalse);
    expect(validNewPassword('a' * 128 + '0'), isFalse);
    expect(validDisplayName(' '), isFalse);
    expect(validDisplayName('م' * 120), isTrue);
    expect(validDisplayName('م' * 121), isFalse);
    expect(validAccountEmail('student@example.test'), isTrue);
    expect(validAccountEmail('a@@b'), isFalse);
  });

  test('reset accepts a raw token or one token from a reset link', () {
    expect(passwordResetToken('  fixture-token '), 'fixture-token');
    expect(
      passwordResetToken('https://example.test/reset-password?token=abc%3D'),
      'abc=',
    );
    expect(
      passwordResetToken('https://example.test/reset-password?token='),
      isNull,
    );
    expect(
      passwordResetToken('https://example.test/reset-password?token=a&token=b'),
      isNull,
    );
    expect(passwordResetToken('https://example.test/other?token=abc'), isNull);
  });

  testWidgets('keyboard selects registration and returns to sign-in', (
    tester,
  ) async {
    await open(tester);
    final choice = find.byType(UiSegmentedChoice);
    Focus.of(
      tester.element(
        find.ancestor(of: choice, matching: find.byType(ExcludeFocus)).first,
      ),
    ).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(choice, findsNWidgets(2));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(choice, findsOneWidget);
  });

  testWidgets(
    'segmented entry preserves drafts and role, keyboard submits only once',
    (tester) async {
      await open(tester);
      expect(find.text('Welcome to Manabi'), findsOneWidget);
      expect(find.byType(UiSegmentedChoice), findsOneWidget);
      await tester.enterText(field(0), 'student@example.test');
      await tap(tester, 'Create account');
      await tester.enterText(field(0), 'Rowan');
      await tester.enterText(field(1), 'teacher@example.test');
      await tester.enterText(field(2), 'examplePass123');
      await tap(tester, 'Organizer');
      await tap(tester, 'Sign in');
      expect(find.text('student@example.test'), findsOneWidget);
      await tap(tester, 'Create account');
      expect(find.text('teacher@example.test'), findsOneWidget);
      expect(
        tester.widget<EditableText>(field(2)).autofillHints,
        contains(AutofillHints.newPassword),
      );
      await tester.showKeyboard(field(2));
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await auth.register(
        email: 'teacher@example.test',
        password: 'examplePass123',
        role: AccountRole.student,
      );
      await tester.pump();
      expect(accounts.registrations, 1);
      expect(accounts.role, AccountRole.organizer);
      expect(accounts.name, 'Rowan');
      expect(
        tester
            .widget<UiSegmentedChoice>(find.byType(UiSegmentedChoice).first)
            .enabled,
        isFalse,
      );
      accounts.pending.completeError(const AccountAlreadyExistsFailure());
      await tester.pumpAndSettle();
      expect(
        find.text('An account with this email already exists.'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<UiSegmentedChoice>(find.byType(UiSegmentedChoice).last)
            .value,
        'organizer',
      );
      expect(
        tester.widget<EditableText>(field(2)).controller.text,
        'examplePass123',
      );
    },
  );

  testWidgets(
    'recovery handles invalid email, network retry, rejected token and completion',
    (tester) async {
      await open(tester);
      await tap(tester, 'Forgot password?');
      await tap(tester, 'Send reset link');
      expect(accounts.resets, 0);
      await tester.enterText(dialogField(0), 'student@example.test');
      await tap(tester, 'Send reset link');
      expect(
        find.text('We could not reach the server. Please try again.'),
        findsOneWidget,
      );
      await tap(tester, 'Send reset link');
      expect(
        find.text('Paste the link or token from your email.'),
        findsOneWidget,
      );
      await tester.enterText(
        dialogField(0),
        'https://example.test/reset-password?token=fixture-token',
      );
      await tester.enterText(dialogField(1), 'examplePass123');
      expect(tester.widget<EditableText>(dialogField(0)).obscureText, isTrue);
      await tap(tester, 'Reset password');
      expect(
        find.text('Check your reset token and new password, then try again.'),
        findsOneWidget,
      );
      await tap(tester, 'Reset password');
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Password reset completed.'), findsOneWidget);
      expect(accounts.confirmations, 2);
    },
  );

  testWidgets(
    'profile changes keep account open and revoke requires confirmation',
    (tester) async {
      await open(tester, signedIn: true);
      await tap(tester, 'Edit profile');
      await tester.enterText(dialogField(0), 'New name');
      await tap(tester, 'Edit profile');
      expect(find.text('New name'), findsOneWidget);
      await tap(tester, 'Sign out all sessions');
      await tap(tester, 'Cancel');
      expect(accounts.revoked, 0);
      await tap(tester, 'Sign out all sessions');
      await tap(tester, 'Confirm');
      expect(accounts.revoked, 1);
      expect(accounts.signedOut, 0);
      expect(auth.state.session, isNull);
    },
  );

  testWidgets('wrong password can be corrected before signing out', (
    tester,
  ) async {
    await open(tester, signedIn: true);
    await tap(tester, 'Change password');
    await tester.enterText(dialogField(0), 'wrong');
    await tester.enterText(dialogField(1), 'examplePass123');
    await tap(tester, 'Change password');
    expect(find.text('The current password is incorrect.'), findsOneWidget);
    await tester.enterText(dialogField(0), 'correct');
    await tap(tester, 'Change password');
    expect(accounts.signedOut, 1);
    expect(auth.state.session, isNull);
  });

  testWidgets('expired profile clears session', (tester) async {
    await open(tester, signedIn: true);
    await auth.updateProfile(displayName: 'expired');
    await tester.pumpAndSettle();
    expect(auth.state.session, isNull);
    expect(accounts.signedOut, 1);
  });

  testWidgets('access denied returns to root without exposing previous route', (
    tester,
  ) async {
    await open(tester, signedIn: true);
    Navigator.of(
      tester.element(find.byType(AuthenticationPage)),
    ).push(MaterialPageRoute<void>(builder: (_) => const AccessDeniedPage()));
    await tester.pumpAndSettle();
    await tap(tester, 'Back to dashboard');
    expect(find.text('Open'), findsOneWidget);
    expect(find.byType(AuthenticationPage), findsNothing);
    expect(accounts.signedOut, 0);
  });

  testWidgets('Persian entry and registration scroll at 200 percent text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, language: 'fa');
    final segmented = find.byType(UiSegmentedChoice);
    expect(Directionality.of(tester.element(segmented)), TextDirection.rtl);
    await tap(
      tester,
      tester.widget<UiSegmentedChoice>(segmented).options.last.label,
    );
    expect(segmented, findsNWidgets(2));
    await tester.ensureVisible(find.byType(AccountAction));
    await tester.pumpAndSettle();
    expect(find.byType(AccountAction).hitTestable(), findsOneWidget);
  });
}
