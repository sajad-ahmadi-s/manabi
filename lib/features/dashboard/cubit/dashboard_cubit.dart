import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/dashboard_repository.dart';
import '../models/dashboard_exam.dart';
import '../models/dashboard_summary.dart';
import '../models/student_dashboard_attempt.dart';

part 'dashboard_state.dart';
part 'dashboard_cubit.mapper.dart';

final class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit(this._repository) : super(const DashboardState());

  final DashboardRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: DashboardStatus.loading, errorMessage: null));
    try {
      final dashboard = await _repository.readDashboard();
      emit(
        state.copyWith(
          status: DashboardStatus.success,
          summary: dashboard.summary,
          exams: dashboard.exams,
          studentAttempts: dashboard.studentAttempts,
        ),
      );
    } on Exception {
      emit(state.copyWith(status: DashboardStatus.error, errorMessage: 'load'));
    }
  }
}
