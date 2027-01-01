import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/authentication/data/authentication_repository.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/models/auth_session.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/features/subscription/data/local_subscription_repository.dart';
import 'package:manabi/features/subscription/models/quota_snapshot.dart';
import 'package:manabi/features/subscription/models/subscription_plan.dart';
import 'package:manabi/features/subscription/view/subscription_page.dart';

void main() {
  testWidgets('students cannot load subscription details', (tester) async {
    final repo = _Repo();
    final text = await _open(tester, repo, 'en', role: AccountRole.student);
    expect(find.text(text.accessDeniedTitle), findsOneWidget);
    expect(repo.reads, 0);
  });
  testWidgets('failure keeps the saved plan and pending selection for retry', (
    tester,
  ) async {
    final repo = _Repo()
      ..local = true
      ..reject = true;
    final text = await _open(tester, repo, 'en');
    await tester.tap(find.byType(UiSelect));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text.annualPlan).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text.savePlan));
    await tester.pumpAndSettle();
    expect(find.text(text.planSaveFailed), findsOneWidget);
    expect(find.text(text.freePlan), findsOneWidget);
    expect(tester.widget<UiSelect>(find.byType(UiSelect)).value, 'annual');
    expect(repo.plan, SubscriptionPlan.free);
    repo.reject = false;
    await tester.tap(find.text(text.savePlan));
    await tester.pumpAndSettle();
    expect(repo.plan, SubscriptionPlan.annual);
    expect(find.text(text.planSaveFailed), findsNothing);
    expect(find.text(text.freePlan), findsNothing);
  });
  for (final status in EntitlementStatus.values) {
    testWidgets('managed ${status.name} is read-only after service recovery', (
      tester,
    ) async {
      final repo = _Repo()
        ..offline = true
        ..status = status;
      final text = await _open(tester, repo, 'en');
      expect(find.text(text.subscriptionUnavailable), findsOneWidget);
      repo.offline = false;
      await tester.tap(find.text(text.retry));
      await tester.pumpAndSettle();
      expect(
        find.text(switch (status) {
          EntitlementStatus.active => text.entitlementActive,
          EntitlementStatus.cancelled => text.entitlementCancelled,
          EntitlementStatus.expired => text.entitlementExpired,
          EntitlementStatus.upcoming => text.entitlementUpcoming,
        }),
        findsOneWidget,
      );
      expect(find.text(text.byteQuota), findsOneWidget);
      expect(find.byType(UiSelect), findsNothing);
      expect(find.text(text.savePlan), findsNothing);
    });
  }

  for (final language in ['en', 'fa']) {
    testWidgets('managed quota, retry and no plan controls in $language', (
      tester,
    ) async {
      final repo = _Repo()..missing = true;
      final text = await _open(tester, repo, language);
      expect(find.text(text.noSubscription), findsOneWidget);
      expect(find.byType(UiSelect), findsNothing);
      repo.missing = false;
      await tester.tap(find.text(text.retry));
      await tester.pumpAndSettle();
      expect(find.text(text.entitlementExpired), findsOneWidget);
      expect(find.text(text.managedSubscription), findsOneWidget);
      expect(find.text(text.publicationQuota), findsOneWidget);
      expect(find.text('12 / 10'), findsOneWidget);
      expect(find.text('0 / 0'), findsOneWidget);
      expect(find.text(text.limitReached), findsNWidgets(2));
      expect(find.byType(UiSelect), findsNothing);
      expect(find.text(text.savePlan), findsNothing);
      expect(find.text(text.annualPlan), findsNothing);
    });
  }
  testWidgets('local selector and save remain accessible', (tester) async {
    final repo = _Repo()..local = true;
    final text = await _open(tester, repo, 'en');
    expect(find.byType(UiSelect), findsOneWidget);
    expect(find.text(text.savePlan), findsOneWidget);
    expect(find.text(text.managedSubscription), findsNothing);
    await tester.tap(find.byType(UiSelect));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text.monthlyPlan).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text.savePlan));
    await tester.pumpAndSettle();
    expect(repo.plan, SubscriptionPlan.monthly);
  });
}

Future<AppLocalizations> _open(
  WidgetTester tester,
  _Repo repo,
  String language, {
  AccountRole role = AccountRole.organizer,
}) async {
  tester.view.physicalSize = const Size(390, 1024);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = AuthenticationCubit(_Auth(role));
  addTearDown(auth.close);
  await auth.restoreSession();
  await tester.pumpWidget(
    RepositoryProvider<SubscriptionRepository>.value(
      value: repo,
      child: BlocProvider.value(
        value: auth,
        child: UiTheme(
          data: const UiThemeData.paper(),
          child: MaterialApp(
            locale: Locale(language),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const SubscriptionPage(),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(SubscriptionPage)))!;
}

final class _Repo implements SubscriptionRepository {
  int reads = 0;
  bool reject = false;
  bool offline = false;
  EntitlementStatus status = EntitlementStatus.expired;
  bool missing = false;
  bool local = false;
  SubscriptionPlan plan = SubscriptionPlan.free;
  @override
  Future<QuotaSnapshot> readQuota({required String ownerId}) async {
    reads++;
    if (offline) throw const SubscriptionRemoteFailure('internal_error');
    if (missing) {
      throw const SubscriptionRemoteFailure('subscription_not_found');
    }
    return QuotaSnapshot(
      plan: local ? plan : null,
      period: local
          ? null
          : (
              start: DateTime.utc(
                status == EntitlementStatus.upcoming ? 2200 : 2020,
              ),
              end: DateTime.utc(
                status == EntitlementStatus.expired ? 2021 : 2300,
              ),
              status: status == EntitlementStatus.cancelled
                  ? status
                  : EntitlementStatus.active,
              publications: 12,
              publicationLimit: 10,
            ),
      activeExams: 2,
      activeExamLimit: 5,
      participants: 20,
      participantLimit: 500,
      storageBytes: 0,
      storageLimitBytes: local ? 100 : 0,
    );
  }

  @override
  Future<void> selectPlan({
    required String ownerId,
    required SubscriptionPlan plan,
  }) async {
    if (reject) throw StateError('write failed');
    this.plan = plan;
  }
}

final class _Auth extends Fake implements AuthenticationRepository {
  _Auth(this.role);
  final AccountRole role;
  @override
  Future<AuthSession?> restoreSession() async => AuthSession(
    userId: 'owner',
    email: 'owner@example.test',
    displayName: 'Owner',
    role: role,
    sessionToken: 'fixture',
  );
}
