import 'package:shared_preferences/shared_preferences.dart';

import '../../../shared/local_exam_record.dart';
import '../models/dashboard_exam.dart';
import '../models/dashboard_summary.dart';
import 'dashboard_repository.dart';

final class LocalDashboardRepository implements DashboardRepository {
  LocalDashboardRepository({required this.preferences, required this.ownerId});

  final SharedPreferencesAsync preferences;
  final String ownerId;

  @override
  Future<DashboardSummary> readSummary() async {
    final exams = await _readExams();
    return DashboardSummary(
      examCount: exams.length,
      participantCount: exams.fold(
        0,
        (sum, exam) => sum + exam.participantCount,
      ),
      storageUsedPercent: 0,
    );
  }

  @override
  Future<List<DashboardExam>> readExams() => _readExams();

  Future<List<DashboardExam>> _readExams() async {
    final raw = await preferences.getString('local_exams.records');
    if (raw == null || raw.isEmpty) return [];
    final records = LocalExamRecordsMapper.fromJson(raw).records;
    return records.where((value) => value.ownerId == ownerId).map((value) {
      return DashboardExam(
        id: value.id,
        title: value.title,
        status: DashboardExamStatus.draft,
        participantCount: 0,
        questionCount: value.questionCount,
        scheduleLabel: value.scheduleLabel,
      );
    }).toList();
  }
}
