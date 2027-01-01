import 'package:dart_mappable/dart_mappable.dart';

part 'dashboard_summary.mapper.dart';

@MappableClass()
final class DashboardSummary with DashboardSummaryMappable {
  const DashboardSummary({
    required this.examCount,
    required this.participantCount,
    required this.storageUsedPercent,
  });

  final int examCount;
  final int participantCount;
  final int? storageUsedPercent;
}
