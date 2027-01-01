import 'dart:async';
import 'dart:typed_data';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:manabi/features/exam_creation/data/local_file_storage_repository.dart';
import 'package:manabi/features/exam_participation/data/attempt_repository.dart';
import 'package:manabi/features/exam_participation/logic/attempt_rules.dart';
import 'package:manabi/features/exam_participation/models/attempt_record.dart';
import 'package:manabi/features/results/data/local_results_repository.dart';

part 'participation_state.dart';
part 'participation_cubit.mapper.dart';

final class ParticipationCubit extends Cubit<ParticipationState> {
  ParticipationCubit({
    required this._repository,
    required this.ownerId,
    required this.examId,
    required this.questionCount,
    required this.duration,
    this.attemptId,
    this.practice = false,
    this.preview = false,
    this.writtenPreview = false,
    this.examOwnerId,
    this.bookletFileId,
    this._results,
    this._files,
    DateTime Function()? now,
  }) : assert(!writtenPreview || preview),
       assert(!preview || !practice),
       _now =
           now ?? (_repository.isServerBacked ? _elapsedClock() : DateTime.now),
       super(const ParticipationState());

  final AttemptRepository _repository;
  final ObjectiveResultRepository? _results;
  final FileStorageRepository? _files;
  final DateTime Function() _now;
  final String ownerId;
  final String examId;
  final String? attemptId;
  final String? examOwnerId;
  final String? bookletFileId;
  final int questionCount;
  final Duration duration;
  final bool practice;
  final bool preview;
  final bool writtenPreview;

  bool get serverBacked => _repository.isServerBacked;

  Future<void> start() async {
    if (isClosed || state.status != ParticipationStatus.initial) return;
    if (preview) {
      _accept(previewSnapshot(examId, _now(), duration));
      unawaited(_preloadBooklet());
      return;
    }
    await _load();
  }

  Future<void> retry() async {
    if (isClosed || state.status != ParticipationStatus.error) return;
    if (state.issue == AttemptIssue.result) {
      await _complete(state.record!);
      return;
    }
    await _load(afterSubmit: state.issue == AttemptIssue.verifySubmission);
  }

  Future<void> _load({
    ParticipationEvent? notice,
    bool afterSubmit = false,
  }) async {
    final previous = state.record;
    final id = previous?.id ?? attemptId;
    emit(
      state.copyWith(
        status: ParticipationStatus.loading,
        issue: null,
        event: null,
        saving: false,
        submitting: false,
        refreshPending: false,
        answers: previous?.answers ?? const <int, int>{},
      ),
    );
    try {
      final record = id == null
          ? await _repository.startOrRestore(
              ownerId: ownerId,
              examId: examId,
              duration: duration,
              practice: practice,
            )
          : await _repository.read(attemptId: id);
      if (isClosed) return;
      if (!matchesAttempt(
        record,
        examId: examId,
        id: id,
        revision: previous?.revision ?? 0,
      )) {
        throw const AttemptExamUnavailableFailure();
      }
      if (record!.status == AttemptStatus.submitted &&
          (afterSubmit || (!serverBacked && !preview))) {
        await _complete(record);
        return;
      }
      _accept(record, notice: notice);
      if (previous == null) unawaited(_preloadBooklet());
    } on Object catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ParticipationStatus.error,
          issue: afterSubmit
              ? AttemptIssue.verifySubmission
              : id == null
              ? attemptIssue(error)
              : AttemptIssue.restore,
        ),
      );
    }
  }

  void _accept(AttemptRecord record, {ParticipationEvent? notice}) {
    final now = _now();
    final deadline = projectedDeadline(record, now);
    final confirmed =
        record.answers[state.pendingQuestion] == state.pendingOption;
    final remaining = record.status == AttemptStatus.inProgress
        ? timeLeft(deadline, now)
        : Duration.zero;
    emit(
      state.copyWith(
        status: ParticipationStatus.success,
        record: record,
        answers: record.answers,
        pendingQuestion: confirmed ? null : state.pendingQuestion,
        pendingOption: confirmed ? null : state.pendingOption,
        localDeadline: deadline,
        remaining: remaining,
        saving: false,
        submitting: false,
        refreshPending: false,
        issue: null,
        event: remaining == Duration.zero && notice != null
            ? ParticipationEvent.closed
            : notice,
      ),
    );
  }

  void selectQuestion(int question) {
    if (isClosed || !validQuestion(question, questionCount)) return;
    emit(state.copyWith(question: question));
  }

  Future<void> tick() async {
    if (isClosed ||
        state.status != ParticipationStatus.success ||
        state.remaining == Duration.zero) {
      return;
    }
    final left = timeLeft(state.localDeadline!, _now());
    emit(state.copyWith(remaining: left));
    if (left == Duration.zero && !preview) await resume();
  }

  Future<void> resume() async {
    if (preview) return tick();
    if (isClosed ||
        state.status != ParticipationStatus.success ||
        state.record?.status != AttemptStatus.inProgress) {
      return;
    }
    if (state.busy) {
      emit(state.copyWith(refreshPending: true));
      return;
    }
    await _load();
  }

  bool _writable() {
    if (isClosed || !state.canWrite) return false;
    if (timeLeft(state.localDeadline!, _now()) == Duration.zero) {
      unawaited(tick());
      return false;
    }
    return true;
  }

  Future<void> answer(int option) async {
    final question = state.question;
    if (writtenPreview ||
        !_writable() ||
        !validSelection(question, questionCount, option) ||
        state.answers[question] == option) {
      return;
    }
    final answers = pendingAnswers(state.answers, question, option);
    if (preview) {
      emit(state.copyWith(answers: answers));
      return;
    }
    final previous = state.record!;
    emit(
      state.copyWith(
        answers: answers,
        saving: true,
        pendingQuestion: question,
        pendingOption: option,
        event: null,
      ),
    );
    try {
      final saved = await _repository.saveAnswer(
        attemptId: previous.id,
        question: question,
        option: option,
        expectedRevision: previous.revision,
      );
      if (isClosed) return;
      if (!confirmsAnswer(saved, previous, question, option)) {
        await _load(notice: ParticipationEvent.restored);
        return;
      }
      final refresh =
          state.refreshPending ||
          timeLeft(state.localDeadline!, _now()) == Duration.zero;
      if (refresh) {
        emit(state.copyWith(record: saved));
        await _load();
        return;
      }
      _accept(saved);
    } on Object catch (error) {
      if (!isClosed) await _recover(error);
    }
  }

  Future<void> submit({int? confirmedRevision}) async {
    if (isClosed) return;
    if (preview) {
      if (state.status == ParticipationStatus.success &&
          state.record?.status == AttemptStatus.inProgress) {
        emit(
          state.copyWith(
            record: finishedPreview(state.record!, state.answers),
            remaining: Duration.zero,
            event: ParticipationEvent.previewFinished,
          ),
        );
      }
      return;
    }
    if (!_writable()) return;
    if (confirmedRevision != null &&
        confirmedRevision != state.record!.revision) {
      emit(state.copyWith(event: ParticipationEvent.stale));
      return;
    }
    final previous = state.record!;
    emit(state.copyWith(submitting: true, event: null));
    try {
      final submitted = await _repository.submit(
        attemptId: previous.id,
        expectedRevision: previous.revision,
      );
      if (isClosed) return;
      if (!confirmsSubmit(submitted, previous)) {
        await _load(afterSubmit: true, notice: ParticipationEvent.restored);
        return;
      }
      await _complete(submitted);
    } on Object catch (error) {
      if (!isClosed) await _recover(error);
    }
  }

  Future<void> _recover(Object error) async {
    final issue = attemptIssue(error);
    if (needsReconciliation(issue) || state.refreshPending) {
      await _load(
        afterSubmit: state.submitting,
        notice: issue == AttemptIssue.stale
            ? ParticipationEvent.stale
            : ParticipationEvent.restored,
      );
      return;
    }
    // The record holds the last confirmed answers regardless of navigation.
    emit(
      state.copyWith(
        answers: state.record!.answers,
        saving: false,
        submitting: false,
        event: issue == AttemptIssue.unavailable
            ? ParticipationEvent.unavailable
            : ParticipationEvent.rejected,
      ),
    );
  }

  Future<void> _complete(AttemptRecord record) async {
    emit(
      state.copyWith(
        record: record,
        answers: record.answers,
        status: ParticipationStatus.loading,
        saving: false,
        submitting: true,
        refreshPending: false,
        remaining: Duration.zero,
        issue: null,
        event: null,
      ),
    );
    if (!practice && !serverBacked) {
      try {
        await _results!.ensureObjectiveResult(
          ownerId: ownerId,
          examOwnerId: examOwnerId ?? ownerId,
          examId: examId,
          answers: state.answers,
          questionCount: questionCount,
        );
      } on Object {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: ParticipationStatus.error,
              submitting: false,
              issue: AttemptIssue.result,
            ),
          );
        }
        return;
      }
    }
    if (!isClosed) {
      emit(
        state.copyWith(
          status: ParticipationStatus.success,
          submitting: false,
          event: practice
              ? ParticipationEvent.practiceFinished
              : ParticipationEvent.results,
        ),
      );
    }
  }

  void consumeEvent() {
    if (!isClosed && state.event != null) emit(state.copyWith(event: null));
  }

  void openBooklet() {
    emit(state.copyWith(bookletVisible: true));
    unawaited(_preloadBooklet());
  }

  void closeBooklet() => emit(state.copyWith(bookletVisible: false));

  Future<void> retryBooklet() => _preloadBooklet(reload: true);

  Future<void> _preloadBooklet({bool reload = false}) async {
    final id = state.record?.id;
    if (id == null ||
        state.bookletLoading ||
        (!reload && (state.booklet != null || state.bookletIssue != null))) {
      return;
    }
    final studentDownload = serverBacked && !preview;
    final fileId = bookletFileId;
    if (!studentDownload && fileId == null) {
      emit(state.copyWith(bookletIssue: BookletIssue.missing));
      return;
    }
    emit(
      state.copyWith(bookletLoading: true, booklet: null, bookletIssue: null),
    );
    Uint8List? bytes;
    BookletIssue? issue;
    try {
      bytes = studentDownload
          ? await _repository.readBooklet(attemptId: id)
          : await _files!.readBytesForOwner(
              ownerId: examOwnerId ?? ownerId,
              fileId: fileId!,
              examId: examId,
            );
      issue = checkBooklet(bytes);
    } on Object catch (error) {
      issue = switch (error) {
        FileAccessDeniedFailure() ||
        AttemptRejectedFailure() => BookletIssue.denied,
        AttemptExamUnavailableFailure() => BookletIssue.missing,
        _ => BookletIssue.unavailable,
      };
    }
    if (isClosed) return;
    emit(
      state.copyWith(
        bookletLoading: false,
        bookletIssue: issue,
        booklet: issue == null ? bytes?.asUnmodifiableView() : null,
      ),
    );
  }
}

// Device wall-clock changes must not extend a server-timed attempt.
DateTime Function() _elapsedClock() {
  final origin = DateTime.now().toUtc();
  final watch = Stopwatch()..start();
  return () => origin.add(watch.elapsed);
}
