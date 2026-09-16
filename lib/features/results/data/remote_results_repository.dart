import 'package:dio/dio.dart';
import 'dart:typed_data';

import 'package:azmoon_saz/core/network/api_failure.dart';
import 'package:azmoon_saz/core/network/api_models.dart';
import 'package:azmoon_saz/core/network/azmoon_saz_api.dart';
import 'package:azmoon_saz/features/results/models/organizer_exam_results.dart';
import 'package:azmoon_saz/features/results/models/result_entry.dart';
import 'package:azmoon_saz/features/results/models/student_exam_result.dart';
import 'package:azmoon_saz/features/results/data/results_repository.dart';

/// Reads and releases server-authoritative objective results.
final class RemoteResultsRepository implements ResultsRepository {
  RemoteResultsRepository(this._api);

  final AzmoonSazApi _api;

  @override
  bool get isServerBacked => true;

  @override
  Future<OrganizerExamResults> readForOrganizer({
    required String organizerId,
    required String examId,
  }) async {
    try {
      return _organizerResults(await _api.getExamResults(examId));
    } on DioException catch (error) {
      throw _failure(ApiFailure.fromDio(error));
    } on ResultsFailure {
      rethrow;
    } on Object {
      throw const ResultsRemoteFailure();
    }
  }

  @override
  Future<OrganizerExamResults> release({
    required String organizerId,
    required String examId,
  }) async {
    try {
      return _organizerResults(await _api.releaseExamResults(examId));
    } on DioException catch (error) {
      throw _failure(ApiFailure.fromDio(error));
    } on ResultsFailure {
      rethrow;
    } on Object {
      throw const ResultsRemoteFailure();
    }
  }

  @override
  Future<Uint8List> exportForOrganizer({
    required String organizerId,
    required String examId,
    String format = 'csv',
  }) async {
    try {
      return Uint8List.fromList(await _api.downloadExamResults(examId, format));
    } on DioException catch (error) {
      throw _failure(ApiFailure.fromDio(error));
    } on ResultsFailure {
      rethrow;
    } on Object {
      throw const ResultsRemoteFailure();
    }
  }

  @override
  Future<StudentExamResult> readForStudent({
    required String studentId,
    required String examId,
    String? attemptId,
  }) async {
    if (attemptId == null || attemptId.isEmpty) {
      throw const ResultsUnavailableFailure();
    }
    try {
      final result = await _api.getStudentResult(attemptId);
      return StudentExamResult.released(
        examId: result.examId,
        examTitle: result.examTitle,
        finalizedAt: result.finalizedAt.toUtc(),
        result: _entry(
          attemptId: result.attemptId,
          studentId: result.studentId,
          studentDisplayName: result.studentDisplayName,
          score: result.score,
          maxScore: result.maxScore,
          percentage: result.percentage,
          correctCount: result.correctCount,
          wrongCount: result.wrongCount,
          unansweredCount: result.unansweredCount,
          rank: result.rank,
        ),
      );
    } on DioException catch (error) {
      final failure = ApiFailure.fromDio(error);
      if (failure.code == 'results_pending') {
        return StudentExamResult.pending(examId: examId);
      }
      throw _failure(failure);
    } on ResultsFailure {
      rethrow;
    } on Object {
      throw const ResultsRemoteFailure();
    }
  }

  OrganizerExamResults _organizerResults(ApiExamResults results) =>
      OrganizerExamResults(
        examId: results.examId,
        examTitle: results.examTitle,
        released: results.released,
        finalizedAt: results.finalizedAt?.toUtc(),
        attempts: results.attempts.map(_entryFromApi).toList(growable: false),
      );

  ResultEntry _entryFromApi(ApiAttemptResult result) => _entry(
    attemptId: result.attemptId,
    studentId: result.studentId,
    studentDisplayName: result.studentDisplayName,
    score: result.score,
    maxScore: result.maxScore,
    percentage: result.percentage,
    correctCount: result.correctCount,
    wrongCount: result.wrongCount,
    unansweredCount: result.unansweredCount,
    rank: result.rank,
  );

  ResultEntry _entry({
    required String attemptId,
    required String studentId,
    required String studentDisplayName,
    required String score,
    required String maxScore,
    required String percentage,
    required int correctCount,
    required int wrongCount,
    required int unansweredCount,
    required int rank,
  }) {
    final parsedScore = double.tryParse(score);
    final parsedMaxScore = double.tryParse(maxScore);
    final parsedPercentage = double.tryParse(percentage);
    if (parsedScore == null ||
        parsedMaxScore == null ||
        parsedPercentage == null ||
        !parsedScore.isFinite ||
        !parsedMaxScore.isFinite ||
        !parsedPercentage.isFinite) {
      throw const ResultsRemoteFailure();
    }
    return ResultEntry(
      attemptId: attemptId,
      studentId: studentId,
      studentDisplayName: studentDisplayName,
      score: parsedScore,
      maxScore: parsedMaxScore,
      percentage: parsedPercentage,
      correctCount: correctCount,
      wrongCount: wrongCount,
      unansweredCount: unansweredCount,
      rank: rank,
    );
  }

  ResultsFailure _failure(ApiFailure failure) => switch (failure.code) {
    'exam_not_found' ||
    'attempt_not_found' => const ResultsUnavailableFailure(),
    'results_not_ready' || 'unsupported_exam' => const ResultsNotReadyFailure(),
    _ => const ResultsRemoteFailure(),
  };
}
