import 'package:azmoon_saz/features/dashboard/models/dashboard_exam.dart';
import 'package:azmoon_saz/features/dashboard/models/dashboard_summary.dart';
import 'package:azmoon_saz/features/dashboard/models/student_dashboard_attempt.dart';

/// A consistent dashboard read assembled from one repository operation.
final class DashboardData {
  const DashboardData({
    required this.summary,
    required this.exams,
    this.studentAttempts = const [],
  });

  final DashboardSummary summary;
  final List<DashboardExam> exams;
  final List<StudentDashboardAttempt> studentAttempts;
}
