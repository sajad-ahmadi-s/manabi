import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:manabi/features/dashboard/data/dashboard_repository.dart';
import 'package:manabi/features/dashboard/models/dashboard_exam.dart';
import 'package:manabi/features/dashboard/models/dashboard_summary.dart';
import 'package:manabi/features/dashboard/models/student_dashboard_attempt.dart';

import 'package:manabi/features/exam_creation/data/exam_repository.dart';
import 'package:manabi/features/exam_creation/models/exam_draft.dart';

part 'dashboard_state.dart';
part 'dashboard_cubit.mapper.dart';

final class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._repository, {this.exams})
    : super(const DashboardState());

  final DashboardRepository _repository;

  final ExamRepository? exams;

  Future<ExamDraft?> openDraft(DashboardExam exam) async {
    if (state.pendingExamId != null ||
        exams == null ||
        exam.status != DashboardExamStatus.draft) {
      return null;
    }
    emit(state.copyWith(pendingExamId: exam.id, errorMessage: null));
    try {
      final drafts = await exams!.readForOwner(exam.ownerId);
      final draft = drafts
          .where(
            (d) => d.id == exam.id && d.ownerId == exam.ownerId && !d.published,
          )
          .firstOrNull;
      if (draft == null) throw const ExamUnavailableFailure();
      if (!isClosed) emit(state.copyWith(pendingExamId: null));
      return draft;
    } on Exception catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            pendingExamId: null,
            errorMessage: e is ExamDraftFailure ? e.code : 'load',
          ),
        );
      }
      return null;
    }
  }

  Future<void> changeLifecycle(DashboardExam exam) async {
    if (state.pendingExamId != null ||
        exams == null ||
        exam.status == DashboardExamStatus.active) {
      return;
    }
    emit(state.copyWith(pendingExamId: exam.id, errorMessage: null));
    try {
      if (exam.status == DashboardExamStatus.closed) {
        await exams!.archive(ownerId: exam.ownerId, examId: exam.id);
      } else {
        await exams!.cancel(ownerId: exam.ownerId, examId: exam.id);
      }
      if (!isClosed) await load();
    } on Exception catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            pendingExamId: null,
            errorMessage: e is ExamDraftFailure ? e.code : 'load',
          ),
        );
      }
    }
  }

  Future<void> load() async {
    emit(state.copyWith(status: DashboardStatus.loading, errorMessage: null));
    try {
      final dashboard = await _repository.readDashboard();
      if (isClosed) return;
      emit(
        state.copyWith(
          pendingExamId: null,
          status: DashboardStatus.success,
          summary: dashboard.summary,
          exams: dashboard.exams,
          studentAttempts: dashboard.studentAttempts,
        ),
      );
    } on Exception {
      if (isClosed) return;
      emit(
        state.copyWith(
          pendingExamId: null,
          status: DashboardStatus.error,
          errorMessage: 'load',
        ),
      );
    }
  }
}
