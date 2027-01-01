import 'dart:typed_data';

import 'package:manabi/features/demo/logic/classroom.dart';
import 'package:manabi/features/descriptive_participation/data/local_descriptive_repository.dart';
import 'package:manabi/features/results/data/local_results_repository.dart';
import 'package:manabi/features/results/data/results_repository.dart';
import 'package:manabi/features/results/models/organizer_exam_results.dart';
import 'package:manabi/features/results/models/student_exam_result.dart';

final class DemoResultsRepository implements ResultsRepository {
  DemoResultsRepository(this._results, this._answers);
  final LocalResultsRepository _results;
  final LocalDescriptiveRepository _answers;
  @override
  bool get isServerBacked => false;
  @override
  Future<OrganizerExamResults> readForOrganizer({
    required String organizerId,
    required String examId,
  }) async {
    final results = await _results.readForOrganizer(
      organizerId: organizerId,
      examId: examId,
    );
    final answers = await _answers.submittedForExam(examId);
    if (answers.any(
      (a) => !results.attempts.any((r) => r.studentId == a.ownerId),
    )) {
      throw const ResultsNotReadyFailure();
    }
    return results;
  }

  @override
  Future<OrganizerExamResults> release({
    required String organizerId,
    required String examId,
  }) async {
    final current = await readForOrganizer(
      organizerId: organizerId,
      examId: examId,
    );
    if (current.attempts.isEmpty) throw const ResultsNotReadyFailure();
    return _results.release(organizerId: organizerId, examId: examId);
  }

  @override
  Future<StudentExamResult> readForStudent({
    required String studentId,
    required String examId,
    String? attemptId,
  }) async {
    if (studentId != learner) throw const ResultsUnavailableFailure();
    final result = await _results.readForOwner(
      ownerId: studentId,
      examId: examId,
    );
    if (result == null &&
        (await _answers.read(ownerId: studentId, examId: examId)).submitted) {
      return StudentExamResult.pending(examId: examId);
    }
    return _results.readForStudent(studentId: studentId, examId: examId);
  }

  @override
  Future<Uint8List> exportForOrganizer({
    required String organizerId,
    required String examId,
    String format = 'csv',
  }) => _results.exportForOrganizer(
    organizerId: organizerId,
    examId: examId,
    format: format,
  );
}
