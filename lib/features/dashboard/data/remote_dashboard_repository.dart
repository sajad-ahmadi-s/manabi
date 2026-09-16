import 'package:dio/dio.dart';

import 'package:azmoon_saz/core/network/api_failure.dart';
import 'package:azmoon_saz/core/network/api_models.dart';
import 'package:azmoon_saz/core/network/azmoon_saz_api.dart';
import 'package:azmoon_saz/features/dashboard/models/dashboard_data.dart';
import 'package:azmoon_saz/features/dashboard/models/dashboard_exam.dart';
import 'package:azmoon_saz/features/dashboard/models/dashboard_summary.dart';
import 'package:azmoon_saz/features/dashboard/data/dashboard_repository.dart';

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
      ApiSubscriptionSummary? subscription;
      try {
        subscription = await _api.readSubscription();
      } on DioException {
        subscription = null;
      }
      final exams = await Future.wait(
        apiExams.map(_toDashboardExamWithParticipants),
      );
      return DashboardData(
        summary: DashboardSummary(
          examCount: exams.length,
          participantCount: exams.fold<int>(
            0,
            (total, exam) => total + exam.participantCount,
          ),
          storageUsedPercent: subscription == null
              ? 0
              : _storageUsedPercent(subscription),
        ),
        exams: exams.toList(growable: false),
      );
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  int _storageUsedPercent(ApiSubscriptionSummary subscription) {
    if (subscription.storageLimitBytes <= 0) return 0;
    final percent =
        subscription.storageBytes * 100 ~/ subscription.storageLimitBytes;
    return percent.clamp(0, 100);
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

  Future<DashboardExam> _toDashboardExamWithParticipants(ApiExam exam) async {
    final base = _toDashboardExam(exam);
    try {
      final results = await _api.getExamResults(exam.id);
      return DashboardExam(
        id: base.id,
        ownerId: base.ownerId,
        title: base.title,
        status: base.status,
        participantCount: results.attempts.length,
        questionCount: base.questionCount,
        durationMinutes: base.durationMinutes,
        opensAt: base.opensAt,
        closesAt: base.closesAt,
        bookletFileId: base.bookletFileId,
        publicCode: base.publicCode,
      );
    } on DioException {
      return base;
    }
  }
}
