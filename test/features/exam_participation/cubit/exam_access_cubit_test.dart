import 'dart:typed_data';

import 'package:manabi/features/exam_participation/cubit/exam_access_cubit.dart';
import 'package:manabi/features/exam_participation/data/attempt_repository.dart';
import 'package:manabi/features/exam_participation/models/attempt_record.dart';
import 'package:manabi/features/exam_participation/models/participant_exam.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('resolve emits a validated exam for a usable code', () async {
    final cubit = ExamAccessCubit(
      _AttemptRepositoryStub(
        exam: const ParticipantExam(
          id: 'exam-1',
          code: 'math-final',
          title: 'Mathematics final',
          questionCount: 20,
          durationSeconds: 3600,
        ),
      ),
    );
    final states = <ExamAccessState>[];
    final subscription = cubit.stream.listen(states.add);

    await cubit.resolve('  math-final ');
    await Future<void>.delayed(Duration.zero);

    expect(states.map((state) => state.status), [
      ExamAccessStatus.loading,
      ExamAccessStatus.success,
    ]);
    expect(states.last.exam?.id, 'exam-1');
    await subscription.cancel();
    await cubit.close();
  });

  test('resolve reports a blank code without using the repository', () async {
    final repository = _AttemptRepositoryStub();
    final cubit = ExamAccessCubit(repository);

    await cubit.resolve('   ');

    expect(cubit.state.status, ExamAccessStatus.error);
    expect(cubit.state.errorCode, 'exam_code_required');
    expect(repository.resolveCalls, 0);
    await cubit.close();
  });

  test('resolve preserves typed repository failures', () async {
    final cubit = ExamAccessCubit(
      _AttemptRepositoryStub(error: const AttemptExamUnavailableFailure()),
    );

    await cubit.resolve('closed-exam');

    expect(cubit.state.status, ExamAccessStatus.error);
    expect(cubit.state.errorCode, 'attempt_exam_unavailable');
    await cubit.close();
  });
}

final class _AttemptRepositoryStub implements AttemptRepository {
  _AttemptRepositoryStub({this.exam, this.error});

  final ParticipantExam? exam;
  final AttemptFailure? error;
  int resolveCalls = 0;

  @override
  bool get isServerBacked => true;

  @override
  Future<ParticipantExam> resolveExamCode(String code) async {
    resolveCalls += 1;
    if (error case final AttemptFailure failure) throw failure;
    return exam!;
  }

  @override
  Future<AttemptRecord?> read({required String attemptId}) async => null;

  @override
  Future<Uint8List> readBooklet({required String attemptId}) =>
      throw UnimplementedError();

  @override
  Future<AttemptRecord> saveAnswer({
    required String attemptId,
    required int question,
    required int option,
    required int expectedRevision,
  }) => throw UnimplementedError();

  @override
  Future<AttemptRecord> startOrRestore({
    required String ownerId,
    required String examId,
    required Duration duration,
    bool practice = false,
  }) => throw UnimplementedError();

  @override
  Future<AttemptRecord> submit({
    required String attemptId,
    int? expectedRevision,
  }) => throw UnimplementedError();
}
