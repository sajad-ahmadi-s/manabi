import 'dart:typed_data';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azmoon_saz/features/exam_participation/models/attempt_record.dart';
import 'package:azmoon_saz/features/exam_participation/models/participant_exam.dart';
import 'package:azmoon_saz/features/exam_participation/data/attempt_repository.dart';

part 'local_attempt_repository.mapper.dart';

@MappableEnum()
enum LocalAttemptStatus { inProgress, submitted, timedOut }

@MappableClass()
final class LocalAttemptRecord with LocalAttemptRecordMappable {
  const LocalAttemptRecord({
    required this.id,
    required this.ownerId,
    required this.examId,
    required this.deadlineAt,
    required this.status,
    this.revision = 0,
    this.answers = const {},
  });

  final String id;
  final String ownerId;
  final String examId;
  final DateTime deadlineAt;
  final LocalAttemptStatus status;
  final int revision;
  final Map<String, int> answers;
}

@MappableClass()
final class LocalAttemptRecords with LocalAttemptRecordsMappable {
  const LocalAttemptRecords({this.records = const []});

  final List<LocalAttemptRecord> records;
}

final class LocalAttemptRepository implements AttemptRepository {
  LocalAttemptRepository(this._preferences);

  static const _attemptsKey = 'local_attempts.records';
  final SharedPreferencesAsync _preferences;

  @override
  bool get isServerBacked => false;

  @override
  Future<ParticipantExam> resolveExamCode(String code) =>
      Future.error(const AttemptExamUnavailableFailure());

  @override
  Future<AttemptRecord> startOrRestore({
    required String ownerId,
    required String examId,
    required Duration duration,
    bool practice = false,
  }) async {
    final records = await _readRecords();
    final index = records.lastIndexWhere(
      (value) => value.ownerId == ownerId && value.examId == examId,
    );
    if (index >= 0) {
      final existing = records[index];
      if (existing.status == LocalAttemptStatus.submitted) {
        return _recordFromLocal(existing);
      }
      if (existing.status == LocalAttemptStatus.inProgress &&
          existing.deadlineAt.isAfter(DateTime.now().toUtc())) {
        return _recordFromLocal(existing);
      }
      if (existing.status == LocalAttemptStatus.inProgress) {
        records[index] = _copyWithStatus(existing, LocalAttemptStatus.timedOut);
      }
      await _writeRecords(records);
    }
    final now = DateTime.now().toUtc();
    final attempt = LocalAttemptRecord(
      id: 'attempt-${now.microsecondsSinceEpoch}',
      ownerId: ownerId,
      examId: examId,
      deadlineAt: now.add(duration),
      status: LocalAttemptStatus.inProgress,
    );
    records.add(attempt);
    await _writeRecords(records);
    return _recordFromLocal(attempt);
  }

  @override
  Future<AttemptRecord> saveAnswer({
    required String attemptId,
    required int question,
    required int option,
    required int expectedRevision,
  }) async {
    final records = await _readRecords();
    final index = records.indexWhere((value) => value.id == attemptId);
    if (index < 0) throw const AttemptDeadlinePassedFailure();
    final current = records[index];
    _ensureWritable(current);
    if (current.revision != expectedRevision) {
      throw const AttemptStaleRevisionFailure();
    }
    final updated = _copyWithAnswers(current, {
      ...current.answers,
      '$question': option,
    }, current.revision + 1);
    records[index] = updated;
    await _writeRecords(records);
    return _recordFromLocal(updated);
  }

  @override
  Future<AttemptRecord> submit({required String attemptId}) async {
    final records = await _readRecords();
    final index = records.indexWhere((value) => value.id == attemptId);
    if (index < 0) throw const AttemptDeadlinePassedFailure();
    final current = records[index];
    if (current.status == LocalAttemptStatus.submitted) {
      throw const AttemptAlreadySubmittedFailure();
    }
    _ensureWritable(current);
    final updated = _copyWithStatus(current, LocalAttemptStatus.submitted);
    records[index] = updated;
    await _writeRecords(records);
    return _recordFromLocal(updated);
  }

  @override
  Future<AttemptRecord?> read({required String attemptId}) async {
    final attempt = (await _readRecords())
        .where((value) => value.id == attemptId)
        .firstOrNull;
    return attempt == null ? null : _recordFromLocal(attempt);
  }

  @override
  Future<Uint8List> readBooklet({required String attemptId}) =>
      Future.error(const AttemptExamUnavailableFailure());

  void _ensureWritable(LocalAttemptRecord attempt) {
    if (attempt.status == LocalAttemptStatus.submitted) {
      throw const AttemptAlreadySubmittedFailure();
    }
    if (attempt.deadlineAt.isBefore(DateTime.now().toUtc())) {
      throw const AttemptDeadlinePassedFailure();
    }
  }

  Future<List<LocalAttemptRecord>> _readRecords() async {
    final raw = await _preferences.getString(_attemptsKey);
    if (raw == null || raw.isEmpty) return [];
    return LocalAttemptRecordsMapper.fromJson(raw).records;
  }

  Future<void> _writeRecords(List<LocalAttemptRecord> records) => _preferences
      .setString(_attemptsKey, LocalAttemptRecords(records: records).toJson());

  LocalAttemptRecord _copyWithStatus(
    LocalAttemptRecord value,
    LocalAttemptStatus status,
  ) => LocalAttemptRecord(
    id: value.id,
    ownerId: value.ownerId,
    examId: value.examId,
    deadlineAt: value.deadlineAt,
    status: status,
    revision: value.revision,
    answers: value.answers,
  );

  LocalAttemptRecord _copyWithAnswers(
    LocalAttemptRecord value,
    Map<String, int> answers,
    int revision,
  ) => LocalAttemptRecord(
    id: value.id,
    ownerId: value.ownerId,
    examId: value.examId,
    deadlineAt: value.deadlineAt,
    status: value.status,
    revision: revision,
    answers: answers,
  );

  AttemptRecord _recordFromLocal(LocalAttemptRecord attempt) => AttemptRecord(
    id: attempt.id,
    examId: attempt.examId,
    deadlineAt: attempt.deadlineAt,
    status: switch (attempt.status) {
      LocalAttemptStatus.inProgress => AttemptStatus.inProgress,
      LocalAttemptStatus.submitted => AttemptStatus.submitted,
      LocalAttemptStatus.timedOut => AttemptStatus.timedOut,
    },
    revision: attempt.revision,
    answers: attempt.answers.map(
      (question, option) => MapEntry(int.parse(question), option),
    ),
  );
}

extension on Iterable<LocalAttemptRecord> {
  LocalAttemptRecord? get firstOrNull => isEmpty ? null : first;
}
