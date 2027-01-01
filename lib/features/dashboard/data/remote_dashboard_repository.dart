import 'package:dio/dio.dart';

import 'package:manabi/core/network/api_failure.dart';
import 'package:manabi/core/network/api_models.dart';
import 'package:manabi/core/network/azmoon_saz_api.dart';
import 'package:manabi/features/dashboard/models/dashboard_data.dart';
import 'package:manabi/features/dashboard/models/dashboard_exam.dart';
import 'package:manabi/features/dashboard/models/dashboard_summary.dart';
import 'package:manabi/features/dashboard/data/dashboard_repository.dart';

/// Reads the organizer dashboard from the server.
final class RemoteDashboardRepository implements DashboardRepository {
  RemoteDashboardRepository({required this._api, required this.ownerId});

  final AzmoonSazApi _api;
  final String ownerId;

  @override
  Future<DashboardData> readDashboard() async {
    try {
      final apiExams = (await _api.listExams(false)).items;
      ApiSubscriptionSummary? subscription;
      try {
        subscription = await _api.readSubscription();
      } on Object {
        // The optional usage tile must not block access to exams.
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
              ? null
              : _storageUsedPercent(subscription),
        ),
        exams: exams.toList(growable: false),
      );
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  int? _storageUsedPercent(ApiSubscriptionSummary subscription) {
    if (subscription.storageLimitBytes <= 0) return null;
    final percent =
        subscription.storageBytes * 100 ~/ subscription.storageLimitBytes;
    return percent.clamp(0, 100);
  }

  DashboardExam _toDashboardExam(ApiExam exam) => DashboardExam(
    id: exam.id,
    ownerId: ownerId,
    title: exam.title,
    isDescriptive: exam.type == ApiExamType.descriptive,
    status: switch (exam.lifecycle) {
      'draft' => DashboardExamStatus.draft,
      'scheduled' => DashboardExamStatus.scheduled,
      'active' => DashboardExamStatus.active,
      _ => DashboardExamStatus.closed,
    },
    participantCount: 0,
    participantsKnown: false,
    questionCount: exam.questionCount,
    durationMinutes: (exam.durationSeconds / Duration.secondsPerMinute).ceil(),
    opensAt: exam.opensAt.toLocal(),
    closesAt: exam.closesAt.toLocal(),
    bookletFileId: exam.bookletFileId,
    publicCode: exam.publicSlug,
  );

  Future<DashboardExam> _toDashboardExamWithParticipants(ApiExam exam) async {
    final base = _toDashboardExam(exam);
    if (base.status != DashboardExamStatus.closed) return base;
    try {
      final results = await _api.getExamResults(exam.id);
      return base.copyWith(
        participantsKnown: true,
        participantCount: results.attempts.length,
      );
    } on DioException {
      return base;
    }
  }
}
