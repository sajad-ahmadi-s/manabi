enum StudentExamType { multipleChoice, descriptive }

enum StudentAttemptStatus { inProgress, submitted, timedOut }

final class StudentDashboardAttempt {
  const StudentDashboardAttempt({
    required this.id,
    required this.examId,
    required this.title,
    required this.publicCode,
    required this.type,
    required this.status,
    required this.startedAt,
    required this.deadlineAt,
    required this.opensAt,
    required this.closesAt,
    required this.questionCount,
    required this.resultReleased,
    this.submittedAt,
  });

  final String id;
  final String examId;
  final String title;
  final String publicCode;
  final StudentExamType type;
  final StudentAttemptStatus status;
  final DateTime startedAt;
  final DateTime deadlineAt;
  final DateTime opensAt;
  final DateTime closesAt;
  final int questionCount;
  final bool resultReleased;
  final DateTime? submittedAt;
}
