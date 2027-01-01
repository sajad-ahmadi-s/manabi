import 'dart:typed_data';

import 'package:manabi/features/descriptive_marking/data/descriptive_mark_repository.dart';
import 'package:manabi/features/results/data/export_opener.dart';
import 'package:manabi/features/results/logic/result_display.dart';
import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:manabi/features/results/data/results_repository.dart';
import 'package:manabi/features/results/models/organizer_exam_results.dart';
import 'package:manabi/features/results/models/student_exam_result.dart';

part 'results_state.dart';
part 'results_cubit.mapper.dart';

final class ResultsCubit extends Cubit<ResultsState> {
  ResultsCubit(
    this._repository, {
    this.writtenMarks,
    this.openFile = openCsvBytes,
  }) : super(const ResultsState());

  final ResultsRepository _repository;
  final DescriptiveMarkRepository? writtenMarks;
  final Future<bool> Function(Uint8List, {required String fileName}) openFile;
  bool get supportsExport => _repository.isServerBacked;
  Future<void> export({
    required String organizerId,
    required String format,
  }) async {
    final data = state.organizerResults;
    if (isClosed ||
        state.busy ||
        state.view != ResultsView.organizer ||
        data == null ||
        data.attempts.isEmpty) {
      return;
    }
    if (!supportsExport || !resultFormats.contains(format)) {
      emit(
        state.copyWith(
          exportStatus: ExportStatus.unsupported,
          exportFormat: null,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        exportStatus: ExportStatus.exporting,
        exportFormat: format,
      ),
    );
    try {
      final bytes = await _repository.exportForOrganizer(
        organizerId: organizerId,
        examId: data.examId,
        format: format,
      );
      if (isClosed) return;
      final opened =
          bytes.isNotEmpty &&
          await openFile(bytes, fileName: exportName(data.examId, format));
      if (!isClosed) {
        emit(
          state.copyWith(
            exportStatus: opened ? ExportStatus.success : ExportStatus.failed,
          ),
        );
      }
    } on Object {
      if (!isClosed) emit(state.copyWith(exportStatus: ExportStatus.failed));
    }
  }

  Future<void> loadOrganizer({
    required String organizerId,
    required String examId,
  }) async {
    if (isClosed || state.busy) return;
    emit(
      const ResultsState(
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
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ResultsStatus.success,
          organizerResults: results,
        ),
      );
    } on ResultsNotReadyFailure catch (error) {
      if (isClosed) return;
      var code = error.code;
      if (writtenMarks != null) {
        try {
          final items = await writtenMarks!.list(
            examId: examId,
            organizerId: organizerId,
          );
          if (items.any((i) => i.score == null)) code = 'results_unmarked';
        } on Object {
          code = 'results_remote_failure';
        }
      }
      if (!isClosed) {
        emit(state.copyWith(status: ResultsStatus.error, errorCode: code));
      }
    } on ResultsFailure catch (error) {
      if (isClosed) return;
      emit(state.copyWith(status: ResultsStatus.error, errorCode: error.code));
    } on Object {
      if (isClosed) return;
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
    final current = state.organizerResults;
    if (isClosed ||
        state.busy ||
        state.view != ResultsView.organizer ||
        current == null ||
        current.examId != examId ||
        current.released ||
        current.attempts.isEmpty) {
      return;
    }
    emit(state.copyWith(isReleasing: true, errorCode: null));
    try {
      final results = await _repository.release(
        organizerId: organizerId,
        examId: examId,
      );
      if (isClosed) return;
      if (!results.released || results.examId != examId) {
        throw const ResultsNotReadyFailure();
      }
      emit(
        state.copyWith(
          status: ResultsStatus.success,
          organizerResults: results,
          isReleasing: false,
        ),
      );
    } on ResultsFailure catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ResultsStatus.error,
          errorCode: error.code,
          isReleasing: false,
        ),
      );
    } on Object {
      if (isClosed) return;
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
    if (isClosed || state.busy) return;
    final previous = state.studentResult;
    emit(
      ResultsState(
        status: ResultsStatus.loading,
        studentResult:
            previous != null && !previous.released && previous.examId == examId
            ? previous
            : null,
      ),
    );
    try {
      final result = await _repository.readForStudent(
        studentId: studentId,
        examId: examId,
        attemptId: attemptId,
      );
      if (isClosed) return;
      if (result.examId != examId ||
          (result.released && result.result?.studentId != studentId) ||
          (result.released &&
              attemptId != null &&
              _repository.isServerBacked &&
              result.result?.attemptId != attemptId)) {
        throw const ResultsUnavailableFailure();
      }
      emit(
        state.copyWith(status: ResultsStatus.success, studentResult: result),
      );
    } on ResultsFailure catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ResultsStatus.error,
          studentResult: null,
          errorCode: error.code,
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ResultsStatus.error,
          studentResult: null,
          errorCode: 'results_remote_failure',
        ),
      );
    }
  }
}
