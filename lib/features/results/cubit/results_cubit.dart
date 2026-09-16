import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:azmoon_saz/features/results/data/results_repository.dart';
import 'package:azmoon_saz/features/results/models/organizer_exam_results.dart';
import 'package:azmoon_saz/features/results/models/student_exam_result.dart';

part 'results_state.dart';
part 'results_cubit.mapper.dart';

final class ResultsCubit extends Cubit<ResultsState> {
  ResultsCubit(this._repository) : super(const ResultsState());

  final ResultsRepository _repository;

  Future<void> loadOrganizer({
    required String organizerId,
    required String examId,
  }) async {
    emit(
      state.copyWith(
        status: ResultsStatus.loading,
        view: ResultsView.organizer,
        organizerResults: null,
        studentResult: null,
        errorCode: null,
      ),
    );
    try {
      final results = await _repository.readForOrganizer(
        organizerId: organizerId,
        examId: examId,
      );
      emit(
        state.copyWith(
          status: ResultsStatus.success,
          organizerResults: results,
        ),
      );
    } on ResultsFailure catch (error) {
      emit(state.copyWith(status: ResultsStatus.error, errorCode: error.code));
    } on Object {
      emit(
        state.copyWith(
          status: ResultsStatus.error,
          errorCode: 'results_remote_failure',
        ),
      );
    }
  }

  Future<void> release({
    required String organizerId,
    required String examId,
  }) async {
    if (state.isReleasing) return;
    emit(state.copyWith(isReleasing: true, errorCode: null));
    try {
      final results = await _repository.release(
        organizerId: organizerId,
        examId: examId,
      );
      emit(
        state.copyWith(
          status: ResultsStatus.success,
          organizerResults: results,
          isReleasing: false,
        ),
      );
    } on ResultsFailure catch (error) {
      emit(
        state.copyWith(
          status: ResultsStatus.error,
          errorCode: error.code,
          isReleasing: false,
        ),
      );
    } on Object {
      emit(
        state.copyWith(
          status: ResultsStatus.error,
          errorCode: 'results_remote_failure',
          isReleasing: false,
        ),
      );
    }
  }

  Future<void> loadStudent({
    required String studentId,
    required String examId,
    String? attemptId,
  }) async {
    emit(
      state.copyWith(
        status: ResultsStatus.loading,
        view: ResultsView.student,
        organizerResults: null,
        studentResult: null,
        errorCode: null,
      ),
    );
    try {
      final result = await _repository.readForStudent(
        studentId: studentId,
        examId: examId,
        attemptId: attemptId,
      );
      emit(
        state.copyWith(status: ResultsStatus.success, studentResult: result),
      );
    } on ResultsFailure catch (error) {
      emit(state.copyWith(status: ResultsStatus.error, errorCode: error.code));
    } on Object {
      emit(
        state.copyWith(
          status: ResultsStatus.error,
          errorCode: 'results_remote_failure',
        ),
      );
    }
  }
}
