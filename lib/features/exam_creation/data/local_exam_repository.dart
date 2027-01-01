import 'package:shared_preferences/shared_preferences.dart';

import 'package:manabi/shared/local_exam_record.dart';
import 'package:manabi/features/exam_creation/models/exam_draft.dart';
import 'package:manabi/features/exam_creation/models/exam_creation_type.dart';
import 'package:manabi/features/exam_creation/data/exam_repository.dart';

final class LocalExamRepository implements ExamRepository {
  LocalExamRepository(this._preferences);

  static const examsKey = 'local_exams.records';
  final SharedPreferencesAsync _preferences;

  @override
  Future<ExamDraft> saveDraft(ExamDraft draft) async {
    if (draft.title.trim().isEmpty ||
        draft.questionCount <= 0 ||
        draft.durationMinutes <= 0) {
      throw const InvalidExamDraftFailure();
    }
    final records = await _readRecords();
    final index = records.indexWhere(
      (value) => value.id == draft.id && value.ownerId == draft.ownerId,
    );
    if (index == -1 &&
        records.where((value) => value.ownerId == draft.ownerId).length >=
            await _examLimit(draft.ownerId)) {
      throw const ExamQuotaExceededFailure();
    }
    if (index == -1) {
      records.add(_encode(draft));
    } else {
      final existing = records[index];
      records[index] = _encode(
        ExamDraft(
          id: draft.id,
          ownerId: draft.ownerId,
          title: draft.title,
          type: draft.type,
          questionCount: draft.questionCount,
          durationMinutes: draft.durationMinutes,
          opensAt: draft.opensAt,
          closesAt: draft.closesAt,
          isPersisted: true,
          published: draft.published || existing.published,
          bookletFileId: draft.bookletFileId ?? existing.bookletFileId,
          scheduleLabel: draft.scheduleLabel ?? existing.scheduleLabel,
          negativeMarkNumerator: draft.negativeMarkNumerator,
          negativeMarkDenominator: draft.negativeMarkDenominator,
          practiceEnabled: draft.practiceEnabled,
          practiceAttemptLimit: draft.practiceAttemptLimit,
        ),
      );
    }
    await _preferences.setString(
      examsKey,
      LocalExamRecords(records: records).toJson(),
    );
    return draft.copyWith(isPersisted: true);
  }

  @override
  Future<List<ExamDraft>> readForOwner(String ownerId) async {
    return (await _readRecords())
        .where((value) => value.ownerId == ownerId)
        .map(_decode)
        .toList();
  }

  @override
  Future<ExamDraft> publish(ExamDraft draft) =>
      saveDraft(draft.copyWith(published: true));

  @override
  Future<void> cancel({required String ownerId, required String examId}) async {
    final records = await _readRecords();
    records.removeWhere(
      (record) => record.id == examId && record.ownerId == ownerId,
    );
    await _preferences.setString(
      examsKey,
      LocalExamRecords(records: records).toJson(),
    );
  }

  @override
  Future<void> archive({required String ownerId, required String examId}) =>
      cancel(ownerId: ownerId, examId: examId);

  Future<List<LocalExamRecord>> _readRecords() async {
    final raw = await _preferences.getString(examsKey);
    if (raw == null || raw.isEmpty) return [];
    return LocalExamRecordsMapper.fromJson(raw).records;
  }

  LocalExamRecord _encode(ExamDraft draft) => LocalExamRecord(
    id: draft.id,
    ownerId: draft.ownerId,
    title: draft.title.trim(),
    type: draft.type.name,
    questionCount: draft.questionCount,
    durationMinutes: draft.durationMinutes,
    published: draft.published,
    bookletFileId: draft.bookletFileId,
    scheduleLabel: draft.scheduleLabel,
    opensAt: draft.opensAt.toUtc(),
    closesAt: draft.closesAt.toUtc(),
    negativeMarkNumerator: draft.negativeMarkNumerator,
    negativeMarkDenominator: draft.negativeMarkDenominator,
    practiceEnabled: draft.practiceEnabled,
    practiceAttemptLimit: draft.practiceAttemptLimit,
  );

  ExamDraft _decode(LocalExamRecord value) => ExamDraft(
    id: value.id,
    ownerId: value.ownerId,
    title: value.title,
    type: ExamCreationType.values.byName(value.type),
    questionCount: value.questionCount,
    durationMinutes: value.durationMinutes,
    opensAt:
        value.opensAt?.toUtc() ??
        DateTime.now().toUtc().add(const Duration(days: 1)),
    closesAt:
        value.closesAt?.toUtc() ??
        DateTime.now().toUtc().add(const Duration(days: 1, hours: 2)),
    isPersisted: true,
    published: value.published,
    bookletFileId: value.bookletFileId,
    scheduleLabel: value.scheduleLabel,
    negativeMarkNumerator: value.negativeMarkNumerator,
    negativeMarkDenominator: value.negativeMarkDenominator,
    practiceEnabled: value.practiceEnabled,
    practiceAttemptLimit: value.practiceAttemptLimit,
  );

  Future<int> _examLimit(String ownerId) async {
    final plan = await _preferences.getString('subscription.$ownerId.plan');
    return switch (plan) {
      'monthly' => 25,
      'annual' => 100,
      _ => 3,
    };
  }
}
