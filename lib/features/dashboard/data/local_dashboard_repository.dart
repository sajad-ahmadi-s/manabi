import 'package:shared_preferences/shared_preferences.dart';

import 'package:azmoon_saz/features/exam_participation/data/local_attempt_repository.dart';
import 'package:azmoon_saz/shared/local_exam_record.dart';
import 'package:azmoon_saz/features/dashboard/models/dashboard_exam.dart';
import 'package:azmoon_saz/features/dashboard/models/dashboard_data.dart';
import 'package:azmoon_saz/features/dashboard/models/dashboard_summary.dart';
import 'package:azmoon_saz/features/dashboard/data/dashboard_repository.dart';

final class LocalDashboardRepository implements DashboardRepository {
  LocalDashboardRepository({
    required this.preferences,
    required this.ownerId,
    required this.canManageExams,
  });

  final SharedPreferencesAsync preferences;
  final String ownerId;
  final bool canManageExams;

  @override
  Future<DashboardData> readDashboard() async {
    final exams = await _readExams();
    return DashboardData(
      summary: DashboardSummary(
        examCount: exams.length,
        participantCount: exams.fold(
          0,
          (sum, exam) => sum + exam.participantCount,
        ),
        storageUsedPercent: 0,
      ),
      exams: exams,
    );
  }

  Future<List<DashboardExam>> _readExams() async {
    final raw = await preferences.getString('local_exams.records');
    if (raw == null || raw.isEmpty) return [];
    final records = LocalExamRecordsMapper.fromJson(raw).records;
    final completedExamIds = canManageExams
        ? <String>{}
        : await _readCompletedExamIds();
    return records
        .where((value) {
          if (canManageExams) return value.ownerId == ownerId;
          return value.published;
        })
        .map((value) {
          return DashboardExam(
            id: value.id,
            ownerId: value.ownerId,
            title: value.title,
            status: completedExamIds.contains(value.id)
                ? DashboardExamStatus.closed
                : value.published
                ? DashboardExamStatus.scheduled
                : DashboardExamStatus.draft,
            participantCount: 0,
            questionCount: value.questionCount,
            durationMinutes: value.durationMinutes,
            scheduleLabel: value.scheduleLabel,
            bookletFileId: value.bookletFileId,
          );
        })
        .toList();
  }

  Future<Set<String>> _readCompletedExamIds() async {
    final raw = await preferences.getString('local_attempts.records');
    if (raw == null || raw.isEmpty) return {};
    final records = LocalAttemptRecordsMapper.fromJson(raw).records;
    return records
        .where(
          (value) =>
              value.ownerId == ownerId &&
              value.status == LocalAttemptStatus.submitted,
        )
        .map((value) => value.examId)
        .toSet();
  }
}
