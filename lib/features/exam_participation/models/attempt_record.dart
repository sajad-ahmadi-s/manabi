enum AttemptStatus { inProgress, submitted, timedOut }

final class AttemptRecord {
  AttemptRecord({
    required this.id,
    required this.examId,
    required this.deadlineAt,
    this.serverTime,
    required this.status,
    required this.revision,
    Map<int, int> answers = const {},
  }) : answers = Map.unmodifiable(answers);

  final String id;
  final String examId;
  final DateTime deadlineAt;
  final DateTime? serverTime;
  final AttemptStatus status;
  final int revision;
  final Map<int, int> answers;
}
