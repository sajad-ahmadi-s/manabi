part of 'participation_cubit.dart';

enum ParticipationStatus { initial, loading, success, error }

enum ParticipationEvent {
  rejected,
  unavailable,
  stale,
  restored,
  closed,
  results,
  previewFinished,
  practiceFinished,
}

@MappableClass(generateMethods: GenerateMethods.copy | GenerateMethods.equals)
final class ParticipationState with ParticipationStateMappable {
  const ParticipationState({
    this.status = ParticipationStatus.initial,
    this.record,
    this.question = 1,
    this.answers = const {},
    this.localDeadline,
    this.remaining = Duration.zero,
    this.pendingQuestion,
    this.pendingOption,
    this.saving = false,
    this.submitting = false,
    this.refreshPending = false,
    this.issue,
    this.event,
    this.booklet,
    this.bookletIssue,
    this.bookletLoading = false,
    this.bookletVisible = false,
  });

  final ParticipationStatus status;
  final AttemptRecord? record;
  final int question;
  final Map<int, int> answers;
  final DateTime? localDeadline;
  final Duration remaining;
  final int? pendingQuestion;
  final int? pendingOption;
  final bool saving;
  final bool submitting;
  final bool refreshPending;
  final AttemptIssue? issue;
  final ParticipationEvent? event;
  final Uint8List? booklet;
  final BookletIssue? bookletIssue;
  final bool bookletLoading;
  final bool bookletVisible;

  bool get busy =>
      saving || submitting || status == ParticipationStatus.loading;
  bool get canWrite =>
      status == ParticipationStatus.success &&
      !busy &&
      !refreshPending &&
      record?.status == AttemptStatus.inProgress &&
      remaining > Duration.zero;
}
