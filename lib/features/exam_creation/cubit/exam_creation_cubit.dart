import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:manabi/features/exam_creation/data/exam_repository.dart';
import 'package:manabi/features/exam_creation/models/exam_creation_type.dart';
import 'package:manabi/features/exam_creation/models/exam_draft.dart';
import 'package:manabi/features/exam_creation/logic/parse_exam_number.dart';

import 'package:manabi/features/exam_creation/data/local_answer_key_repository.dart';
import 'package:manabi/features/exam_creation/data/local_file_storage_repository.dart';
import 'package:manabi/features/exam_creation/logic/authoring.dart';

part 'exam_creation_state.dart';
part 'exam_creation_cubit.mapper.dart';

final class ExamCreationCubit extends Cubit<ExamCreationState> {
  ExamCreationCubit(
    this._repository,
    this.ownerId, {
    ExamDraft? draft,
    this.keys,
    this.files,
  }) : super(_initialState()) {
    if (draft != null) {
      _applyDraft(draft);
    } else {
      emit(state.copyWith(answers: const <int, int>{}));
    }
  }

  final ExamRepository _repository;
  final String ownerId;
  final AnswerKeyRepository? keys;
  final FileStorageRepository? files;

  void setTitle(String title) => emit(state.copyWith(title: title));

  void setType(ExamCreationType type) {
    emit(
      state.copyWith(
        type: type,
        practiceEnabled:
            type == ExamCreationType.multipleChoice && state.practiceEnabled,
        practiceAttemptLimit: type == ExamCreationType.multipleChoice
            ? state.practiceAttemptLimit
            : 0,
        negativeMarkNumerator: type == ExamCreationType.multipleChoice
            ? state.negativeMarkNumerator
            : 0,
        negativeMarkDenominator: type == ExamCreationType.multipleChoice
            ? state.negativeMarkDenominator
            : 1,
      ),
    );
    if (type == ExamCreationType.multipleChoice && state.answers == null) {
      loadContent();
    }
  }

  void setQuestionCount(String value) =>
      emit(state.copyWith(questionCount: parseExamNumber(value) ?? 0));

  void setDuration(String value) {
    final durationMinutes = parseExamNumber(value) ?? 0;

    emit(
      state.copyWith(
        durationMinutes: durationMinutes,
        closesAt: closingForDuration(
          state.opensAt,
          state.closesAt,
          durationMinutes,
        ),
      ),
    );
  }

  void setSchedule(DateTime opensAt) => emit(
    state.copyWith(
      opensAt: opensAt.toUtc(),
      closesAt: minimumClosing(opensAt, state.durationMinutes),
    ),
  );

  void setBookletFileId(String fileId) =>
      emit(state.copyWith(bookletFileId: fileId));

  void setNegativeMark(String value) {
    emit(state.copyWith(negativeMarkNumerator: boundedNegativeMark(value)));
  }

  void setNegativeMarkPreset(String value) {
    final (numerator, denominator) = negativeMarkPreset(value);
    emit(
      state.copyWith(
        negativeMarkNumerator: numerator,
        negativeMarkDenominator: denominator,
      ),
    );
  }

  void setPracticeEnabled(bool value) =>
      emit(state.copyWith(practiceEnabled: value));

  void setPracticeAttemptLimit(String value) =>
      emit(state.copyWith(practiceAttemptLimit: parseExamNumber(value) ?? 0));

  Future<void> loadContent() async {
    if (state.busy || !state.isPersisted) return;
    final retryKey = state.keyError != null;
    emit(state.copyWith(loadingContent: true, keyError: null));
    final fileId = state.bookletFileId;
    if (fileId != null && state.bookletName == null && files != null) {
      try {
        final file = await files!.readForOwner(
          ownerId: ownerId,
          fileId: fileId,
        );
        if (isClosed) return;
        emit(state.copyWith(bookletName: file?.name));
      } on Exception {
        if (isClosed) return;
        emit(state.copyWith(uploadError: 'file_transfer_failed'));
      }
    }
    if ((retryKey || state.type == ExamCreationType.multipleChoice) &&
        keys != null &&
        state.answers == null) {
      try {
        final answers = await keys!.read(ownerId: ownerId, examId: state.id);
        if (isClosed) return;
        emit(state.copyWith(answers: Map<int, int>.unmodifiable(answers)));
      } on Exception {
        if (isClosed) return;
        emit(state.copyWith(keyError: 'key_unavailable'));
      }
    }
    if (!isClosed) emit(state.copyWith(loadingContent: false));
  }

  void selectAnswer(int question, int option) {
    final answers = state.answers;
    if (answers == null || state.busy || answers[question] == option) return;
    emit(
      state.copyWith(
        answers: Map<int, int>.unmodifiable({...answers, question: option}),
        keyChanged: true,
      ),
    );
  }

  Future<void> uploadBooklet() async {
    if (state.busy || files == null || !state.isPersisted) return;
    emit(state.copyWith(uploading: true, uploadError: null));
    try {
      final file = await files!.pickAndUploadPdf(
        ownerId: ownerId,
        examId: state.id,
      );
      if (file != null && !isClosed) {
        emit(state.copyWith(bookletFileId: file.id, bookletName: file.name));
      }
    } on Exception catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            uploadError: error is FileStorageFailure
                ? error.code
                : 'file_transfer_failed',
          ),
        );
      }
    } finally {
      if (!isClosed) emit(state.copyWith(uploading: false));
    }
  }

  Future<void> saveDraft({bool confirmRemoval = false}) =>
      _persist(confirmRemoval: confirmRemoval);
  Future<void> publish() => _persist(publish: true);

  Future<void> _persist({
    bool publish = false,
    bool confirmRemoval = false,
  }) async {
    if (state.busy) throw const InvalidExamDraftFailure();
    emit(
      state.copyWith(
        saving: !publish,
        publishing: publish,
        showErrors: true,
        saveError: null,
      ),
    );
    try {
      if (!state.validBasics ||
          state.keyError != null ||
          (state.removesAnswers && !confirmRemoval)) {
        throw const InvalidExamDraftFailure();
      }
      // The API accepts key changes only while the draft is multiple choice.
      if (state.removesAnswers &&
          state.type == ExamCreationType.descriptive &&
          keys != null) {
        emit(state.copyWith(keyChanged: true));
        await keys!.save(ownerId: ownerId, examId: state.id, answers: const {});
        if (isClosed) return;
      }
      final draft = await _saveDraft();
      if (isClosed) return;
      if (state.type == ExamCreationType.descriptive && state.removesAnswers) {
        emit(state.copyWith(answers: const <int, int>{}, keyChanged: false));
      }
      final answers = state.answers;
      if (keys != null &&
          state.type == ExamCreationType.multipleChoice &&
          answers != null) {
        final filtered = relevantAnswers(answers, state.questionCount);
        if (state.keyChanged || filtered.length != answers.length) {
          await keys!.save(
            ownerId: ownerId,
            examId: draft.id,
            answers: filtered,
          );
          if (isClosed) return;
          emit(state.copyWith(answers: filtered, keyChanged: false));
        }
      }
      if (publish) {
        final published = await _repository.publish(draft);
        if (!isClosed) _applyDraft(published);
      }
    } on Exception catch (error) {
      final failure = error is ExamDraftFailure
          ? error
          : const ExamRemoteFailure();
      if (!isClosed) emit(state.copyWith(saveError: failure.code));
      throw failure;
    } finally {
      if (!isClosed) emit(state.copyWith(saving: false, publishing: false));
    }
  }

  Future<ExamDraft> _saveDraft() async {
    final savedDraft = await _repository.saveDraft(
      ExamDraft(
        id: state.id,
        ownerId: ownerId,
        title: state.title,
        type: state.type,
        questionCount: state.questionCount,
        durationMinutes: state.durationMinutes,
        opensAt: state.opensAt,
        closesAt: state.closesAt,
        isPersisted: state.isPersisted,
        bookletFileId: state.bookletFileId,
        negativeMarkNumerator: state.type == ExamCreationType.multipleChoice
            ? state.negativeMarkNumerator
            : 0,
        negativeMarkDenominator: state.type == ExamCreationType.multipleChoice
            ? state.negativeMarkDenominator
            : 1,
        practiceEnabled:
            state.type == ExamCreationType.multipleChoice &&
            state.practiceEnabled,
        practiceAttemptLimit:
            state.type == ExamCreationType.multipleChoice &&
                state.practiceEnabled
            ? state.practiceAttemptLimit
            : 0,
      ),
    );
    if (!isClosed) _applyDraft(savedDraft);
    return savedDraft;
  }

  void _applyDraft(ExamDraft draft) => emit(
    state.copyWith(
      id: draft.id,
      title: draft.title,
      type: draft.type,
      questionCount: draft.questionCount,
      durationMinutes: draft.durationMinutes,
      opensAt: draft.opensAt,
      closesAt: draft.closesAt,
      isPersisted: draft.isPersisted,
      bookletFileId: draft.bookletFileId,
      negativeMarkNumerator: draft.negativeMarkNumerator,
      negativeMarkDenominator: draft.negativeMarkDenominator,
      practiceEnabled: draft.practiceEnabled,
      practiceAttemptLimit: draft.practiceAttemptLimit,
    ),
  );

  static ExamCreationState _initialState() {
    final opensAt = DateTime.now().toUtc().add(const Duration(days: 1));
    return ExamCreationState(
      id: 'draft-${DateTime.now().microsecondsSinceEpoch}',
      opensAt: opensAt,
      closesAt: opensAt.add(const Duration(hours: 2)),
    );
  }
}
