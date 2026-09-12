import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/exam_repository.dart';
import '../models/exam_creation_type.dart';
import '../models/exam_draft.dart';
import '../logic/parse_exam_number.dart';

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
