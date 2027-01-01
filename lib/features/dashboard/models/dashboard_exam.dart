import 'package:dart_mappable/dart_mappable.dart';

import 'package:manabi/features/dashboard/models/student_dashboard_attempt.dart';

part 'dashboard_exam.mapper.dart';

enum DashboardExamStatus { draft, scheduled, active, closed }

@MappableClass()
final class DashboardExam with DashboardExamMappable {
  const DashboardExam({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.status,
    required this.participantCount,
    required this.questionCount,
    required this.durationMinutes,
    this.participantsKnown = true,
    this.studentStatus,
    this.studentResultReleased,
    this.isDescriptive = false,
    this.scheduleLabel,
    this.opensAt,
    this.closesAt,
    this.bookletFileId,
    this.publicCode,
  });

  final String id;
  final String ownerId;
  final String title;
  final DashboardExamStatus status;
  final int participantCount;
  final int questionCount;
  final int durationMinutes;
  final bool participantsKnown;
  final StudentAttemptStatus? studentStatus;
  final bool? studentResultReleased;
  final bool isDescriptive;
  final String? scheduleLabel;
  final DateTime? opensAt;
  final DateTime? closesAt;
  final String? bookletFileId;
  final String? publicCode;
}
