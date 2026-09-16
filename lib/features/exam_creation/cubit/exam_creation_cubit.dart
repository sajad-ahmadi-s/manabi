import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:azmoon_saz/features/exam_creation/data/exam_repository.dart';
import 'package:azmoon_saz/features/exam_creation/models/exam_creation_type.dart';
import 'package:azmoon_saz/features/exam_creation/models/exam_draft.dart';
import 'package:azmoon_saz/features/exam_creation/logic/parse_exam_number.dart';

part 'exam_creation_state.dart';
part 'exam_creation_cubit.mapper.dart';

final class ExamCreationCubit extends Cubit<ExamCreationState> {
  ExamCreationCubit(this._repository, this.ownerId) : super(_initialState());

  final ExamRepository _repository;
  final String ownerId;

  void setTitle(String title) => emit(state.copyWith(title: title));

  void setType(ExamCreationType type) => emit(state.copyWith(type: type));

  void setQuestionCount(String value) =>
      emit(state.copyWith(questionCount: parseExamNumber(value) ?? 0));

  void setDuration(String value) {
    final durationMinutes = parseExamNumber(value) ?? 0;
    final minimumClose = state.opensAt.add(Duration(minutes: durationMinutes));
    emit(
      state.copyWith(
        durationMinutes: durationMinutes,
        closesAt: state.closesAt.isBefore(minimumClose)
            ? minimumClose
            : state.closesAt,
      ),
    );
  }

  void setSchedule(DateTime opensAt) => emit(
    state.copyWith(
      opensAt: opensAt.toUtc(),
      closesAt: opensAt.toUtc().add(Duration(minutes: state.durationMinutes)),
    ),
  );

  void setBookletFileId(String fileId) =>
      emit(state.copyWith(bookletFileId: fileId));

  void setNegativeMark(String value) {
    final numerator = int.tryParse(value) ?? 0;
    emit(state.copyWith(negativeMarkNumerator: numerator.clamp(0, 100)));
  }

  void setNegativeMarkPreset(String value) {
    final (numerator, denominator) = switch (value) {
      'quarter' => (1, 4),
      'third' => (1, 3),
      'half' => (1, 2),
      _ => (0, 1),
    };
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
      emit(state.copyWith(practiceAttemptLimit: int.tryParse(value) ?? 0));

  Future<void> saveDraft() async => _saveDraft();

  Future<void> publish() async {
    final savedDraft = await _saveDraft();
    _applyDraft(await _repository.publish(savedDraft));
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
        negativeMarkNumerator: state.negativeMarkNumerator,
        negativeMarkDenominator: state.negativeMarkDenominator,
        practiceEnabled: state.practiceEnabled,
        practiceAttemptLimit: state.practiceAttemptLimit,
      ),
    );
    _applyDraft(savedDraft);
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
