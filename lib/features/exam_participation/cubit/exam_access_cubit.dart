import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:manabi/features/exam_participation/data/attempt_repository.dart';
import 'package:manabi/features/exam_participation/logic/normalize_exam_code.dart';
import 'package:manabi/features/exam_participation/models/participant_exam.dart';

part 'exam_access_state.dart';
part 'exam_access_cubit.mapper.dart';

final class ExamAccessCubit extends Cubit<ExamAccessState> {
  ExamAccessCubit(this._repository) : super(const ExamAccessState());

  final AttemptRepository _repository;

  Future<void> resolve(String value) async {
    if (isClosed || state.status == ExamAccessStatus.loading) return;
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
      if (isClosed) return;
      emit(state.copyWith(status: ExamAccessStatus.success, exam: exam));
    } on AttemptFailure catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ExamAccessStatus.error,
          exam: null,
          errorCode: error.code,
        ),
      );
    } on Object {
      if (isClosed) return;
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
