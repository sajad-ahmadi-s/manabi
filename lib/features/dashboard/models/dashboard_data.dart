import 'dashboard_exam.dart';
import 'dashboard_summary.dart';

/// A consistent dashboard read assembled from one repository operation.
final class DashboardData {
  const DashboardData({required this.summary, required this.exams});

  final DashboardSummary summary;
  final List<DashboardExam> exams;
}
