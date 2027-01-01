import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'package:manabi/core/network/api_failure.dart';
import 'package:manabi/core/network/api_models.dart';
import 'package:manabi/core/network/azmoon_saz_api.dart';
import 'package:manabi/features/exam_participation/models/attempt_record.dart';
import 'package:manabi/features/exam_participation/models/participant_exam.dart';
import 'package:manabi/features/exam_participation/data/attempt_repository.dart';

/// Persists student attempts through the server-authoritative API.
final class RemoteAttemptRepository implements AttemptRepository {
  RemoteAttemptRepository(this._api);

  final AzmoonSazApi _api;

  @override
  bool get isServerBacked => true;

  @override
  Future<ParticipantExam> resolveExamCode(String code) async {
    try {
      return _examFromApi(await _api.resolveExamLink(code.trim()));
    } on DioException catch (error) {
      throw _failure(ApiFailure.fromDio(error));
    } on AttemptFailure {
      rethrow;
    } on Object {
      throw const AttemptRemoteFailure();
    }
  }

  @override
  Future<AttemptRecord> startOrRestore({
    required String ownerId,
    required String examId,
    required Duration duration,
    bool practice = false,
  }) async {
    try {
      return _attemptFromApi(
        await _api.startMainAttempt(examId, practice ? 'practice' : 'main'),
      );
    } on DioException catch (error) {
      throw _failure(ApiFailure.fromDio(error));
    } on Object {
      throw const AttemptRemoteFailure();
    }
  }

  @override
  Future<AttemptRecord> saveAnswer({
    required String attemptId,
    required int question,
    required int option,
    required int expectedRevision,
  }) async {
    try {
      return _attemptFromApi(
        await _api.saveAttemptAnswer(
          attemptId,
          question,
          ApiAttemptAnswerRequest(
            selectedOption: option,
            expectedRevision: expectedRevision,
          ),
        ),
      );
    } on DioException catch (error) {
      throw _failure(ApiFailure.fromDio(error));
    } on Object {
      throw const AttemptRemoteFailure();
    }
  }

  @override
  Future<AttemptRecord> submit({
    required String attemptId,
    int? expectedRevision,
  }) async {
    try {
      return _attemptFromApi(
        await _api.submitAttempt(attemptId, expectedRevision),
      );
    } on DioException catch (error) {
      throw _failure(ApiFailure.fromDio(error));
    } on Object {
      throw const AttemptRemoteFailure();
    }
  }

  @override
  Future<AttemptRecord?> read({required String attemptId}) async {
    try {
      return _attemptFromApi(await _api.getAttempt(attemptId));
    } on DioException catch (error) {
      final failure = ApiFailure.fromDio(error);
      if (failure.code == 'attempt_not_found') return null;
      throw _failure(failure);
    } on Object {
      throw const AttemptRemoteFailure();
    }
  }

  @override
  Future<Uint8List> readBooklet({required String attemptId}) async {
    try {
      return Uint8List.fromList(await _api.downloadAttemptBooklet(attemptId));
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        throw const AttemptExamUnavailableFailure();
      }
      if (error.response?.statusCode == 403 ||
          error.response?.statusCode == 401) {
        throw const AttemptRejectedFailure();
      }
      throw _failure(ApiFailure.fromDio(error));
    } on Object {
      throw const AttemptRemoteFailure();
    }
  }

  ParticipantExam _examFromApi(ApiParticipantExam exam) => ParticipantExam(
    id: exam.id,
    code: exam.publicSlug,
    title: exam.title,
    questionCount: exam.questionCount,
    durationSeconds: exam.durationSeconds,
    isDescriptive: exam.type == ApiExamType.descriptive,
    practiceEnabled: exam.practiceEnabled,
    practiceAttemptLimit: exam.practiceAttemptLimit,
  );

  AttemptRecord _attemptFromApi(ApiAttempt attempt) => AttemptRecord(
    id: attempt.id,
    examId: attempt.examId,
    deadlineAt: attempt.deadlineAt.toUtc(),
    serverTime: attempt.serverTime?.toUtc(),
    status: switch (attempt.status) {
      'in_progress' => AttemptStatus.inProgress,
      'submitted' => AttemptStatus.submitted,
      _ => AttemptStatus.timedOut,
    },
    revision: attempt.answerRevision,
    answers: attempt.answers.map(
      (question, option) => MapEntry(int.parse(question), option),
    ),
  );

  AttemptFailure _failure(ApiFailure failure) => switch (failure.code) {
    'participant_quota_exceeded' => const ParticipantQuotaFailure(),
    'exam_not_found' ||
    'exam_not_open' ||
    'unsupported_exam' => const AttemptExamUnavailableFailure(),
    'invalid_answer' || 'invalid_request' => const AttemptRejectedFailure(),
    'attempt_closed' => const AttemptDeadlinePassedFailure(),
    'stale_revision' => const AttemptStaleRevisionFailure(),
    'attempt_not_found' => const AttemptExamUnavailableFailure(),
    _ => const AttemptRemoteFailure(),
  };
}
