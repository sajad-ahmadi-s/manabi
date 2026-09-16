import 'package:dart_mappable/dart_mappable.dart';

import 'package:azmoon_saz/features/results/models/result_entry.dart';

part 'student_exam_result.mapper.dart';

@MappableClass()
final class StudentExamResult with StudentExamResultMappable {
  const StudentExamResult.pending({required this.examId, this.examTitle})
    : released = false,
      finalizedAt = null,
      result = null;

  const StudentExamResult.released({
    required this.examId,
    required this.examTitle,
    required this.finalizedAt,
    required this.result,
  }) : released = true;

  final String examId;
  final String? examTitle;
  final bool released;
  final DateTime? finalizedAt;
  final ResultEntry? result;
}
