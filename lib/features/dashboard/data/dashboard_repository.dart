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
  ]);
}
