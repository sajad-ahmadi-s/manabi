import 'package:manabi/features/results/data/local_results_repository.dart';
import 'package:manabi/features/dashboard/models/student_dashboard_attempt.dart';
import 'package:manabi/features/descriptive_participation/data/local_descriptive_repository.dart';
import 'package:manabi/features/dashboard/logic/student_progress.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:manabi/features/exam_participation/data/local_attempt_repository.dart';
import 'package:manabi/shared/local_exam_record.dart';
import 'package:manabi/features/dashboard/models/dashboard_exam.dart';
import 'package:manabi/features/dashboard/models/dashboard_data.dart';
import 'package:manabi/features/dashboard/models/dashboard_summary.dart';
import 'package:manabi/features/dashboard/data/dashboard_repository.dart';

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
    final progress = canManageExams
        ? const <String, StudentAttemptStatus>{}
        : await _readProgress();
    final savedResults = canManageExams
        ? null
        : await preferences.getString('local_results.records');
    final released = {
      if (savedResults != null && savedResults.isNotEmpty)
        for (final result in LocalExamResultsMapper.fromJson(
          savedResults,
        ).results)
          if (result.ownerId == ownerId && result.released) result.examId,
    };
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
            isDescriptive: value.type == 'descriptive',
            studentStatus: progress[value.id],
            studentResultReleased: released.contains(value.id)
                ? true
                : progress[value.id] == StudentAttemptStatus.submitted
                ? false
                : null,
            status: progress[value.id] == StudentAttemptStatus.submitted
                ? DashboardExamStatus.closed
                : value.published
                ? DashboardExamStatus.scheduled
                : DashboardExamStatus.draft,
            participantCount: 0,
            questionCount: value.questionCount,
            durationMinutes: value.durationMinutes,
            scheduleLabel: value.scheduleLabel,
            opensAt: canManageExams ? value.opensAt?.toLocal() : null,
            closesAt: canManageExams ? value.closesAt?.toLocal() : null,
            bookletFileId: value.bookletFileId,
          );
        })
        .toList();
  }

  Future<Map<String, StudentAttemptStatus>> _readProgress() async {
    final raw = await preferences.getString('local_attempts.records');
    final written = await preferences.getString('local_descriptive.attempts');
    final now = DateTime.now();
    return {
      if (raw != null && raw.isNotEmpty)
        for (final record in LocalAttemptRecordsMapper.fromJson(raw).records)
          if (record.ownerId == ownerId)
            record.examId: studentProgress(
              now: now,
              submitted: record.status == LocalAttemptStatus.submitted,
              expired: record.status == LocalAttemptStatus.timedOut,
              deadline: record.deadlineAt,
            ),
      if (written != null && written.isNotEmpty)
        for (final record in LocalDescriptiveAttemptsMapper.fromJson(
          written,
        ).attempts)
          if (record.ownerId == ownerId)
            record.examId: studentProgress(
              now: now,
              submitted: record.submitted,
              expired: record.expired,
              deadline: record.deadline,
            ),
    };
  }
}
