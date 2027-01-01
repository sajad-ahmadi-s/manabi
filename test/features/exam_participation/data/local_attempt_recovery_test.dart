import 'dart:convert';

import 'package:manabi/features/exam_creation/data/local_file_storage_repository.dart';
import 'package:manabi/features/exam_participation/cubit/participation_cubit.dart';
import 'package:manabi/features/exam_participation/logic/attempt_rules.dart';
import 'package:manabi/features/exam_participation/data/attempt_repository.dart';
import 'package:manabi/features/exam_participation/data/local_attempt_repository.dart';
import 'package:manabi/features/exam_participation/models/attempt_record.dart';
import 'package:manabi/features/exam_participation/models/participant_exam.dart';
import 'package:manabi/features/results/data/local_results_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('new local practice starts clean, resumes at the limit and preserves both tries', () async {
    final storage = _Storage();
    var now = DateTime.utc(2030);
    LocalAttemptRepository open() => LocalAttemptRepository(
      storage,
      now: () => now,
      codeLookup: (code) async => ParticipantExam(
        id: code,
        code: code,
        title: 'Exam',
        durationSeconds: 300,
        questionCount: 3,
        practiceEnabled: true,
        practiceAttemptLimit: 2,
      ),
    );
    Future<AttemptRecord> enter(String owner) => open().startOrRestore(
      ownerId: owner,
      examId: 'exam',
      duration: const Duration(minutes: 5),
      practice: true,
    );
    final first = await enter('student');
    await open().saveAnswer(
      attemptId: first.id,
      question: 1,
      option: 3,
      expectedRevision: 0,
    );
    await open().submit(attemptId: first.id);
    final second = await enter('student');
    expect(second.id, isNot(first.id));
    expect(second.answers, isEmpty);
    expect(second.revision, 0);
    expect(second.status, AttemptStatus.inProgress);
    now = now.add(const Duration(minutes: 1));
    final resumed = await enter('student');
    expect(resumed.id, second.id);
    expect(resumed.deadlineAt, second.deadlineAt);
    await open().submit(attemptId: second.id);
    await expectLater(
      enter('student'),
      throwsA(isA<ParticipantQuotaFailure>()),
    );
    expect((await open().read(attemptId: first.id))!.answers, {1: 3});
    final other = await enter('other');
    now = other.deadlineAt;
    expect((await enter('other')).id, isNot(other.id));
    expect(
      (await open().read(attemptId: other.id))!.status,
      AttemptStatus.timedOut,
    );
  });
  test('local preview uses the file ID and respects file ownership without writing storage', () async {
    final storage = _Storage();
    final attempts = LocalAttemptRepository(storage);
    final files = LocalFileStorageRepository(storage);
    storage.values['local_storage.files'] = jsonEncode([
      for (final id in ['exam', 'file', 'other'])
        {
          'id': id,
          'ownerId': id == 'other' ? 'other' : 'owner',
          'content': base64Encode(utf8.encode('%PDF-$id')),
        },
    ]);
    final before = Map.of(storage.values);
    for (final file in ['file', 'other', 'missing']) {
      final cubit = ParticipationCubit(
        repository: attempts,
        files: files,
        ownerId: 'owner',
        examId: 'exam',
        bookletFileId: file,
        questionCount: 5,
        duration: const Duration(minutes: 5),
        preview: true,
      );
      await cubit.start();
      await Future<void>.delayed(Duration.zero);
      if (file == 'file') {
        expect(utf8.decode(cubit.state.booklet!), '%PDF-file');
      } else {
        expect(cubit.state.booklet, isNull);
        expect(
          cubit.state.bookletIssue,
          file == 'other' ? BookletIssue.denied : BookletIssue.missing,
        );
      }
      await cubit.answer(0);
      await cubit.submit();
      await cubit.close();
    }
    expect(storage.values, before);
  });
  test(
    'practice cannot read or replace local main answers or completion',
    () async {
      final storage = _Storage();
      final repo = LocalAttemptRepository(
        storage,
        now: () => DateTime.utc(2030),
      );
      Future<AttemptRecord> enter(bool practice) => repo.startOrRestore(
        ownerId: 'student',
        examId: 'exam',
        duration: const Duration(minutes: 5),
        practice: practice,
      );
      final main = await enter(false);
      await repo.saveAnswer(
        attemptId: main.id,
        question: 1,
        option: 0,
        expectedRevision: 0,
      );
      final original = storage.values['local_attempts.records'];
      final practice = await enter(true);
      expect(practice.id, isNot(main.id));
      expect(practice.answers, isEmpty);
      await repo.saveAnswer(
        attemptId: practice.id,
        question: 1,
        option: 3,
        expectedRevision: 0,
      );
      await repo.submit(attemptId: practice.id);
      expect((await repo.read(attemptId: practice.id))!.answers, {1: 3});
      expect(storage.values['local_attempts.records'], original);
      expect((await enter(false)).answers, {1: 0});
      expect((await enter(false)).status, AttemptStatus.inProgress);
    },
  );
  test(
    'reopen preserves identity and rejects writes at the deadline',
    () async {
      final storage = _Storage();
      var now = DateTime.utc(2030);
      LocalAttemptRepository open() =>
          LocalAttemptRepository(storage, now: () => now);
      Future<AttemptRecord> enter() => open().startOrRestore(
        ownerId: 'student',
        examId: 'exam',
        duration: const Duration(minutes: 5),
      );
      final initial = await enter();
      await open().saveAnswer(
        attemptId: initial.id,
        question: 5,
        option: 3,
        expectedRevision: 0,
      );
      final active = await enter();
      expect(active.id, initial.id);
      expect(active.answers, {5: 3});
      expect(active.revision, 1);
      now = initial.deadlineAt;
      await expectLater(
        open().saveAnswer(
          attemptId: initial.id,
          question: 4,
          option: 2,
          expectedRevision: 1,
        ),
        throwsA(isA<AttemptDeadlinePassedFailure>()),
      );
      await expectLater(
        open().submit(attemptId: initial.id),
        throwsA(isA<AttemptDeadlinePassedFailure>()),
      );
      expect(
        (await open().read(attemptId: initial.id))!.status,
        AttemptStatus.timedOut,
      );
      final expired = await enter();
      expect(expired.id, initial.id);
      expect(expired.deadlineAt, initial.deadlineAt);
      expect(expired.status, AttemptStatus.timedOut);
      expect(expired.answers, {5: 3});
      expect((await enter()).id, initial.id);
    },
  );

  test('repairing local results does not overwrite a released score', () async {
    final results = LocalResultsRepository(_Storage());
    Future<void> persist(int answer) => results.ensureObjectiveResult(
      ownerId: 'student',
      examOwnerId: 'owner',
      examId: 'exam',
      answers: {1: answer},
      questionCount: 1,
    );
    await persist(0);
    await results.release(organizerId: 'owner', examId: 'exam');
    final before = await results.readForOwner(
      ownerId: 'student',
      examId: 'exam',
    );
    expect(before!.released, isTrue);
    await persist(1);
    expect(
      await results.readForOwner(ownerId: 'student', examId: 'exam'),
      before,
    );
  });
}

final class _Storage extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};
  @override
  Future<String?> getString(String key) async => values[key];
  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }
}
