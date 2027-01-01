import 'package:manabi/features/dashboard/data/dashboard_repository.dart';
import 'package:manabi/features/dashboard/models/dashboard_data.dart';
import 'package:manabi/features/dashboard/models/dashboard_exam.dart';
import 'package:manabi/features/demo/logic/classroom.dart';
import 'package:manabi/features/descriptive_participation/data/local_descriptive_repository.dart';
import 'package:manabi/features/results/data/local_results_repository.dart';

final class ClassroomDashboardRepository implements DashboardRepository {
  ClassroomDashboardRepository(this._dashboard, this._answers, this._results);
  final DashboardRepository _dashboard;
  final LocalDescriptiveRepository _answers;
  final LocalResultsRepository _results;
  @override
  Future<DashboardData> readDashboard() async {
    final data = await _dashboard.readDashboard();
    final exams = <DashboardExam>[];
    for (final exam in data.exams) {
      final results = await _results.readForExam(
        examOwnerId: teacher,
        examId: exam.id,
      );
      final submitted = await _answers.submittedForExam(exam.id);
      final completed =
          results.any((r) => r.ownerId == learner) ||
          submitted.any((a) => a.ownerId == learner);
      final participants = exam.isDescriptive
          ? submitted.length
          : results.length;
      exams.add(
        exam.copyWith(
          participantCount: participants,
          publicCode: exam.id,
          status: completed ? DashboardExamStatus.closed : exam.status,
        ),
      );
    }
    return DashboardData(
      exams: exams,
      summary: data.summary.copyWith(
        participantCount: exams.fold<int>(0, (n, e) => n + e.participantCount),
      ),
    );
  }
}
