part of 'exam_creation_cubit.dart';

@MappableClass()
final class ExamCreationState with ExamCreationStateMappable {
  const ExamCreationState({
    required this.id,
    required this.opensAt,
    required this.closesAt,
    this.title = '',
    this.type = ExamCreationType.multipleChoice,
    this.questionCount = 20,
    this.durationMinutes = 60,
    this.isPersisted = false,
    this.bookletFileId,
  });

  final String id;
  final String title;
  final ExamCreationType type;
  final int questionCount;
  final int durationMinutes;
  final DateTime opensAt;
  final DateTime closesAt;
  final bool isPersisted;
  final String? bookletFileId;
}
