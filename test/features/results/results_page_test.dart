import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/authentication/data/authentication_repository.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/models/auth_session.dart';
import 'package:manabi/features/results/data/results_repository.dart';
import 'package:manabi/features/results/models/organizer_exam_results.dart';
import 'package:manabi/features/results/models/result_entry.dart';
import 'package:manabi/features/results/models/student_exam_result.dart';
import 'package:manabi/features/results/view/exam_results_page.dart';

void main() {
  for (final (score, stars) in [(-1.5, 0), (0.0, 0), (12.5, 5)]) {
    testWidgets('written score $score keeps the denominator and omits counts', (
      tester,
    ) async {
      await _mount(tester, AccountRole.student, score, 360);
      expect(find.text('${score.toStringAsFixed(2)}/12.5'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsNWidgets(stars));
      expect(find.text('Answer breakdown'), findsNothing);
    });
  }
  testWidgets(
    'tied ranks retain server order and both actions can be cancelled',
    (tester) async {
      await _mount(tester, AccountRole.organizer, 9, 1200);
      expect(find.byType(Table), findsOneWidget);
      expect(find.text('1'), findsNWidgets(2));
      expect(
        tester.getTopLeft(find.text('Zara')).dy,
        lessThan(tester.getTopLeft(find.text('Ali')).dy),
      );
      for (final label in ['Finalize and release', 'Export results']) {
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(find.text('Zara'), findsOneWidget);
        expect(find.text('Finalize and release'), findsOneWidget);
      }
    },
  );
}

Future<void> _mount(
  WidgetTester tester,
  AccountRole role,
  double score,
  double width,
) async {
  await tester.binding.setSurfaceSize(Size(width, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final auth = AuthenticationCubit(_Auth(role));
  addTearDown(auth.close);
  await auth.restoreSession();
  await tester.pumpWidget(
    UiTheme(
      data: const UiThemeData.paper(),
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: BlocProvider.value(
          value: auth,
          child: RepositoryProvider<ResultsRepository>.value(
            value: _Results(score),
            child: const ExamResultsPage(examId: 'exam'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final class _Auth extends Fake implements AuthenticationRepository {
  _Auth(this.role);
  final AccountRole role;
  @override
  Future<AuthSession?> restoreSession() async => AuthSession(
    userId: 'Zara',
    email: 's@example.test',
    displayName: 'Zara',
    role: role,
    sessionToken: 'session',
  );
}

final class _Results extends Fake implements ResultsRepository {
  _Results(this.score);
  final double score;
  @override
  bool get isServerBacked => true;
  ResultEntry entry(String name) => ResultEntry(
    attemptId: name,
    studentId: name,
    studentDisplayName: name,
    score: score,
    maxScore: 12.5,
    percentage: score * 8,
    correctCount: 0,
    wrongCount: 0,
    unansweredCount: 0,
    rank: 1,
  );
  @override
  Future<StudentExamResult> readForStudent({
    required String studentId,
    required String examId,
    String? attemptId,
  }) async => StudentExamResult.released(
    examId: examId,
    examTitle: 'Written exam ' * 16,
    finalizedAt: null,
    result: entry(studentId),
  );
  @override
  Future<OrganizerExamResults> readForOrganizer({
    required String organizerId,
    required String examId,
  }) async => OrganizerExamResults(
    examId: examId,
    examTitle: 'Written exam',
    released: false,
    attempts: [entry('Zara'), entry('Ali')],
  );
}
