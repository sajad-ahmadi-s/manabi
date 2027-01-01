import 'package:manabi/features/exam_participation/data/attempt_repository.dart';
import 'package:manabi/features/exam_participation/models/attempt_record.dart';

enum AttemptIssue {
  quota,
  unavailable,
  rejected,
  closed,
  stale,
  remote,
  restore,
  verifySubmission,
  result,
}

AttemptIssue attemptIssue(Object error) => switch (error) {
  ParticipantQuotaFailure() => AttemptIssue.quota,
  AttemptExamUnavailableFailure() => AttemptIssue.unavailable,
  AttemptRejectedFailure() => AttemptIssue.rejected,
  AttemptAlreadySubmittedFailure() ||
  AttemptDeadlinePassedFailure() => AttemptIssue.closed,
  AttemptStaleRevisionFailure() => AttemptIssue.stale,
  _ => AttemptIssue.remote,
};

bool needsReconciliation(AttemptIssue issue) => switch (issue) {
  AttemptIssue.stale || AttemptIssue.remote || AttemptIssue.closed => true,
  _ => false,
};

bool matchesAttempt(
  AttemptRecord? value, {
  required String examId,
  required String? id,
  required int revision,
}) =>
    value != null &&
    value.id.isNotEmpty &&
    value.examId == examId &&
    (id == null || value.id == id) &&
    value.revision >= revision;

bool canStartPractice({
  required bool enabled,
  required int limit,
  required int used,
}) => enabled && used < limit;

bool validQuestion(int question, int count) =>
    question >= 1 && question <= count;

bool validSelection(int question, int count, int option) =>
    validQuestion(question, count) && option >= 0 && option <= 3;

bool confirmsAnswer(
  AttemptRecord saved,
  AttemptRecord previous,
  int question,
  int option,
) =>
    matchesAttempt(
      saved,
      examId: previous.examId,
      id: previous.id,
      revision: previous.revision + 1,
    ) &&
    saved.answers[question] == option;

bool confirmsSubmit(AttemptRecord submitted, AttemptRecord previous) =>
    submitted.status == AttemptStatus.submitted &&
    matchesAttempt(
      submitted,
      examId: previous.examId,
      id: previous.id,
      revision: previous.revision,
    );

Map<int, int> pendingAnswers(Map<int, int> answers, int question, int option) =>
    Map.unmodifiable({...answers, question: option});

// Keep the original absolute deadline for identity and use a local clock
// projection only for the countdown. Older servers omit the clock sample.
DateTime projectedDeadline(AttemptRecord record, DateTime received) {
  final sample = record.serverTime;
  if (sample == null) return record.deadlineAt;
  return received.add(record.deadlineAt.difference(sample));
}

Duration timeLeft(DateTime deadline, DateTime now) =>
    deadline.isAfter(now) ? deadline.difference(now) : Duration.zero;

String countdownLabel(Duration remaining) {
  final seconds = (remaining.inMicroseconds / Duration.microsecondsPerSecond)
      .ceil();
  final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
  return '$minutes:${(seconds % 60).toString().padLeft(2, '0')}';
}

enum BookletIssue { missing, denied, unavailable, invalid }

BookletIssue? checkBooklet(List<int>? bytes) {
  if (bytes == null) return BookletIssue.missing;
  if (bytes.length < 5 || String.fromCharCodes(bytes.take(5)) != '%PDF-') {
    return BookletIssue.invalid;
  }
  return null;
}

AttemptRecord previewSnapshot(String examId, DateTime now, Duration duration) =>
    AttemptRecord(
      id: 'preview',
      examId: examId,
      deadlineAt: now.add(duration),
      status: AttemptStatus.inProgress,
      revision: 0,
    );

AttemptRecord finishedPreview(AttemptRecord preview, Map<int, int> answers) =>
    AttemptRecord(
      id: preview.id,
      examId: preview.examId,
      deadlineAt: preview.deadlineAt,
      status: AttemptStatus.submitted,
      revision: preview.revision,
      answers: answers,
    );
