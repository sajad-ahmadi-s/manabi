import 'package:dart_mappable/dart_mappable.dart';

part 'participant_exam.mapper.dart';

@MappableClass()
final class ParticipantExam with ParticipantExamMappable {
  const ParticipantExam({
    required this.id,
    required this.code,
    required this.title,
    required this.questionCount,
    required this.durationSeconds,
    this.isDescriptive = false,
    this.practiceEnabled = false,
    this.practiceAttemptLimit = 0,
  });

  final String id;
  final String code;
  final String title;
  final int questionCount;
  final int durationSeconds;
  final bool isDescriptive;
  final bool practiceEnabled;
  final int practiceAttemptLimit;
}
