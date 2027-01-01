import 'package:dart_mappable/dart_mappable.dart';

part 'result_entry.mapper.dart';

@MappableClass()
final class ResultEntry with ResultEntryMappable {
  const ResultEntry({
    required this.attemptId,
    required this.studentId,
    required this.studentDisplayName,
    required this.score,
    required this.maxScore,
    required this.percentage,
    required this.correctCount,
    required this.wrongCount,
    required this.unansweredCount,
    required this.rank,
  });

  final String attemptId;
  final String studentId;
  final String studentDisplayName;
  final double score;
  final double maxScore;
  final double percentage;
  final int correctCount;
  final int wrongCount;
  final int unansweredCount;
  final int rank;
  bool get hasQuestionCounts => correctCount + wrongCount + unansweredCount > 0;
}
