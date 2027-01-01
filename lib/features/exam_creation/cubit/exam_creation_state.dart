part of 'exam_creation_cubit.dart';

@MappableClass()
final class ExamCreationState with ExamCreationStateMappable {
  const ExamCreationState({
    required this.id,
    required this.opensAt,
    required this.closesAt,
    this.saving = false,
    this.publishing = false,
    this.loadingContent = false,
    this.uploading = false,
    this.keyChanged = false,
    this.showErrors = false,
    this.bookletName,
    this.uploadError,
    this.saveError,
    this.keyError,
    this.answers,
    this.title = '',
    this.type = ExamCreationType.multipleChoice,
    this.questionCount = 20,
    this.durationMinutes = 60,
    this.isPersisted = false,
    this.bookletFileId,
    this.negativeMarkNumerator = 0,
    this.negativeMarkDenominator = 1,
    this.practiceEnabled = false,
    this.practiceAttemptLimit = 0,
  });

  final bool saving;
  final bool publishing;
  final bool loadingContent;
  final bool uploading;
  final bool keyChanged;
  final bool showErrors;
  final String? bookletName;
  final String? uploadError;
  final String? saveError;
  final String? keyError;
  final Map<int, int>? answers;
  bool get validBasics =>
      validTitle(title) &&
      validCount(questionCount) &&
      validDuration(durationMinutes) &&
      (!practiceEnabled || practiceAttemptLimit > 0);
  int? get answered =>
      answers == null ? null : relevantAnswers(answers!, questionCount).length;
  bool get removesAnswers =>
      validBasics &&
      answers != null &&
      (type == ExamCreationType.descriptive
          ? answers!.isNotEmpty
          : answered != answers!.length);
  bool get busy => saving || publishing || uploading || loadingContent;
  final String id;
  final String title;
  final ExamCreationType type;
  final int questionCount;
  final int durationMinutes;
  final DateTime opensAt;
  final DateTime closesAt;
  final bool isPersisted;
  final String? bookletFileId;
  final int negativeMarkNumerator;
  final int negativeMarkDenominator;
  final bool practiceEnabled;
  final int practiceAttemptLimit;
}
