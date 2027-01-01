import 'package:manabi/features/results/cubit/results_cubit.dart';

import 'dart:typed_data';

import 'package:manabi/features/results/data/results_repository.dart';
import 'package:manabi/features/results/models/organizer_exam_results.dart';
import 'package:manabi/features/results/models/result_entry.dart';
import 'package:manabi/features/results/models/student_exam_result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('unsupported, failed and retried exports preserve results and ignore duplicate taps', () async {
    final repo = _ResultsRepositoryStub();
    final c = ResultsCubit(
      repo,
      openFile: (bytes, {required fileName}) async => repo.exports > 1,
    );
    addTearDown(c.close);
    await c.loadOrganizer(organizerId: 'o', examId: 'exam-1');
    final preview = c.state.organizerResults;
    Future<void> export(String format) =>
        c.export(organizerId: 'o', format: format);
    await export('zip');
    expect(c.state.exportStatus, ExportStatus.unsupported);
    expect(repo.exports, 0);
    await Future.wait([export('pdf'), export('pdf')]);
    expect(repo.exports, 1);
    expect(c.state.exportStatus, ExportStatus.failed);
    await export('pdf');
    expect(c.state.exportStatus, ExportStatus.success);
    expect(c.state.organizerResults, preview);
  });
  test(
    'rejection keeps the preview and simultaneous releases send one request',
    () async {
      final repo = _ResultsRepositoryStub()..rejected = true;
      final c = ResultsCubit(repo);
      addTearDown(c.close);
      await c.loadOrganizer(organizerId: 'o', examId: 'exam-1');
      Future<void> release() => c.release(organizerId: 'o', examId: 'exam-1');
      await Future.wait([release(), release()]);
      expect(repo.releases, 1);
      expect(c.state.status, ResultsStatus.error);
      expect(c.state.organizerResults!.released, isFalse);
      expect(c.state.isReleasing, isFalse);
    },
  );
  test(
    'mismatched student or attempt cannot expose a released result',
    () async {
      final repo = _ResultsRepositoryStub();
      repo.student = StudentExamResult.released(
        examId: 'exam-1',
        examTitle: 'Test',
        finalizedAt: null,
        result: repo._results(released: true).attempts.single,
      );
      final c = ResultsCubit(repo);
      addTearDown(c.close);
      for (final (user, attempt) in [
        ('other', 'attempt-1'),
        ('student-1', 'other'),
      ]) {
        await c.loadStudent(
          studentId: user,
          examId: 'exam-1',
          attemptId: attempt,
        );
        expect(c.state.studentResult, isNull);
        expect(c.state.errorCode, 'results_unavailable');
      }
    },
  );
  test(
    'loads an organizer preview then replaces it with the released snapshot',
    () async {
      final repository = _ResultsRepositoryStub();
      final cubit = ResultsCubit(repository);
      final states = <ResultsState>[];
      final subscription = cubit.stream.listen(states.add);

      await cubit.loadOrganizer(organizerId: 'organizer-1', examId: 'exam-1');
      await cubit.release(organizerId: 'organizer-1', examId: 'exam-1');
      await Future<void>.delayed(Duration.zero);

      expect(states.map((state) => state.status), [
        ResultsStatus.loading,
        ResultsStatus.success,
        ResultsStatus.success,
        ResultsStatus.success,
      ]);
      expect(cubit.state.organizerResults?.released, isTrue);
      expect(cubit.state.organizerResults?.attempts.single.rank, 1);
      await subscription.cancel();
      await cubit.close();
    },
  );

  test('preserves a typed student results failure', () async {
    final cubit = ResultsCubit(
      _ResultsRepositoryStub(error: const ResultsUnavailableFailure()),
    );

    await cubit.loadStudent(
      studentId: 'student-1',
      examId: 'exam-1',
      attemptId: 'attempt-1',
    );

    expect(cubit.state.status, ResultsStatus.error);
    expect(cubit.state.errorCode, 'results_unavailable');
    await cubit.close();
  });
}

final class _ResultsRepositoryStub implements ResultsRepository {
  _ResultsRepositoryStub({this.error});

  final ResultsFailure? error;
  int exports = 0;
  int releases = 0;
  bool rejected = false;
  StudentExamResult? student;

  @override
  bool get isServerBacked => true;

  @override
  Future<OrganizerExamResults> readForOrganizer({
    required String organizerId,
    required String examId,
  }) async {
    if (error case final ResultsFailure failure) throw failure;
    return _results(released: false);
  }

  @override
  Future<OrganizerExamResults> release({
    required String organizerId,
    required String examId,
  }) async {
    if (error case final ResultsFailure failure) throw failure;
    releases++;
    if (rejected) throw const ResultsUnavailableFailure();
    return _results(released: true);
  }

  @override
  Future<StudentExamResult> readForStudent({
    required String studentId,
    required String examId,
    String? attemptId,
  }) async {
    if (error case final ResultsFailure failure) throw failure;
    return student ?? const StudentExamResult.pending(examId: 'exam-1');
  }

  @override
  Future<Uint8List> exportForOrganizer({
    required String organizerId,
    required String examId,
    String format = 'csv',
  }) async {
    exports++;
    return Uint8List(1);
  }

  OrganizerExamResults _results({required bool released}) =>
      OrganizerExamResults(
        examId: 'exam-1',
        examTitle: 'Mathematics final',
        released: released,
        attempts: const [
          ResultEntry(
            attemptId: 'attempt-1',
            studentId: 'student-1',
            studentDisplayName: 'Student',
            score: 10,
            maxScore: 10,
            percentage: 100,
            correctCount: 10,
            wrongCount: 0,
            unansweredCount: 0,
            rank: 1,
          ),
        ],
      );
}
