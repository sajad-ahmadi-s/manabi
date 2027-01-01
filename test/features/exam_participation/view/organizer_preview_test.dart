import 'package:manabi/app/widgets/app_page_choice.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/core/network/azmoon_saz_api.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/authentication/data/authentication_repository.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/models/auth_session.dart';
import 'package:manabi/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:manabi/features/dashboard/data/remote_dashboard_repository.dart';
import 'package:manabi/features/dashboard/view/dashboard_page.dart';
import 'package:manabi/features/exam_creation/data/local_file_storage_repository.dart';
import 'package:manabi/features/exam_creation/data/remote_file_storage_repository.dart';
import 'package:manabi/features/exam_creation/models/exam_creation_type.dart';
import 'package:manabi/features/exam_creation/view/exam_review_page.dart';
import 'package:manabi/features/exam_participation/cubit/participation_cubit.dart';
import 'package:manabi/features/exam_participation/data/attempt_repository.dart';
import 'package:manabi/features/exam_participation/data/remote_attempt_repository.dart';
import 'package:manabi/features/exam_participation/logic/attempt_rules.dart';
import 'package:manabi/features/exam_participation/view/exam_participation_page.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

// Advance route animations without waiting for unrelated repeating frames.
Future<void> _pumpTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

Future<void> _waitForBooklet(WidgetTester tester) async {
  final cubit = tester
      .element(find.byType(Scaffold).last)
      .read<ParticipationCubit>();
  for (var i = 0; i < 20 && cubit.state.bookletLoading; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 5)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  expect(cubit.state.bookletLoading, isFalse);
  await tester.pump();
}

void main() {
  for (final lifecycle in ['draft', 'scheduled', 'written']) {
    testWidgets(
      '$lifecycle preview twice returns to origin without student or result requests',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 1400);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final adapter = _BookletAdapter()..written = lifecycle == 'written';
        final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
          ..httpClientAdapter = adapter;
        addTearDown(dio.close);
        final api = AzmoonSazApi(dio);
        final auth = AuthenticationCubit(_Auth());
        final dashboard = DashboardCubit(
          RemoteDashboardRepository(api: api, ownerId: 'owner'),
        );
        addTearDown(auth.close);
        addTearDown(dashboard.close);
        await auth.restoreSession();
        if (lifecycle != 'draft') {
          await tester.runAsync(dashboard.load);
        }
        final origin = lifecycle == 'draft'
            ? const ExamReviewPage(
                examId: 'exam',
                title: 'Draft',
                type: ExamCreationType.multipleChoice,
                questionCount: 5,
                durationMinutes: 10,
                bookletFileId: 'file',
              )
            : const DashboardPage();
        await tester.pumpWidget(
          MultiRepositoryProvider(
            providers: [
              RepositoryProvider<AttemptRepository>.value(
                value: RemoteAttemptRepository(api),
              ),
              RepositoryProvider<FileStorageRepository>.value(
                value: RemoteFileStorageRepository(api),
              ),
            ],
            child: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: auth),
                BlocProvider.value(value: dashboard),
              ],
              child: UiTheme(
                data: const UiThemeData.paper(),
                child: MaterialApp(
                  locale: const Locale('en'),
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  home: origin,
                ),
              ),
            ),
          ),
        );
        await _pumpTransition(tester);
        final text = AppLocalizations.of(
          tester.element(find.byWidget(origin)),
        )!;
        for (var i = 0; i < 2; i++) {
          adapter.status = i == 0 ? 403 : 404;
          await tester.ensureVisible(find.text(text.previewExam));
          await tester.tap(find.text(text.previewExam));
          await _pumpTransition(tester);
          expect(find.text(text.previewNotice), findsOneWidget);
          if (adapter.written) {
            expect(find.text(text.writtenPreviewInstructions), findsOneWidget);
            expect(find.byType(AppPageChoice), findsNothing);
            expect(find.text(text.submitDescriptiveAnswers), findsNothing);
          } else {
            expect(
              tester
                  .widget<AppPageChoice>(find.byType(AppPageChoice).first)
                  .answered,
              isFalse,
            );
            await tester.tap(find.text(text.demoOptionA));
            await _pumpTransition(tester);
            expect(
              tester
                  .widget<AppPageChoice>(find.byType(AppPageChoice).first)
                  .answered,
              isTrue,
            );
          }
          await tester.tap(find.text(text.openBooklet));
          await _pumpTransition(tester);
          await _waitForBooklet(tester);
          expect(
            find.text(i == 0 ? text.bookletDenied : text.bookletMissing),
            findsOneWidget,
          );
          adapter.status = 503;
          await tester.tap(find.text(text.retry));
          await _pumpTransition(tester);
          await _waitForBooklet(tester);
          expect(find.text(text.bookletUnavailable), findsOneWidget);
          await tester.tap(find.byTooltip(text.closeBooklet));
          await _pumpTransition(tester);
          await tester.tap(find.text(text.finishPreview));
          await _pumpTransition(tester);
          expect(find.byWidget(origin), findsOneWidget);
          expect(find.byType(ExamParticipationPage), findsNothing);
        }
        expect(adapter.requests, [
          if (lifecycle != 'draft') ...[
            'GET /v1/exams',
            'GET /v1/me/subscription',
          ],
          ...List.filled(4, 'GET /v1/exams/exam/booklet'),
        ]);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  test(
    'student booklet uses attempt ID, retry replaces invalid data',
    () async {
      final adapter = _BookletAdapter();
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'))
        ..httpClientAdapter = adapter;
      addTearDown(dio.close);
      final api = AzmoonSazApi(dio);
      final cubit = ParticipationCubit(
        repository: RemoteAttemptRepository(api),
        ownerId: 'student',
        examId: 'exam',
        attemptId: 'attempt',
        bookletFileId: 'file',
        questionCount: 5,
        duration: const Duration(minutes: 10),
      );
      addTearDown(cubit.close);
      adapter.content = 'bad';
      await cubit.start();
      expect(
        cubit.state.status,
        ParticipationStatus.success,
        reason: '${cubit.state.issue} ${adapter.requests}',
      );
      if (cubit.state.bookletLoading) {
        await cubit.stream
            .firstWhere((state) => !state.bookletLoading)
            .timeout(const Duration(seconds: 3));
      }
      expect(cubit.state.bookletIssue, BookletIssue.invalid);
      adapter.content = '%PDF-replacement';
      await cubit.retryBooklet();
      expect(cubit.state.bookletIssue, isNull);
      expect(utf8.decode(cubit.state.booklet!), adapter.content);
      expect(adapter.requests, [
        'GET /v1/attempts/attempt',
        'GET /v1/attempts/attempt/booklet',
        'GET /v1/attempts/attempt/booklet',
      ]);
    },
  );
}

final class _Auth extends Fake implements AuthenticationRepository {
  @override
  Future<AuthSession?> restoreSession() async => const AuthSession(
    userId: 'owner',
    email: 'owner@example.test',
    displayName: 'Owner',
    role: AccountRole.organizer,
    sessionToken: 'fixture',
  );
}

final class _BookletAdapter implements HttpClientAdapter {
  final requests = <String>[];
  bool written = false;
  int status = 200;
  String content = '%PDF-test';
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add('${options.method} ${options.path}');
    if (options.path.endsWith('/booklet')) {
      return ResponseBody.fromBytes(
        utf8.encode(content),
        status,
        headers: {
          'content-type': ['application/pdf'],
        },
      );
    }
    if (options.path == '/v1/me/subscription') {
      return ResponseBody.fromString('{}', 404);
    }
    final data = options.path == '/v1/exams'
        ? {
            'items': [
              {
                'id': 'exam',
                'public_slug': 'code',
                'title': 'Scheduled',
                'type': written ? 'descriptive' : 'multiple_choice',
                'lifecycle': 'scheduled',
                'question_count': 5,
                'opens_at': '2035-01-01T00:00:00Z',
                'closes_at': '2035-01-01T01:00:00Z',
                'created_at': '2026-01-01T00:00:00Z',
                'duration_seconds': 600,
                'negative_mark_numerator': 0,
                'negative_mark_denominator': 1,
                'practice_enabled': false,
                'practice_attempt_limit': 0,
                'booklet_file_id': 'file',
              },
            ],
          }
        : {
            'id': 'attempt',
            'exam_id': 'exam',
            'status': 'in_progress',
            'deadline_at': '2035-01-01T01:00:00Z',
            'answer_revision': 0,
            'answers': <String, int>{},
          };
    return ResponseBody.fromString(
      jsonEncode(data),
      200,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
