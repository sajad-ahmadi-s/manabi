enum AttemptStatus { inProgress, submitted, timedOut }

final class AttemptRecord {
  const AttemptRecord({
    required this.id,
    required this.examId,
    required this.deadlineAt,
    required this.status,
    required this.revision,
    this.answers = const {},
  });

  final String id;
  final String examId;
  final DateTime deadlineAt;
  final AttemptStatus status;
  final int revision;
  final Map<int, int> answers;
}
