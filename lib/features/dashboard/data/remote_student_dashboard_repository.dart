import 'package:dio/dio.dart';

import 'package:azmoon_saz/core/network/api_failure.dart';
import 'package:azmoon_saz/core/network/api_models.dart';
import 'package:azmoon_saz/core/network/azmoon_saz_api.dart';
import 'package:azmoon_saz/features/dashboard/models/dashboard_data.dart';
import 'package:azmoon_saz/features/dashboard/models/dashboard_summary.dart';
import 'package:azmoon_saz/features/dashboard/models/student_dashboard_attempt.dart';
import 'package:azmoon_saz/features/dashboard/data/dashboard_repository.dart';

final class RemoteStudentDashboardRepository implements DashboardRepository {
  const RemoteStudentDashboardRepository(this._api);

  final AzmoonSazApi _api;

  @override
  Future<DashboardData> readDashboard() async {
    try {
      final items = (await _api.listStudentAttempts()).items
          .map(_toAttempt)
          .toList(growable: false);
      return DashboardData(
        summary: DashboardSummary(
          examCount: items.length,
          participantCount: 0,
          storageUsedPercent: 0,
        ),
        exams: const [],
        studentAttempts: items,
      );
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  StudentDashboardAttempt _toAttempt(ApiStudentAttemptSummary item) =>
      StudentDashboardAttempt(
        id: item.id,
        examId: item.examId,
        title: item.examTitle,
        publicCode: item.publicSlug,
        type: item.examType == ApiExamType.descriptive
            ? StudentExamType.descriptive
            : StudentExamType.multipleChoice,
        status: switch (item.status) {
          'in_progress' => StudentAttemptStatus.inProgress,
          'submitted' => StudentAttemptStatus.submitted,
          _ => StudentAttemptStatus.timedOut,
        },
        startedAt: item.startedAt.toLocal(),
        deadlineAt: item.deadlineAt.toLocal(),
        submittedAt: item.submittedAt?.toLocal(),
        opensAt: item.opensAt.toLocal(),
        closesAt: item.closesAt.toLocal(),
        questionCount: item.questionCount,
        resultReleased: item.resultReleased,
      );
}
