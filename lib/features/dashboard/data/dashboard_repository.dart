import '../models/dashboard_exam.dart';
import '../models/dashboard_summary.dart';

abstract interface class DashboardRepository {
  Future<DashboardSummary> readSummary();
  Future<List<DashboardExam>> readExams();
}

final class DemoDashboardRepository implements DashboardRepository {
  @override
  Future<DashboardSummary> readSummary() => Future.value(
    const DashboardSummary(
      examCount: 8,
      participantCount: 246,
      storageUsedPercent: 42,
    ),
  );

  @override
  Future<List<DashboardExam>> readExams() => Future.value(const [
    DashboardExam(
      id: 'algebra-final',
      title: 'آزمون نهایی جبر',
      status: DashboardExamStatus.scheduled,
      participantCount: 32,
      questionCount: 20,
      scheduleLabel: '۲۵ شهریور، ساعت ۱۰:۰۰',
    ),
    DashboardExam(
      id: 'physics-practice',
      title: 'تمرین فیزیک دهم',
      status: DashboardExamStatus.draft,
      participantCount: 0,
      questionCount: 15,
    ),
    DashboardExam(
      id: 'biology-midterm',
      title: 'میان‌ترم زیست‌شناسی',
      status: DashboardExamStatus.closed,
      participantCount: 86,
      questionCount: 25,
      scheduleLabel: 'بسته شده در ۱۸ شهریور',
    ),
  ]);
}
