import 'package:dio/dio.dart';

import 'package:manabi/core/network/api_failure.dart';
import 'package:manabi/core/network/api_models.dart';
import 'package:manabi/core/network/azmoon_saz_api.dart';
import 'package:manabi/features/exam_creation/models/exam_creation_type.dart';
import 'package:manabi/features/exam_creation/models/exam_draft.dart';
import 'package:manabi/features/exam_creation/data/exam_repository.dart';

/// Persists organizer exam drafts through the Manabi API.
final class RemoteExamRepository implements ExamRepository {
  RemoteExamRepository(this._api);

  final AzmoonSazApi _api;

  @override
  Future<ExamDraft> saveDraft(ExamDraft draft) async {
    try {
      final request = _requestFromDraft(draft);
      final exam = draft.isPersisted
          ? await _api.updateExam(draft.id, request)
          : await _api.createExam(request);
      return _draftFromApi(exam, draft);
    } on DioException catch (error) {
      throw _examFailure(ApiFailure.fromDio(error));
    } on Object {
      throw const ExamRemoteFailure();
    }
  }

  @override
  Future<List<ExamDraft>> readForOwner(String ownerId) async {
    try {
      final response = await _api.listExams(false);
      return response.items
          .map(
            (exam) => _draftFromApi(
              exam,
              ExamDraft(
                id: exam.id,
                ownerId: ownerId,
                title: exam.title,
                type: _typeFromApi(exam.type),
                questionCount: exam.questionCount,
                durationMinutes: _minutesFromSeconds(exam.durationSeconds),
                opensAt: exam.opensAt,
                closesAt: exam.closesAt,
                negativeMarkNumerator: exam.negativeMarkNumerator,
                negativeMarkDenominator: exam.negativeMarkDenominator,
                practiceEnabled: exam.practiceEnabled,
                practiceAttemptLimit: exam.practiceAttemptLimit,
              ),
            ),
          )
          .toList(growable: false);
    } on DioException catch (error) {
      throw _examFailure(ApiFailure.fromDio(error));
    } on Object {
      throw const ExamRemoteFailure();
    }
  }

  @override
  Future<ExamDraft> publish(ExamDraft draft) async {
    if (!draft.isPersisted) {
      throw const InvalidExamDraftFailure();
    }
    try {
      return _draftFromApi(await _api.publishExam(draft.id), draft);
    } on DioException catch (error) {
      throw _examFailure(ApiFailure.fromDio(error));
    } on Object {
      throw const ExamRemoteFailure();
    }
  }

  @override
  Future<void> cancel({required String ownerId, required String examId}) async {
    try {
      await _api.cancelExam(examId);
    } on DioException catch (error) {
      throw _examFailure(ApiFailure.fromDio(error));
    }
  }

  @override
  Future<void> archive({
    required String ownerId,
    required String examId,
  }) async {
    try {
      await _api.archiveExam(examId);
    } on DioException catch (error) {
      throw _examFailure(ApiFailure.fromDio(error));
    }
  }

  ApiUpsertExamRequest _requestFromDraft(ExamDraft draft) =>
      ApiUpsertExamRequest(
        title: draft.title.trim(),
        type: switch (draft.type) {
          ExamCreationType.multipleChoice => ApiExamType.multipleChoice,
          ExamCreationType.descriptive => ApiExamType.descriptive,
        },
        questionCount: draft.questionCount,
        opensAt: draft.opensAt.toUtc(),
        closesAt: draft.closesAt.toUtc(),
        durationSeconds: draft.durationMinutes * Duration.secondsPerMinute,
        negativeMarkNumerator: draft.negativeMarkNumerator,
        negativeMarkDenominator: draft.negativeMarkDenominator,
        practiceEnabled: draft.practiceEnabled,
        practiceAttemptLimit: draft.practiceAttemptLimit,
      );

  ExamDraft _draftFromApi(ApiExam exam, ExamDraft source) => ExamDraft(
    id: exam.id,
    ownerId: source.ownerId,
    title: exam.title,
    type: _typeFromApi(exam.type),
    questionCount: exam.questionCount,
    durationMinutes: _minutesFromSeconds(exam.durationSeconds),
    opensAt: exam.opensAt.toUtc(),
    closesAt: exam.closesAt.toUtc(),
    isPersisted: true,
    published: exam.lifecycle != 'draft',
    bookletFileId: exam.bookletFileId,
    scheduleLabel: source.scheduleLabel,
    negativeMarkNumerator: exam.negativeMarkNumerator,
    negativeMarkDenominator: exam.negativeMarkDenominator,
    practiceEnabled: exam.practiceEnabled,
    practiceAttemptLimit: exam.practiceAttemptLimit,
  );

  ExamCreationType _typeFromApi(ApiExamType type) => switch (type) {
    ApiExamType.multipleChoice => ExamCreationType.multipleChoice,
    ApiExamType.descriptive => ExamCreationType.descriptive,
  };

  int _minutesFromSeconds(int seconds) =>
      (seconds / Duration.secondsPerMinute).ceil();

  ExamDraftFailure _examFailure(ApiFailure failure) => switch (failure.code) {
    'invalid_exam' || 'invalid_request' => const InvalidExamDraftFailure(),
    'invalid_session' ||
    'access_denied' ||
    'exam_not_found' ||
    'invalid_exam_state' => const ExamUnavailableFailure(),
    'quota_exceeded' => const ExamQuotaExceededFailure(),
    _ => const ExamRemoteFailure(),
  };
}
