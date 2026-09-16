import 'package:azmoon_saz/features/dashboard/models/dashboard_exam.dart';
import 'package:azmoon_saz/features/dashboard/models/dashboard_data.dart';
import 'package:azmoon_saz/features/dashboard/models/dashboard_summary.dart';

abstract interface class DashboardRepository {
  Future<DashboardData> readDashboard();
}

final class DemoDashboardRepository implements DashboardRepository {
  @override
  Future<DashboardData> readDashboard() => Future.value(
    const DashboardData(
      summary: DashboardSummary(
        examCount: 8,
        participantCount: 246,
        storageUsedPercent: 42,
      ),
      exams: [
        DashboardExam(
          id: 'algebra-final',
          ownerId: 'demo-owner',
          title: 'آزمون نهایی جبر',
          status: DashboardExamStatus.scheduled,
          participantCount: 32,
          questionCount: 20,
          durationMinutes: 60,
          scheduleLabel: '۲۵ شهریور، ساعت ۱۰:۰۰',
          bookletFileId: null,
        ),
        DashboardExam(
          id: 'physics-practice',
          ownerId: 'demo-owner',
          title: 'تمرین فیزیک دهم',
          status: DashboardExamStatus.draft,
          participantCount: 0,
          questionCount: 15,
          durationMinutes: 45,
          bookletFileId: null,
        ),
        DashboardExam(
          id: 'biology-midterm',
          ownerId: 'demo-owner',
          title: 'میان‌ترم زیست‌شناسی',
          status: DashboardExamStatus.closed,
          participantCount: 86,
          questionCount: 25,
          durationMinutes: 60,
          scheduleLabel: 'بسته شده در ۱۸ شهریور',
          bookletFileId: null,
        ),
      ],
    ),
  );
}
