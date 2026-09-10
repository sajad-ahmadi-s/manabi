import 'package:shared_preferences/shared_preferences.dart';

import '../../../shared/local_exam_record.dart';
import '../models/exam_creation_type.dart';

final class LocalExamDraft {
  const LocalExamDraft({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.type,
    required this.questionCount,
    required this.durationMinutes,
    this.bookletFileId,
    this.scheduleLabel,
  });

  final String id;
  final String ownerId;
  final String title;
  final ExamCreationType type;
  final int questionCount;
  final int durationMinutes;
  final String? bookletFileId;
  final String? scheduleLabel;
}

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

abstract interface class ExamRepository {
  Future<LocalExamDraft> saveDraft(LocalExamDraft draft);
  Future<List<LocalExamDraft>> readForOwner(String ownerId);
}

final class LocalExamRepository implements ExamRepository {
  LocalExamRepository(this._preferences);

  static const examsKey = 'local_exams.records';
  final SharedPreferencesAsync _preferences;

  @override
  Future<LocalExamDraft> saveDraft(LocalExamDraft draft) async {
    if (draft.title.trim().isEmpty ||
        draft.questionCount <= 0 ||
        draft.durationMinutes <= 0) {
      throw const InvalidExamDraftFailure();
    }
    final records = await _readRecords();
    final record = _encode(draft);
    final index = records.indexWhere((value) => value.id == draft.id);
    if (index == -1 &&
        records.where((value) => value.ownerId == draft.ownerId).length >=
            await _examLimit(draft.ownerId)) {
      throw const ExamQuotaExceededFailure();
    }
    if (index == -1) {
      records.add(record);
    } else {
      records[index] = record;
    }
    await _preferences.setString(
      examsKey,
      LocalExamRecords(records: records).toJson(),
    );
    return draft;
  }

  @override
  Future<List<LocalExamDraft>> readForOwner(String ownerId) async {
    return (await _readRecords())
        .where((value) => value.ownerId == ownerId)
        .map(_decode)
        .toList();
  }

  Future<List<LocalExamRecord>> _readRecords() async {
    final raw = await _preferences.getString(examsKey);
    if (raw == null || raw.isEmpty) return [];
    return LocalExamRecordsMapper.fromJson(raw).records;
  }

  LocalExamRecord _encode(LocalExamDraft draft) => LocalExamRecord(
    id: draft.id,
    ownerId: draft.ownerId,
    title: draft.title.trim(),
    type: draft.type.name,
    questionCount: draft.questionCount,
    durationMinutes: draft.durationMinutes,
    bookletFileId: draft.bookletFileId,
    scheduleLabel: draft.scheduleLabel,
  );

  LocalExamDraft _decode(LocalExamRecord value) => LocalExamDraft(
    id: value.id,
    ownerId: value.ownerId,
    title: value.title,
    type: ExamCreationType.values.byName(value.type),
    questionCount: value.questionCount,
    durationMinutes: value.durationMinutes,
    bookletFileId: value.bookletFileId,
    scheduleLabel: value.scheduleLabel,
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
