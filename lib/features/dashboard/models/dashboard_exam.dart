import 'package:dart_mappable/dart_mappable.dart';

part 'dashboard_exam.mapper.dart';

enum DashboardExamStatus { draft, scheduled, active, closed }

@MappableClass()
final class DashboardExam with DashboardExamMappable {
  const DashboardExam({
    required this.id,
    required this.title,
    required this.status,
    required this.participantCount,
    required this.questionCount,
    this.scheduleLabel,
  });

  final String id;
  final String title;
  final DashboardExamStatus status;
  final int participantCount;
  final int questionCount;
  final String? scheduleLabel;
}
