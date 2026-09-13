part of 'dashboard_cubit.dart';

enum DashboardStatus { initial, loading, success, error }

@MappableClass()
final class DashboardState with DashboardStateMappable {
  const DashboardState({
    this.status = DashboardStatus.initial,
    this.summary,
    this.exams = const [],
    this.studentAttempts = const [],
    this.errorMessage,
  });

  final DashboardStatus status;
  final DashboardSummary? summary;
  final List<DashboardExam> exams;
  final List<StudentDashboardAttempt> studentAttempts;
  final String? errorMessage;
}
