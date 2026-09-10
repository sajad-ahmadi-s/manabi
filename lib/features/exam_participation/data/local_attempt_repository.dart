import 'package:dart_mappable/dart_mappable.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    this.answers = const {},
  });

  final String id;
  final String ownerId;
  final String examId;
  final DateTime deadlineAt;
  final LocalAttemptStatus status;
  final Map<String, int> answers;
}

@MappableClass()
final class LocalAttemptRecords with LocalAttemptRecordsMappable {
  const LocalAttemptRecords({this.records = const []});

  final List<LocalAttemptRecord> records;
}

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

abstract interface class AttemptRepository {
  Future<LocalAttemptRecord> startOrRestore({
    required String ownerId,
    required String examId,
    required Duration duration,
  });
  Future<LocalAttemptRecord> saveAnswer({
    required String attemptId,
    required int question,
    required int option,
  });
  Future<LocalAttemptRecord> submit({required String attemptId});
  Future<LocalAttemptRecord?> read({required String attemptId});
}

final class LocalAttemptRepository implements AttemptRepository {
  LocalAttemptRepository(this._preferences);

  static const _attemptsKey = 'local_attempts.records';
  final SharedPreferencesAsync _preferences;

  @override
  Future<LocalAttemptRecord> startOrRestore({
    required String ownerId,
    required String examId,
    required Duration duration,
  }) async {
    final records = await _readRecords();
    final index = records.lastIndexWhere(
      (value) => value.ownerId == ownerId && value.examId == examId,
    );
    if (index >= 0) {
      final existing = records[index];
      if (existing.status == LocalAttemptStatus.submitted) return existing;
      if (existing.status == LocalAttemptStatus.inProgress &&
          existing.deadlineAt.isAfter(DateTime.now().toUtc())) {
        return existing;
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
    return attempt;
  }

  @override
  Future<LocalAttemptRecord> saveAnswer({
    required String attemptId,
    required int question,
    required int option,
  }) async {
    final records = await _readRecords();
    final index = records.indexWhere((value) => value.id == attemptId);
    if (index < 0) throw const AttemptDeadlinePassedFailure();
    final current = records[index];
    _ensureWritable(current);
    final updated = _copyWithAnswers(current, {
      ...current.answers,
      '$question': option,
    });
    records[index] = updated;
    await _writeRecords(records);
    return updated;
  }

  @override
  Future<LocalAttemptRecord> submit({required String attemptId}) async {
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
    return updated;
  }

  @override
  Future<LocalAttemptRecord?> read({required String attemptId}) async =>
      (await _readRecords())
          .where((value) => value.id == attemptId)
          .firstOrNull;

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
    answers: value.answers,
  );

  LocalAttemptRecord _copyWithAnswers(
    LocalAttemptRecord value,
    Map<String, int> answers,
  ) => LocalAttemptRecord(
    id: value.id,
    ownerId: value.ownerId,
    examId: value.examId,
    deadlineAt: value.deadlineAt,
    status: value.status,
    answers: answers,
  );
}

extension on Iterable<LocalAttemptRecord> {
  LocalAttemptRecord? get firstOrNull => isEmpty ? null : first;
}
