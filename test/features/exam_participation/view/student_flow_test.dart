import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:manabi/features/dashboard/data/dashboard_repository.dart';
import 'package:manabi/features/dashboard/logic/student_progress.dart';
import 'package:manabi/features/dashboard/models/dashboard_data.dart';
import 'package:manabi/features/dashboard/models/dashboard_summary.dart';
import 'package:manabi/features/dashboard/models/student_dashboard_attempt.dart';
import 'package:manabi/features/dashboard/view/dashboard_page.dart';
import 'package:manabi/features/exam_participation/cubit/exam_access_cubit.dart';
import 'package:manabi/features/exam_participation/data/attempt_repository.dart';
import 'package:manabi/features/exam_participation/models/participant_exam.dart';
import 'package:manabi/features/exam_participation/view/exam_code_page.dart';
import 'package:manabi/features/exam_participation/widgets/in_app_exam_pdf_viewer.dart';
import 'package:manabi/features/exam_participation/logic/attempt_rules.dart';

final class _Access extends Fake implements AttemptRepository {
  final codes = <String>[];
  @override
  Future<ParticipantExam> resolveExamCode(String code) async {
    codes.add(code);
    if (code != 'TEST3') throw const AttemptExamUnavailableFailure();
    return const ParticipantExam(
      id: 'exam',
      code: 'TEST3',
      title: 'Math',
      questionCount: 3,
      durationSeconds: 1800,
      practiceEnabled: true,
      practiceAttemptLimit: 2,
    );
  }
}

Widget _app(Widget child, Locale locale) => UiTheme(
  data: const UiThemeData.paper(),
  child: MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: child,
  ),
);

void main() {
  test('a second resolve during loading and completion after disposal are harmless', () async {
    final access = _Access();
    final cubit = ExamAccessCubit(access);
    final first = cubit.resolve('TEST3');
    await cubit.resolve('ignored');
    await cubit.close();
    await first;
    expect(access.codes, ['TEST3']);
  });
  test('local deadlines are inclusive and submitted records stay complete', () {
    final now = DateTime.utc(2030);
    StudentAttemptStatus status(DateTime? deadline, {bool submitted = false}) =>
        studentProgress(
          submitted: submitted,
          expired: false,
          deadline: deadline,
          now: now,
        );
    expect(status(null), StudentAttemptStatus.inProgress);
    expect(status(now), StudentAttemptStatus.timedOut);
    expect(status(now, submitted: true), StudentAttemptStatus.submitted);
  });
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('code retry and practice dismissal in ${locale.languageCode}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final access = _Access();
      await tester.pumpWidget(
        _app(
          RepositoryProvider<AttemptRepository>.value(
            value: access,
            child: const ExamCodePage(),
          ),
          locale,
        ),
      );
      await tester.pumpAndSettle();
      final text = AppLocalizations.of(
        tester.element(find.byType(ExamCodePage)),
      )!;
      expect(find.text(text.enterExamCode), findsOneWidget);
      final field = find.byType(EditableText);
      expect(Directionality.of(tester.element(field)), TextDirection.ltr);
      await tester.enterText(field, 'CLOSED');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text(text.examCodeUnavailable), findsOneWidget);
      expect(find.text('CLOSED'), findsOneWidget);
      await tester.enterText(field, 'TEST3');
      for (final dismiss in [true, false]) {
        await tester.tap(find.text(text.startExam));
        await tester.pumpAndSettle();
        expect(find.text(text.attemptChoice), findsOneWidget);
        expect(find.textContaining(text.practiceLimitLabel), findsOneWidget);
        if (dismiss) {
          await tester.tapAt(const Offset(5, 5));
        } else {
          await tester.tap(find.text(text.cancel));
        }
        await tester.pumpAndSettle();
        expect(find.byType(ExamCodePage), findsOneWidget);
        expect(find.text('TEST3'), findsOneWidget);
      }
      expect(access.codes, ['CLOSED', 'TEST3', 'TEST3']);
    });
  }
  testWidgets(
    'remote history prioritizes resume and never shows sample data after failure',
    (tester) async {
      tester.view.physicalSize = const Size(820, 1500);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repo = _History();
      final cubit = DashboardCubit(repo);
      addTearDown(cubit.close);
      await cubit.load();
      await tester.pumpWidget(
        _app(
          BlocProvider.value(
            value: cubit,
            child: const DashboardPage(
              canManageExams: false,
              isRemoteStudentMode: true,
            ),
          ),
          const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();
      final text = AppLocalizations.of(
        tester.element(find.byType(DashboardPage)),
      )!;
      expect(
        tester.getTopLeft(find.text('Active')).dy,
        lessThan(tester.getTopLeft(find.text('Completed')).dy),
      );
      expect(find.text(text.resultsReleased), findsOneWidget);
      expect(find.text(text.resultPending), findsOneWidget);
      expect(find.text(text.studentAttemptTimedOut), findsOneWidget);
      repo.fail = true;
      await cubit.load();
      await tester.pumpAndSettle();
      expect(find.text('Active'), findsNothing);
      expect(find.text('Number trails'), findsNothing);
      expect(find.text(text.retry), findsOneWidget);
    },
  );
  testWidgets(
    'compact booklet keeps the underlying question, retries and closes',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      tester.view.padding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.reset);
      bool open = true;
      int retries = 0;
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: StatefulBuilder(
              builder: (context, update) => InAppExamPdfViewer(
                visible: open,
                title: 'PDF',
                issue: BookletIssue.invalid,
                onClose: () => update(() => open = false),
                onRetry: () => retries++,
                child: const Text('Question 4'),
              ),
            ),
          ),
          const Locale('en'),
        ),
      );
      await tester.pumpAndSettle();
      final text = AppLocalizations.of(
        tester.element(find.byType(InAppExamPdfViewer)),
      )!;
      final question = tester.element(find.text('Question 4'));
      await tester.tap(find.text(text.retry));
      expect(retries, 1);
      await tester.tap(find.byTooltip(text.minimizeBooklet));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 140));
      expect(tester.getCenter(find.text('PDF')).dy, inExclusiveRange(32, 778));
      await tester.pumpAndSettle();
      expect(find.text(text.bookletInvalid), findsNothing);
      expect(tester.getCenter(find.byTooltip(text.expandBooklet)).dy, 778);
      final surface = find
          .ancestor(of: find.text('PDF'), matching: find.byType(Material))
          .first;
      expect(tester.getBottomLeft(surface).dy, greaterThanOrEqualTo(844));
      await tester.tap(find.byTooltip(text.expandBooklet));
      await tester.pumpAndSettle();
      expect(find.text(text.bookletInvalid), findsOneWidget);
      await tester.tap(find.byTooltip(text.closeBooklet));
      await tester.pumpAndSettle();
      expect(open, false);
      expect(tester.element(find.text('Question 4')), same(question));
    },
  );
}

class _History implements DashboardRepository {
  bool fail = false;
  @override
  Future<DashboardData> readDashboard() async {
    if (fail) throw Exception('offline');
    final start = DateTime.utc(2030);
    StudentDashboardAttempt item(String title, StudentAttemptStatus status) =>
        StudentDashboardAttempt(
          id: title,
          examId: title,
          title: title,
          publicCode: title,
          type: StudentExamType.multipleChoice,
          status: status,
          startedAt: start,
          deadlineAt: start.add(const Duration(minutes: 30)),
          opensAt: start,
          closesAt: start.add(const Duration(hours: 1)),
          questionCount: 3,
          resultReleased: status == StudentAttemptStatus.submitted,
        );
    return DashboardData(
      summary: const DashboardSummary(
        examCount: 3,
        participantCount: 0,
        storageUsedPercent: 0,
      ),
      exams: const [],
      studentAttempts: [
        item('Completed', StudentAttemptStatus.submitted),
        item('Active', StudentAttemptStatus.inProgress),
        item('Expired', StudentAttemptStatus.timedOut),
      ],
    );
  }
}
