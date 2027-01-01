part of 'dashboard_cubit.dart';

enum DashboardStatus { initial, loading, success, error }

@MappableClass()
final class DashboardState with DashboardStateMappable {
  const DashboardState({
    this.status = DashboardStatus.initial,
    this.summary,
    this.pendingExamId,
    this.exams = const [],
    this.studentAttempts = const [],
    this.errorMessage,
  });

  final String? pendingExamId;
  final DashboardStatus status;
  final DashboardSummary? summary;
  final List<DashboardExam> exams;
  final List<StudentDashboardAttempt> studentAttempts;
  final String? errorMessage;
}
