import 'package:manabi/features/subscription/models/subscription_plan.dart';

enum EntitlementStatus { active, upcoming, expired, cancelled }

typedef SubscriptionPeriod = ({
  EntitlementStatus status,
  DateTime start,
  DateTime end,
  int publications,
  int publicationLimit,
});

final class QuotaSnapshot {
  const QuotaSnapshot({
    this.plan,
    this.period,
    required this.activeExams,
    required this.activeExamLimit,
    required this.participants,
    required this.participantLimit,
    required this.storageBytes,
    required this.storageLimitBytes,
  }) : assert((plan == null) != (period == null));

  final SubscriptionPlan? plan;
  final SubscriptionPeriod? period;
  final int activeExams;
  final int activeExamLimit;
  final int participants;
  final int participantLimit;
  final int storageBytes;
  final int storageLimitBytes;
}
