part of 'exam_access_cubit.dart';

enum ExamAccessStatus { initial, loading, success, error }

@MappableClass()
final class ExamAccessState with ExamAccessStateMappable {
  const ExamAccessState({
    this.status = ExamAccessStatus.initial,
    this.exam,
    this.errorCode,
  });

  final ExamAccessStatus status;
  final ParticipantExam? exam;
  final String? errorCode;
}
