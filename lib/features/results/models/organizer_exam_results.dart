import 'package:dart_mappable/dart_mappable.dart';

import 'package:azmoon_saz/features/results/models/result_entry.dart';

part 'organizer_exam_results.mapper.dart';

@MappableClass()
final class OrganizerExamResults with OrganizerExamResultsMappable {
  const OrganizerExamResults({
    required this.examId,
    required this.examTitle,
    required this.released,
    required this.attempts,
    this.finalizedAt,
  });

  final String examId;
  final String examTitle;
  final bool released;
  final List<ResultEntry> attempts;
  final DateTime? finalizedAt;
}
