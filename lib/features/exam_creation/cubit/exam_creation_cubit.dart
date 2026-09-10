import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/exam_creation_type.dart';
import '../data/local_exam_repository.dart';

part 'exam_creation_state.dart';
part 'exam_creation_cubit.mapper.dart';

final class ExamCreationCubit extends Cubit<ExamCreationState> {
  ExamCreationCubit(this._repository, this.ownerId)
    : super(const ExamCreationState());

  final ExamRepository _repository;
  final String ownerId;

  void setTitle(String title) => emit(state.copyWith(title: title));

  void setType(ExamCreationType type) => emit(state.copyWith(type: type));

  void setQuestionCount(String value) =>
      emit(state.copyWith(questionCount: int.tryParse(value) ?? 0));

  void setDuration(String value) =>
      emit(state.copyWith(durationMinutes: int.tryParse(value) ?? 0));

  Future<void> saveDraft() async {
    await _repository.saveDraft(
      LocalExamDraft(
        id: state.id,
        ownerId: ownerId,
        title: state.title,
        type: state.type,
        questionCount: state.questionCount,
        durationMinutes: state.durationMinutes,
      ),
    );
  }
}
