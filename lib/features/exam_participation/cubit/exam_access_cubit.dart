import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:azmoon_saz/features/exam_participation/data/attempt_repository.dart';
import 'package:azmoon_saz/features/exam_participation/logic/normalize_exam_code.dart';
import 'package:azmoon_saz/features/exam_participation/models/participant_exam.dart';

part 'exam_access_state.dart';
part 'exam_access_cubit.mapper.dart';

final class ExamAccessCubit extends Cubit<ExamAccessState> {
  ExamAccessCubit(this._repository) : super(const ExamAccessState());

  final AttemptRepository _repository;

  Future<void> resolve(String value) async {
    final code = normalizeExamCode(value);
    if (code == null) {
      emit(
        state.copyWith(
          status: ExamAccessStatus.error,
          exam: null,
          errorCode: 'exam_code_required',
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: ExamAccessStatus.loading,
        exam: null,
        errorCode: null,
      ),
    );
    try {
      final exam = await _repository.resolveExamCode(code);
      emit(state.copyWith(status: ExamAccessStatus.success, exam: exam));
    } on AttemptFailure catch (error) {
      emit(
        state.copyWith(
          status: ExamAccessStatus.error,
          exam: null,
          errorCode: error.code,
        ),
      );
    } on Object {
      emit(
        state.copyWith(
          status: ExamAccessStatus.error,
          exam: null,
          errorCode: 'attempt_remote_failure',
        ),
      );
    }
  }
}
