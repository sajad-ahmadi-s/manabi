import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/exam_creation_type.dart';

part 'exam_creation_state.dart';
part 'exam_creation_cubit.mapper.dart';

final class ExamCreationCubit extends Cubit<ExamCreationState> {
  ExamCreationCubit() : super(const ExamCreationState());

  void setTitle(String title) => emit(state.copyWith(title: title));

  void setType(ExamCreationType type) => emit(state.copyWith(type: type));

  void setQuestionCount(String value) =>
      emit(state.copyWith(questionCount: int.tryParse(value) ?? 0));

  void setDuration(String value) =>
      emit(state.copyWith(durationMinutes: int.tryParse(value) ?? 0));
}
