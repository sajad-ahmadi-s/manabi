import 'dart:async';
import 'dart:typed_data';

import 'package:manabi/features/exam_participation/cubit/participation_cubit.dart';
import 'package:manabi/features/exam_participation/data/attempt_repository.dart';
import 'package:manabi/features/exam_participation/logic/attempt_rules.dart';
import 'package:manabi/features/exam_participation/models/attempt_record.dart';
import 'package:manabi/features/results/data/local_results_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final start = DateTime.utc(2030);
AttemptRecord snapshot({
  int revision = 2,
  String id = 'attempt',
  AttemptStatus status = AttemptStatus.inProgress,
  DateTime? serverTime,
  Map<int, int> answers = const {5: 3},
}) => AttemptRecord(
  id: id,
  examId: 'exam',
  deadlineAt: start.add(const Duration(minutes: 5)),
  serverTime: serverTime,
  status: status,
  revision: revision,
  answers: answers,
);

void main() {
  late _Repository repo;
  late _Results results;
  late DateTime now;
  ParticipationCubit create({
    String? id,
    bool preview = false,
    bool practice = false,
  }) {
    final cubit = ParticipationCubit(
      repository: repo,
      preview: preview,
      practice: practice,
      results: results,
      ownerId: 'student',
      examId: 'exam',
      attemptId: id,
      questionCount: 5,
      duration: const Duration(minutes: 5),
      now: () => now,
    );
    addTearDown(cubit.close);
    return cubit;
  }

  setUp(() {
    repo = _Repository();
    results = _Results();
    now = start;
  });

  test('preview is disposable and never starts a student attempt', () async {
    for (var visit = 0; visit < 2; visit++) {
      final cubit = create(preview: true);
      await cubit.start();
      expect(repo.starts, 0);
      expect(cubit.state.answers, isEmpty);
      await cubit.answer(1);
      await cubit.resume();
      expect(cubit.state.answers, {1: 1});
      await cubit.submit();
      expect(cubit.state.event, ParticipationEvent.previewFinished);
      expect(repo.saves, isEmpty);
      expect(repo.submits, 0);
      expect(repo.reads, isEmpty);
      expect(results.writes, 0);
      await cubit.close();
    }
  });

  test(
    'practice completion never opens main results or saves a main score',
    () async {
      repo.isServerBacked = false;
      final cubit = create(practice: true);
      await cubit.start();
      repo.submission.complete(snapshot(status: AttemptStatus.submitted));
      await cubit.submit();
      expect(repo.submits, 1);
      expect(results.writes, 0);
      expect(cubit.state.event, ParticipationEvent.practiceFinished);
    },
  );

  test('a confirmation cannot submit a different restored revision', () async {
    final cubit = create();
    await cubit.start();
    final revision = cubit.state.record!.revision;
    repo.current = snapshot(revision: 3, answers: {1: 0, 5: 3});
    await cubit.resume();
    await cubit.submit(confirmedRevision: revision);
    expect(repo.submits, 0);
    expect(cubit.state.event, ParticipationEvent.stale);
    expect(cubit.state.canWrite, isTrue);
  });

  test(
    'a late submit response after disposal cannot navigate or persist',
    () async {
      repo.isServerBacked = false;
      final cubit = create();
      await cubit.start();
      final pending = cubit.submit();
      await cubit.close();
      repo.submission.complete(snapshot(status: AttemptStatus.submitted));
      await pending;
      expect(results.writes, 0);
      expect(cubit.state.event, isNull);
    },
  );

  test('expiry while saving cannot be undone by a late success', () async {
    final cubit = create();
    await cubit.start();
    final saving = cubit.answer(0);
    now = start.add(const Duration(minutes: 5));
    await cubit.tick();
    expect(cubit.state.canWrite, isFalse);
    repo.current = snapshot(
      status: AttemptStatus.timedOut,
      revision: 3,
      answers: {1: 0, 5: 3},
    );
    repo.save.complete(snapshot(revision: 3, answers: {1: 0, 5: 3}));
    await saving;
    expect(repo.reads, ['attempt']);
    expect(cubit.state.remaining, Duration.zero);
    expect(cubit.state.canWrite, isFalse);
  });

  test(
    'dashboard opens the exact attempt and never starts a replacement',
    () async {
      final cubit = create(id: 'attempt');
      repo.current = null;
      await cubit.start();
      expect(cubit.state.issue, AttemptIssue.restore);
      repo.current = snapshot(id: 'other');
      await cubit.retry();
      expect(cubit.state.canWrite, isFalse);
      repo.current = snapshot();
      await cubit.retry();
      expect(cubit.state.record!.id, 'attempt');
      expect(cubit.state.canWrite, isTrue);
      expect(repo.starts, 0);
      expect(repo.reads, ['attempt', 'attempt', 'attempt']);
    },
  );

  test('duplicate taps and submit cannot race the save, navigation remains available', () async {
    final cubit = create();
    await cubit.start();
    cubit.selectQuestion(4);
    final first = cubit.answer(1);
    expect(cubit.state.answers, {4: 1, 5: 3});
    await cubit.answer(2);
    cubit.selectQuestion(5);
    await cubit.submit();
    expect(repo.submits, 0);
    expect(repo.saves, [(4, 1, 2)]);
    repo.save.complete(snapshot(revision: 3, answers: {4: 1, 5: 3}));
    await first;
    expect(cubit.state.question, 5);
    expect(cubit.state.record!.revision, 3);
    expect(cubit.state.canWrite, isTrue);
    await cubit.answer(3);
    expect(repo.saves, hasLength(1));
  });

  for (final error in [
    const AttemptRemoteFailure(),
    const AttemptStaleRevisionFailure(),
    StateError('response lost'),
  ]) {
    test(
      'reconciles ${error.runtimeType} by ID after a lost response',
      () async {
        final cubit = create();
        await cubit.start();
        cubit.selectQuestion(4);
        final saving = cubit.answer(0);
        cubit.selectQuestion(5);
        repo.current = snapshot(revision: 3, answers: {4: 0, 5: 3});
        repo.save.completeError(error);
        await saving;
        expect(cubit.state.answers, {4: 0, 5: 3});
        expect(cubit.state.question, 5);
        expect(cubit.state.canWrite, isTrue);
        expect(
          cubit.state.event,
          error is AttemptStaleRevisionFailure
              ? ParticipationEvent.stale
              : ParticipationEvent.restored,
        );
        cubit.consumeEvent();
        await cubit.tick();
        expect(cubit.state.event, isNull);
        expect(repo.starts, 1);
        expect(repo.reads, ['attempt']);
      },
    );
  }

  test(
    'unverified answers are blocked through failure, stale reload and retry',
    () async {
      final cubit = create();
      await cubit.start();
      final saving = cubit.answer(0);
      repo.failRead = true;
      repo.save.completeError(StateError('offline'));
      await saving;
      expect(cubit.state.issue, AttemptIssue.restore);
      expect(cubit.state.answers, {5: 3});
      await cubit.answer(2);
      await cubit.submit();
      expect(repo.saves, hasLength(1));
      expect(repo.submits, 0);
      repo.failRead = false;
      repo.current = snapshot(revision: 1);
      await cubit.retry();
      expect(cubit.state.canWrite, isFalse);
      repo.current = snapshot(revision: 4, answers: {4: 2, 5: 3});
      await cubit.retry();
      expect(cubit.state.canWrite, isTrue);
      expect(cubit.state.record!.revision, 4);
      expect(cubit.state.answers, {4: 2, 5: 3});
      expect(repo.starts, 1);
    },
  );

  test(
    'device skew and equality at confirmation use the server clock',
    () async {
      now = start.add(const Duration(days: 7));
      repo.current = snapshot(serverTime: start);
      final cubit = create();
      await cubit.start();
      expect(cubit.state.remaining, const Duration(minutes: 5));
      now = now.add(const Duration(minutes: 5));
      repo.current = snapshot(status: AttemptStatus.timedOut);
      await cubit.submit();
      await Future<void>.delayed(Duration.zero);
      await cubit.answer(1);
      expect(repo.submits, 0);
      expect(repo.saves, isEmpty);
      expect(repo.reads, ['attempt']);
      expect(cubit.state.remaining, Duration.zero);
      expect(cubit.state.canWrite, isFalse);
    },
  );

  test(
    'resume during save queues one read and respects a closed snapshot',
    () async {
      final cubit = create();
      await cubit.start();
      final saving = cubit.answer(2);
      await cubit.resume();
      await cubit.resume();
      expect(repo.reads, isEmpty);
      repo.current = snapshot(
        status: AttemptStatus.timedOut,
        revision: 3,
        answers: {1: 2, 5: 3},
      );
      repo.save.complete(snapshot(revision: 3, answers: {1: 2, 5: 3}));
      await saving;
      expect(repo.reads, ['attempt']);
      expect(cubit.state.canWrite, isFalse);
      expect(cubit.state.record!.status, AttemptStatus.timedOut);
    },
  );

  test(
    'a closed rejection verifies the final status, leaving controls locked',
    () async {
      final cubit = create();
      await cubit.start();
      final saving = cubit.answer(0);
      repo.current = snapshot(status: AttemptStatus.submitted);
      repo.save.completeError(const AttemptDeadlinePassedFailure());
      await saving;
      expect(cubit.state.event, ParticipationEvent.closed);
      await cubit.submit();
      expect(repo.submits, 0);
      expect(cubit.state.answers, {5: 3});
    },
  );

  test('late save after disposal has no effects', () async {
    final cubit = create();
    await cubit.start();
    final saving = cubit.answer(0);
    await cubit.close();
    repo.save.completeError(const AttemptRemoteFailure());
    await saving;
    expect(repo.reads, isEmpty);
  });

  test(
    'a lost submit response and failed verification retry do not resubmit',
    () async {
      final cubit = create();
      await cubit.start();
      final submitting = cubit.submit();
      await cubit.submit();
      await cubit.answer(1);
      repo.failRead = true;
      repo.submission.completeError(const AttemptRemoteFailure());
      await submitting;
      expect(cubit.state.canWrite, isFalse);
      repo.failRead = false;
      repo.current = snapshot(status: AttemptStatus.submitted);
      await cubit.retry();
      expect(cubit.state.event, ParticipationEvent.results);
      cubit.consumeEvent();
      await cubit.submit();
      await cubit.resume();
      expect(cubit.state.event, isNull);
      expect(repo.submits, 1);
      expect(repo.saves, isEmpty);
      expect(results.writes, 0);
    },
  );

  test(
    'retry local result persistence using frozen submitted answers',
    () async {
      repo.isServerBacked = false;
      results.fail = true;
      final cubit = create();
      await cubit.start();
      final submitting = cubit.submit();
      repo.submission.complete(
        snapshot(
          revision: 3,
          status: AttemptStatus.submitted,
          answers: {4: 0, 5: 3},
        ),
      );
      await submitting;
      expect(cubit.state.issue, AttemptIssue.result);
      await cubit.answer(2);
      await cubit.submit();
      results.fail = false;
      await cubit.retry();
      expect(repo.submits, 1);
      expect(repo.saves, isEmpty);
      expect(results.writes, 2);
      expect(results.answers, {4: 0, 5: 3});
      expect(cubit.state.event, ParticipationEvent.results);
    },
  );

  test('reopening a submitted local attempt repairs missing results', () async {
    repo.isServerBacked = false;
    repo.current = snapshot(status: AttemptStatus.submitted);
    final cubit = create();
    await cubit.start();
    expect(results.writes, 1);
    expect(cubit.state.event, ParticipationEvent.results);
    expect(repo.submits, 0);
  });
}

final class _Repository extends Fake implements AttemptRepository {
  @override
  bool isServerBacked = true;
  final save = Completer<AttemptRecord>();
  final submission = Completer<AttemptRecord>();
  final saves = <(int, int, int)>[];
  final reads = <String>[];
  int starts = 0, submits = 0;
  bool failRead = false;
  AttemptRecord? current = snapshot();
  @override
  Future<AttemptRecord> startOrRestore({
    required String ownerId,
    required String examId,
    required Duration duration,
    bool practice = false,
  }) async {
    starts++;
    return current!;
  }

  @override
  Future<AttemptRecord?> read({required String attemptId}) async {
    reads.add(attemptId);
    if (failRead) throw const AttemptRemoteFailure();
    return current;
  }

  @override
  Future<AttemptRecord> saveAnswer({
    required String attemptId,
    required int question,
    required int option,
    required int expectedRevision,
  }) {
    saves.add((question, option, expectedRevision));
    return save.future;
  }

  @override
  Future<AttemptRecord> submit({
    required String attemptId,
    int? expectedRevision,
  }) {
    submits++;
    return submission.future;
  }

  @override
  Future<Uint8List> readBooklet({required String attemptId}) async =>
      Uint8List(0);
}

final class _Results implements ObjectiveResultRepository {
  int writes = 0;
  bool fail = false;
  Map<int, int>? answers;
  @override
  Future<void> ensureObjectiveResult({
    required String ownerId,
    required String examOwnerId,
    required String examId,
    required Map<int, int> answers,
    required int questionCount,
  }) async {
    writes++;
    this.answers = answers;
    if (fail) throw StateError('disk unavailable');
  }
}
