import 'package:manabi/app/widgets/app_page_choice.dart';

import 'dart:async';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/authentication/data/authentication_repository.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/models/auth_session.dart';
import 'package:manabi/features/exam_participation/data/attempt_repository.dart';
import 'package:manabi/features/exam_participation/models/attempt_record.dart';
import 'package:manabi/features/exam_participation/view/exam_participation_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

Future<AppLocalizations> _mount(
  WidgetTester tester,
  AttemptRepository attempts, {
  bool practice = false,
  bool phone = false,
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = phone
      ? const Size(390, 844)
      : const Size(1200, 1100);
  if (phone) tester.view.padding = const FakeViewPadding(bottom: 34, top: 54);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = AuthenticationCubit(_Auth());
  addTearDown(auth.close);
  await auth.restoreSession();

  await tester.pumpWidget(
    UiTheme(
      data: const UiThemeData.paper(),
      child: MaterialApp(
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        initialRoute: '/exam',
        routes: {
          '/': (_) => const Scaffold(body: Text('Dashboard fixture')),
          '/exam': (_) => BlocProvider.value(
            value: auth,
            child: RepositoryProvider<AttemptRepository>.value(
              value: attempts,
              child: ExamParticipationPage(
                practice: practice,
                examId: 'exam',
                questionCount: 5,
              ),
            ),
          ),
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
  return AppLocalizations.of(
    tester.element(find.byType(ExamParticipationPage)),
  )!;
}

final class _AtLimit extends Fake implements AttemptRepository {
  @override
  bool get isServerBacked => true;
  @override
  Future<AttemptRecord> startOrRestore({
    required String ownerId,
    required String examId,
    required Duration duration,
    bool practice = false,
  }) async => throw const ParticipantQuotaFailure();
}

void main() {
  final footer = find.byKey(const ValueKey('attempt-submit-panel'));
  testWidgets(
    'submit surface fills the bottom and meets the minimized booklet',
    (tester) async {
      final text = await _mount(tester, _Attempts(null), phone: true);
      expect(tester.getRect(footer).bottom, 844);
      expect(tester.getRect(footer).width, 390);
      expect(
        tester.getRect(find.text(text.submitAttempt)).bottom,
        lessThan(810),
      );
      final initialButtonY = tester.getCenter(find.text(text.submitAttempt)).dy;
      await tester.tap(find.text(text.openBooklet));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(text.minimizeBooklet));
      await tester.pump();
      expect(
        tester.getCenter(find.text(text.submitAttempt)).dy,
        initialButtonY,
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(footer).bottom, 746);
      expect(
        tester.getCenter(find.text(text.submitAttempt)).dy,
        initialButtonY - 64,
      );
      await tester.tap(find.byTooltip(text.closeBooklet));
      await tester.pumpAndSettle();
      expect(tester.getRect(footer).bottom, 844);
      expect(
        tester.getCenter(find.text(text.submitAttempt)).dy,
        initialButtonY,
      );
    },
  );
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('expired exam returns to dashboard in ${locale.languageCode}', (
      tester,
    ) async {
      final text = await _mount(
        tester,
        _Attempts(null, expired: true),
        locale: locale,
        phone: true,
      );
      expect(find.text(text.examEnded), findsOneWidget);
      expect(find.text(text.submitAttempt), findsNothing);
      expect(find.textContaining(text.answeredCount), findsOneWidget);
      expect(tester.getRect(footer).bottom, 844);
      await tester.tap(find.text(text.backToDashboard));
      await tester.pumpAndSettle();
      expect(find.text('Dashboard fixture'), findsOneWidget);
    });
  }
  for (final locale in AppLocalizations.supportedLocales) {
    for (final practice in [true, false]) {
      testWidgets(
        'quota message stays specific to practice=$practice in ${locale.languageCode}',
        (tester) async {
          final text = await _mount(
            tester,
            _AtLimit(),
            practice: practice,
            locale: locale,
          );
          final message = practice
              ? text.practiceLimitReached
              : text.participantQuotaReached;
          expect(find.text(message), findsOneWidget);
          expect(find.text(text.submitAttempt), findsNothing);
          await tester.tap(find.text(text.retry));
          await tester.pumpAndSettle();
          expect(find.text(message), findsOneWidget);
        },
      );
    }
  }
  testWidgets('failed reconciliation offers retry and keeps the same attempt', (
    tester,
  ) async {
    final attempts = _Attempts(null);
    final text = await _mount(tester, attempts);
    await tester.tap(find.text(text.demoOptionA));
    await tester.pump();
    attempts.save.completeError(const AttemptRemoteFailure());
    await tester.pumpAndSettle();
    expect(find.text(text.attemptRestoreRetry), findsOneWidget);
    expect(find.text(text.submitAttempt), findsNothing);
    await tester.tap(find.text(text.retry));
    await tester.pumpAndSettle();
    expect(attempts.reads, ['id', 'id']);
    expect(find.text(text.submitAttempt), findsOneWidget);
    expect(find.text(text.attemptRestoreRetry), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final previous in <int?>[null, 1]) {
    testWidgets('late rejection on 4 preserves 5 (previous $previous)', (
      tester,
    ) async {
      final attempts = _Attempts(previous);
      final text = await _mount(tester, attempts);
      final chips = find.byType(AppPageChoice);
      await tester.tap(chips.at(3));
      await tester.pump();
      await tester.tap(find.text(text.demoOptionA));
      await tester.pump();
      expect(attempts.question, 4);
      expect(find.text(text.savingChoice), findsOneWidget);
      await tester.tap(chips.at(4));
      await tester.pump();
      attempts.save.completeError(const AttemptExamUnavailableFailure());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      bool selected(String label) => tester
          .widget<Semantics>(
            find.byWidgetPredicate(
              (w) =>
                  w is Semantics &&
                  w.properties.label == label &&
                  w.properties.selected != null,
            ),
          )
          .properties
          .selected!;
      expect(selected(text.demoOptionD), isTrue);
      expect(find.textContaining(text.unconfirmedChoice), findsOneWidget);
      await tester.tap(chips.at(3));
      await tester.pump();
      expect(selected(text.demoOptionA), isFalse);
      expect(selected(text.demoOptionB), previous != null);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}

final class _Auth extends Fake implements AuthenticationRepository {
  @override
  Future<AuthSession?> restoreSession() async => const AuthSession(
    userId: 'student',
    email: 's@example.test',
    displayName: 'Student',
    role: AccountRole.student,
    sessionToken: 'session',
  );
}

final class _Attempts extends Fake implements AttemptRepository {
  _Attempts(this.previous, {this.expired = false});
  final bool expired;
  final int? previous;
  final save = Completer<AttemptRecord>();
  int? question;
  final reads = <String>[];
  @override
  Future<AttemptRecord?> read({required String attemptId}) async {
    reads.add(attemptId);
    if (reads.length == 1) throw const AttemptRemoteFailure();
    return AttemptRecord(
      id: attemptId,
      examId: 'exam',
      deadlineAt: DateTime.now().add(const Duration(minutes: 5)),
      status: AttemptStatus.inProgress,
      revision: 3,
      answers: const {1: 0, 5: 3},
    );
  }

  @override
  bool get isServerBacked => false;
  @override
  Future<AttemptRecord> startOrRestore({
    required String ownerId,
    required String examId,
    required Duration duration,
    bool practice = false,
  }) async => AttemptRecord(
    id: 'id',
    examId: examId,
    deadlineAt: DateTime.now().add(expired ? -duration : duration),
    status: expired ? AttemptStatus.timedOut : AttemptStatus.inProgress,
    revision: 2,
    answers: {4: ?previous, 5: 3},
  );
  @override
  Future<AttemptRecord> saveAnswer({
    required String attemptId,
    required int question,
    required int option,
    required int expectedRevision,
  }) {
    this.question = question;
    return save.future;
  }
}
