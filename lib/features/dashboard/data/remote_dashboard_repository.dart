import 'package:dio/dio.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/api_models.dart';
import '../../../core/network/azmoon_saz_api.dart';
import '../models/dashboard_data.dart';
import '../models/dashboard_exam.dart';
import '../models/dashboard_summary.dart';
import 'dashboard_repository.dart';

/// Reads the organizer dashboard from the server with a single API request.
final class RemoteDashboardRepository implements DashboardRepository {
  RemoteDashboardRepository({required AzmoonSazApi api, required this.ownerId})
    : _api = api;

  final AzmoonSazApi _api;
  final String ownerId;

  @override
  Future<DashboardData> readDashboard() async {
    try {
      final apiExams = (await _api.listExams(false)).items;
      final exams = apiExams.map(_toDashboardExam).toList(growable: false);
      return DashboardData(
        summary: DashboardSummary(
          examCount: exams.length,
          participantCount: 0,
          storageUsedPercent: 0,
        ),
        exams: exams,
      );
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  DashboardExam _toDashboardExam(ApiExam exam) => DashboardExam(
    id: exam.id,
    ownerId: ownerId,
    title: exam.title,
    status: switch (exam.lifecycle) {
      'draft' => DashboardExamStatus.draft,
      'scheduled' => DashboardExamStatus.scheduled,
      'active' => DashboardExamStatus.active,
      _ => DashboardExamStatus.closed,
    },
    participantCount: 0,
    questionCount: exam.questionCount,
    durationMinutes: (exam.durationSeconds / Duration.secondsPerMinute).ceil(),
    opensAt: exam.opensAt.toLocal(),
    closesAt: exam.closesAt.toLocal(),
    bookletFileId: exam.bookletFileId,
    publicCode: exam.publicSlug,
  );
}
