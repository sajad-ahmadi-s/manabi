import 'dart:typed_data';

import 'package:manabi/features/exam_participation/models/attempt_record.dart';
import 'package:manabi/features/exam_participation/models/participant_exam.dart';

sealed class AttemptFailure implements Exception {
  const AttemptFailure(this.code);

  final String code;
}

final class AttemptAlreadySubmittedFailure extends AttemptFailure {
  const AttemptAlreadySubmittedFailure() : super('attempt_submitted');
}

final class AttemptDeadlinePassedFailure extends AttemptFailure {
  const AttemptDeadlinePassedFailure() : super('attempt_deadline_passed');
}

final class AttemptStaleRevisionFailure extends AttemptFailure {
  const AttemptStaleRevisionFailure() : super('attempt_stale_revision');
}

final class AttemptExamUnavailableFailure extends AttemptFailure {
  const AttemptExamUnavailableFailure() : super('attempt_exam_unavailable');
}

final class AttemptRejectedFailure extends AttemptFailure {
  const AttemptRejectedFailure() : super('attempt_rejected');
}

final class AttemptRemoteFailure extends AttemptFailure {
  const AttemptRemoteFailure() : super('attempt_remote_failure');
}

abstract interface class AttemptRepository {
  bool get isServerBacked;

  Future<ParticipantExam> resolveExamCode(String code);
  Future<AttemptRecord> startOrRestore({
    required String ownerId,
    required String examId,
    required Duration duration,
    bool practice = false,
  });
  Future<AttemptRecord> saveAnswer({
    required String attemptId,
    required int question,
    required int option,
    required int expectedRevision,
  });
  Future<AttemptRecord> submit({
    required String attemptId,
    int? expectedRevision,
  });
  Future<AttemptRecord?> read({required String attemptId});
  Future<Uint8List> readBooklet({required String attemptId});
}

final class ParticipantQuotaFailure extends AttemptFailure {
  const ParticipantQuotaFailure() : super('participant_quota_exceeded');
}
