part of 'results_cubit.dart';

enum ResultsStatus { initial, loading, success, error }

enum ExportStatus { idle, exporting, success, failed, unsupported }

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
    this.exportStatus = ExportStatus.idle,
    this.exportFormat,
  });

  final ResultsStatus status;
  final ResultsView view;
  final OrganizerExamResults? organizerResults;
  final StudentExamResult? studentResult;
  final String? errorCode;
  final bool isReleasing;
  final ExportStatus exportStatus;
  final String? exportFormat;
  bool get busy =>
      status == ResultsStatus.loading ||
      isReleasing ||
      exportStatus == ExportStatus.exporting;
}
