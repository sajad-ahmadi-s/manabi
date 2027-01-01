import 'package:intl/intl.dart';
import 'package:manabi/features/subscription/models/quota_snapshot.dart';

EntitlementStatus effectiveStatus(SubscriptionPeriod period, DateTime now) {
  if (period.status != EntitlementStatus.active) return period.status;
  if (now.isBefore(period.start)) return EntitlementStatus.upcoming;
  if (!now.isBefore(period.end)) return EntitlementStatus.expired;
  return EntitlementStatus.active;
}

double quotaProgress(int used, int limit) =>
    limit <= 0 ? 0 : (used / limit).clamp(0, 1);

String quotaValue(int used, int limit) {
  final number = NumberFormat.decimalPattern('en');
  return '${number.format(used)} / ${number.format(limit)}';
}

String periodTime(DateTime value) =>
    value.toUtc().toIso8601String().split('.').first.replaceFirst('T', ' ');

bool limitReached(int used, int limit) => used >= limit;

String storagePercentage(int used, int limit, {required bool persian}) =>
    '${(quotaProgress(used, limit) * 100).round()}${persian ? '٪' : '%'}';
