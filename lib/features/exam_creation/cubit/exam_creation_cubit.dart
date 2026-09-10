import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/exam_creation_type.dart';
import '../data/local_exam_repository.dart';
import '../logic/parse_exam_number.dart';

part 'exam_creation_state.dart';
part 'exam_creation_cubit.mapper.dart';

final class ExamCreationCubit extends Cubit<ExamCreationState> {
  ExamCreationCubit(this._repository, this.ownerId)
    : super(
        ExamCreationState(id: 'draft-${DateTime.now().microsecondsSinceEpoch}'),
      );

  final ExamRepository _repository;
  final String ownerId;

  void setTitle(String title) => emit(state.copyWith(title: title));

  void setType(ExamCreationType type) => emit(state.copyWith(type: type));

  void setQuestionCount(String value) =>
      emit(state.copyWith(questionCount: parseExamNumber(value) ?? 0));

  void setDuration(String value) =>
      emit(state.copyWith(durationMinutes: parseExamNumber(value) ?? 0));

  void setBookletFileId(String fileId) =>
      emit(state.copyWith(bookletFileId: fileId));

  Future<void> saveDraft() async {
    await _save(published: false);
  }

  Future<void> publish() => _save(published: true);

  Future<void> _save({required bool published}) => _repository.saveDraft(
    LocalExamDraft(
      id: state.id,
      ownerId: ownerId,
      title: state.title,
      type: state.type,
      questionCount: state.questionCount,
      durationMinutes: state.durationMinutes,
      published: published,
      bookletFileId: state.bookletFileId,
    ),
  );
}
