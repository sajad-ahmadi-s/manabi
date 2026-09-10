part of 'exam_creation_cubit.dart';

@MappableClass()
final class ExamCreationState with ExamCreationStateMappable {
  const ExamCreationState({
    this.id = 'draft-new',
    this.title = '',
    this.type = ExamCreationType.multipleChoice,
    this.questionCount = 20,
    this.durationMinutes = 60,
    this.bookletFileId,
  });

  final String id;
  final String title;
  final ExamCreationType type;
  final int questionCount;
  final int durationMinutes;
  final String? bookletFileId;
}
