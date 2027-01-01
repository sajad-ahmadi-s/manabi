import 'package:dart_mappable/dart_mappable.dart';

part 'local_exam_record.mapper.dart';

@MappableClass()
final class LocalExamRecord with LocalExamRecordMappable {
  const LocalExamRecord({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.type,
    required this.questionCount,
    required this.durationMinutes,
    this.published = false,
    this.bookletFileId,
    this.scheduleLabel,
    this.opensAt,
    this.closesAt,
    this.negativeMarkNumerator = 0,
    this.negativeMarkDenominator = 1,
    this.practiceEnabled = false,
    this.practiceAttemptLimit = 0,
  });

  final String id;
  final String ownerId;
  final String title;
  final String type;
  final int questionCount;
  final int durationMinutes;
  final bool published;
  final String? bookletFileId;
  final String? scheduleLabel;
  final DateTime? opensAt;
  final DateTime? closesAt;
  final int negativeMarkNumerator;
  final int negativeMarkDenominator;
  final bool practiceEnabled;
  final int practiceAttemptLimit;
}

@MappableClass()
final class LocalExamRecords with LocalExamRecordsMappable {
  const LocalExamRecords({this.records = const []});

  final List<LocalExamRecord> records;
}
