import 'package:manabi/core/network/api_configuration.dart';
import 'package:manabi/features/authentication/data/authentication_repository.dart';
import 'package:manabi/features/exam_creation/data/local_answer_key_repository.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:manabi/app/widgets/app_action.dart';
import 'package:manabi/main.dart' show SessionApp;
import 'package:manabi/app/app_dependencies.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/demo/cubit/demo_cubit.dart';
import 'package:manabi/features/demo/data/demo_preferences.dart';
import 'package:manabi/features/demo/data/demo_repository.dart';
import 'package:manabi/features/demo/logic/classroom.dart';
import 'package:manabi/features/demo/widgets/demo_panel.dart';
import 'package:manabi/features/descriptive_marking/cubit/marking_cubit.dart';
import 'package:manabi/features/descriptive_participation/cubit/written_cubit.dart';
import 'package:manabi/features/exam_creation/cubit/exam_creation_cubit.dart';
import 'package:manabi/features/exam_participation/cubit/exam_access_cubit.dart';
import 'package:manabi/features/results/data/results_repository.dart';
import 'package:manabi/features/settings/data/settings_repository.dart';
import 'package:manabi/features/settings/models/app_locale.dart';

final class _Store extends Fake implements SharedPreferencesAsync {
  final values = <String, Object>{};
  final fail = ValueNotifier(false);
  @override
  Future<String?> getString(String key) async => values[key] as String?;
  @override
  Future<void> setString(String key, String value) async {
    if (fail.value) throw Exception('Storage unavailable');
    values[key] = value;
  }

  @override
  Future<int?> getInt(String key) async => values[key] as int?;
  @override
  Future<void> setInt(String key, int value) async {
    values[key] = value;
  }

  @override
  Future<Set<String>> getKeys({Set<String>? allowList}) async =>
      values.keys.toSet();
  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Store store;
  late DemoCubit demo;
  setUp(() {
    // The Chrome unit-test host does not serve the production asset bundle.
    if (kIsWeb) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMessageHandler('flutter/assets', (data) async {
            final path = String.fromCharCodes(
              data!.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
            );
            if (path.endsWith('.svg')) {
              return ByteData.sublistView(
                Uint8List.fromList(
                  '<svg xmlns="http://www.w3.org/2000/svg" width="16" height="16"><circle cx="8" cy="8" r="4"/></svg>'
                      .codeUnits,
                ),
              );
            }
            if (!path.startsWith('assets/demo/')) return null;
            return ByteData.sublistView(
              Uint8List.fromList(
                path.endsWith('.pdf')
                    ? '%PDF-1.4'.codeUnits
                    : [137, 80, 78, 71, 13, 10, 26, 10],
              ),
            );
          });
    }
    store = _Store();
    demo = DemoCubit(DemoRepository(store));
  });
  tearDown(() async => demo.close());
  AppDependencies classroom() =>
      AppDependencies.demo(DemoPreferences(store, demo.state.generation));
  test(
    'local registration keeps custom names and falls back to email',
    () async {
      final repository = LocalAuthenticationRepository(store);
      await repository.register(
        email: 'one@example.test',
        password: 'fixturePass123',
        role: AccountRole.student,
        displayName: '  Mina  ',
      );
      expect((await repository.restoreSession())?.displayName, 'Mina');
      await repository.signOut();
      final second = await repository.register(
        email: 'two@example.test',
        password: 'fixturePass123',
        role: AccountRole.organizer,
      );
      expect(second.displayName, 'two');
    },
  );
  test('normal sign-in and connected key cache survive demo use', () async {
    final auth = LocalAuthenticationRepository(store);
    final signedIn = await auth.signIn(
      email: 'teacher@gmail.com',
      password: 'password',
    );
    final connected = AppDependencies.create(
      preferences: store,
      apiConfiguration: ApiConfiguration.parse('https://example.invalid'),
    );
    expect(connected.attemptRepository.isServerBacked, isTrue);
    final cache = LocalAnswerKeyRepository(store);
    await cache.save(ownerId: teacher, examId: numbersCode, answers: {1: 3});
    await demo.enter(AccountRole.student);
    expect(classroom().attemptRepository.isServerBacked, isFalse);
    expect(
      await classroom().answerKeyRepository.read(
        ownerId: teacher,
        examId: numbersCode,
      ),
      {1: 1, 2: 2, 3: 0},
    );
    await demo.reset();
    await demo.exit();
    expect((await auth.restoreSession())?.userId, signedIn.userId);
    expect(await cache.read(ownerId: teacher, examId: numbersCode), {1: 3});
    expect(connected.resultsRepository.isServerBacked, isTrue);
  });
  test(
    'entry retries, reset twice and exit preserve unrelated storage',
    () async {
      expect(
        (await SharedPreferencesSettingsRepository(store).read()).locale,
        AppLocale.fa,
      );
      for (final key in [
        'local_auth.session',
        'local_answer_keys.records',
        'local_storage.files',
        'local_attempts.records',
        'local_exams.records',
        'settings.locale',
        'settings.theme_mode',
        'settings.color_scheme',
        'api.session',
      ]) {
        await store.setString(key, 'ordinary-$key');
      }
      final baseline = Map.of(store.values);
      store.fail.value = true;
      await demo.enter(AccountRole.organizer);
      expect(demo.state.status, DemoStatus.error);
      store.fail.value = false;
      await demo.enter(AccountRole.organizer);
      for (var i = 1; i <= 2; i++) {
        expect(demo.state.generation, i);
        final deps = classroom();
        final draft = await demo.draft(draftId);
        expect(draft!.title, 'Number trails • Draft');
        final editor = ExamCreationCubit(
          deps.examRepository,
          teacher,
          draft: draft,
        )..setTitle('Revised');
        await editor.saveDraft();
        await editor.close();
        expect((await demo.draft(draftId))!.title, 'Revised');
        final newExam = ExamCreationCubit(deps.examRepository, teacher)
          ..setTitle('New');
        await newExam.saveDraft();
        await newExam.close();
        expect(await deps.examRepository.readForOwner(teacher), hasLength(5));
        await demo.reset();
        expect(await DemoPreferences(store, i).getKeys(), isEmpty);
        expect(
          await classroom().examRepository.readForOwner(teacher),
          hasLength(4),
        );
      }
      await demo.exit();
      expect(await DemoRepository(store).restore(), isNull);
      expect(
        Map.of(store.values)..removeWhere((k, v) => k.startsWith('demo.')),
        baseline,
      );
    },
  );

  test('code retry, objective restart, scoring and released lookup', () async {
    await demo.enter(AccountRole.student);
    var deps = classroom();
    expect(deps.attemptRepository.isServerBacked, isFalse);
    final access = ExamAccessCubit(deps.attemptRepository);
    for (final bad in ['bogus', draftId, releasedId]) {
      await access.resolve(bad);
      expect(access.state.errorCode, 'attempt_exam_unavailable');
    }
    await access.resolve(' quiz3 ');
    final exam = access.state.exam!;
    expect(exam.id, numbersCode);
    await access.close();
    expect(
      await deps.fileStorageRepository.readBytesForOwner(
        ownerId: teacher,
        fileId: exam.bookletFileId!,
      ),
      isNotEmpty,
    );
    expect(
      await deps.answerKeyRepository.read(ownerId: teacher, examId: exam.id),
      {1: 1, 2: 2, 3: 0},
    );
    Future<void> answer(String id, int q, int option) async {
      await deps.attemptRepository.saveAnswer(
        attemptId: id,
        question: q,
        option: option,
        expectedRevision: q - 1,
      );
    }

    final first = await deps.attemptRepository.startOrRestore(
      ownerId: learner,
      examId: exam.id,
      duration: const Duration(minutes: 30),
    );
    await answer(first.id, 1, 1);
    await demo.close();
    demo = DemoCubit(DemoRepository(store));
    await demo.restore();
    expect(demo.state.role, AccountRole.student);
    deps = classroom();
    final resumed = await deps.attemptRepository.startOrRestore(
      ownerId: learner,
      examId: exam.id,
      duration: const Duration(minutes: 30),
    );
    expect(resumed.deadlineAt, first.deadlineAt);
    expect(resumed.answers, {1: 1});
    await answer(first.id, 2, 2);
    await answer(first.id, 3, 0);
    final submitted = await deps.attemptRepository.submit(attemptId: first.id);
    await deps.objectiveResults.ensureObjectiveResult(
      ownerId: learner,
      examOwnerId: teacher,
      examId: exam.id,
      answers: submitted.answers,
      questionCount: 3,
    );
    expect(
      (await deps.resultsRepository.readForStudent(
        studentId: learner,
        examId: exam.id,
      )).released,
      isFalse,
    );
    await demo.enter(AccountRole.organizer);
    await classroom().resultsRepository.release(
      organizerId: teacher,
      examId: exam.id,
    );
    await demo.enter(AccountRole.student);
    for (final id in [numbersCode, releasedId]) {
      final result = await classroom().resultsRepository.readForStudent(
        studentId: learner,
        examId: id,
      );
      expect(result.released, isTrue);
      expect(result.result!.correctCount, id == numbersCode ? 3 : 2);
    }
  });

  test('written resume, stage, mark all and publish', () async {
    await demo.enter(AccountRole.student);
    final exam = await classroom().attemptRepository.resolveExamCode(tilesCode);
    expect(exam.isDescriptive, isTrue);
    WrittenCubit start() => WrittenCubit(
      classroom().descriptiveRepository,
      sampleDrawing,
      ownerId: learner,
      examId: tilesCode,
      examOwnerId: teacher,
      bookletFileId: exam.bookletFileId,
      sample: sampleDrawing,
    );
    final writing = start();
    await writing.load();
    await writing.openBooklet();
    expect(writing.state.booklet, isNotEmpty);
    await writing.addSample();
    await writing.close();
    final resumed = start();
    await resumed.load();
    expect(resumed.state.attempt!.pages, hasLength(1));
    await resumed.submit();
    expect(resumed.state.attempt!.submitted, isTrue);
    await resumed.close();
    await demo.enter(AccountRole.organizer);
    final deps = classroom();
    final marking = MarkingCubit(
      deps.descriptiveMarkRepository,
      organizerId: teacher,
      examId: tilesCode,
    );
    await marking.load();
    expect(
      marking.state.items.map((i) => i.name),
      unorderedEquals([learner, 'Kai']),
    );
    for (final item in marking.state.items) {
      await expectLater(
        deps.resultsRepository.release(organizerId: teacher, examId: tilesCode),
        throwsA(isA<ResultsNotReadyFailure>()),
      );
      await marking.select(item);
      expect(marking.state.image, isNotEmpty);
      await marking.save('18', 'Well done');
      expect(marking.state.issue, isNull);
    }
    await marking.close();
    await deps.resultsRepository.release(
      organizerId: teacher,
      examId: tilesCode,
    );
    await demo.enter(AccountRole.student);
    final result = await classroom().resultsRepository.readForStudent(
      studentId: learner,
      examId: tilesCode,
    );
    expect(result.result!.score, 18);
    expect(result.released, isTrue);
  });

  testWidgets('Tab then Enter activates a labeled app action', (tester) async {
    var count = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppAction(
            label: 'Preview',
            onPressed: () {
              count++;
            },
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(count, 1);
  });
  for (final wide in [false, true]) {
    testWidgets(
      'demo navigation, keyboard, semantics and saved settings wide=$wide',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = wide
            ? const Size(1440, 900)
            : const Size(360, 720);
        tester.platformDispatcher.textScaleFactorTestValue = 1.4;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.runAsync(() => demo.enter(AccountRole.organizer));
        await tester.pumpWidget(
          BlocProvider.value(
            value: demo,
            child: SessionApp(preferences: store),
          ),
        );
        await tester.pumpAndSettle();
        final panel = find.byType(DemoPanel);
        expect(Directionality.of(tester.element(panel)), TextDirection.ltr);
        expect(find.bySemanticsLabel('Switch to student'), findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(FocusManager.instance.primaryFocus, isNotNull);
        await tester.tap(find.text('Switch to student'));
        await tester.pumpAndSettle();
        expect(find.text('Enter exam code'), findsOneWidget);
        expect(find.text(numbersCode), findsWidgets);
        expect(find.text(tilesCode), findsWidgets);
        final generation = demo.state.generation;
        await tester.ensureVisible(find.text('Reset demo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Reset demo'));
        await tester.pumpAndSettle();
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Cancel'),
          ),
        );
        await tester.pumpAndSettle();
        expect(demo.state.generation, generation);
        expect(demo.state.role, AccountRole.student);
        await store.setString('settings.locale', 'fa');
        await store.setString('settings.theme_mode', 'dark');
        await demo.enter(AccountRole.organizer);
        await tester.pumpAndSettle();
        expect(Directionality.of(tester.element(panel)), TextDirection.rtl);
        expect(Theme.of(tester.element(panel)).brightness, Brightness.dark);
        expect(find.text('بازنشانی دمو'), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }
}
