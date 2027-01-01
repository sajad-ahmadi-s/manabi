import 'package:manabi/features/exam_creation/models/exam_draft.dart';

sealed class ExamDraftFailure implements Exception {
  const ExamDraftFailure(this.code);

  final String code;
}

final class InvalidExamDraftFailure extends ExamDraftFailure {
  const InvalidExamDraftFailure() : super('invalid_exam_draft');
}

final class ExamQuotaExceededFailure extends ExamDraftFailure {
  const ExamQuotaExceededFailure() : super('exam_quota_exceeded');
}

final class ExamRemoteFailure extends ExamDraftFailure {
  const ExamRemoteFailure() : super('exam_remote_failure');
}

final class ExamUnavailableFailure extends ExamDraftFailure {
  const ExamUnavailableFailure() : super('exam_unavailable');
}

abstract interface class ExamRepository {
  Future<ExamDraft> saveDraft(ExamDraft draft);
  Future<List<ExamDraft>> readForOwner(String ownerId);
  Future<ExamDraft> publish(ExamDraft draft);
  Future<void> cancel({required String ownerId, required String examId});
  Future<void> archive({required String ownerId, required String examId});
}
