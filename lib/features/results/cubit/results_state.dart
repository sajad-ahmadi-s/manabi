part of 'results_cubit.dart';

enum ResultsStatus { initial, loading, success, error }

enum ResultsView { organizer, student }

@MappableClass()
final class ResultsState with ResultsStateMappable {
  const ResultsState({
    this.status = ResultsStatus.initial,
    this.view = ResultsView.student,
    this.organizerResults,
    this.studentResult,
    this.errorCode,
    this.isReleasing = false,
  });

  final ResultsStatus status;
  final ResultsView view;
  final OrganizerExamResults? organizerResults;
  final StudentExamResult? studentResult;
  final String? errorCode;
  final bool isReleasing;
}
