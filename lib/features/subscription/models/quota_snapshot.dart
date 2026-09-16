import 'package:azmoon_saz/features/subscription/models/subscription_plan.dart';

final class QuotaSnapshot {
  const QuotaSnapshot({
    required this.plan,
    required this.activeExams,
    required this.activeExamLimit,
    required this.participants,
    required this.participantLimit,
    required this.storageBytes,
    required this.storageLimitBytes,
  });

  final SubscriptionPlan plan;
  final int activeExams;
  final int activeExamLimit;
  final int participants;
  final int participantLimit;
  final int storageBytes;
  final int storageLimitBytes;

  double get storagePercent =>
      storageLimitBytes == 0 ? 0 : storageBytes / storageLimitBytes;
}
