import 'dart:typed_data';

import 'package:azmoon_saz/features/results/models/organizer_exam_results.dart';
import 'package:azmoon_saz/features/results/models/student_exam_result.dart';

sealed class ResultsFailure implements Exception {
  const ResultsFailure(this.code);

  final String code;
}

final class ResultsUnavailableFailure extends ResultsFailure {
  const ResultsUnavailableFailure() : super('results_unavailable');
}

final class ResultsNotReadyFailure extends ResultsFailure {
  const ResultsNotReadyFailure() : super('results_not_ready');
}

final class ResultsRemoteFailure extends ResultsFailure {
  const ResultsRemoteFailure() : super('results_remote_failure');
}

abstract interface class ResultsRepository {
  bool get isServerBacked;

  Future<OrganizerExamResults> readForOrganizer({
    required String organizerId,
    required String examId,
  });

  Future<OrganizerExamResults> release({
    required String organizerId,
    required String examId,
  });

  Future<Uint8List> exportForOrganizer({
    required String organizerId,
    required String examId,
    String format = 'csv',
  });

  Future<StudentExamResult> readForStudent({
    required String studentId,
    required String examId,
    String? attemptId,
  });
}
