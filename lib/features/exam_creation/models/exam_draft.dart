import 'package:azmoon_saz/features/exam_creation/models/exam_creation_type.dart';

/// The app-facing representation of an editable exam configuration.
final class ExamDraft {
  const ExamDraft({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.type,
    required this.questionCount,
    required this.durationMinutes,
    required this.opensAt,
    required this.closesAt,
    this.isPersisted = false,
    this.published = false,
    this.bookletFileId,
    this.scheduleLabel,
    this.negativeMarkNumerator = 0,
    this.negativeMarkDenominator = 1,
    this.practiceEnabled = false,
    this.practiceAttemptLimit = 0,
  });

  final String id;
  final String ownerId;
  final String title;
  final ExamCreationType type;
  final int questionCount;
  final int durationMinutes;
  final DateTime opensAt;
  final DateTime closesAt;
  final bool isPersisted;
  final bool published;
  final String? bookletFileId;
  final String? scheduleLabel;
  final int negativeMarkNumerator;
  final int negativeMarkDenominator;
  final bool practiceEnabled;
  final int practiceAttemptLimit;

  ExamDraft copyWith({
    String? id,
    String? ownerId,
    String? title,
    ExamCreationType? type,
    int? questionCount,
    int? durationMinutes,
    DateTime? opensAt,
    DateTime? closesAt,
    bool? isPersisted,
    bool? published,
    String? bookletFileId,
    String? scheduleLabel,
    int? negativeMarkNumerator,
    int? negativeMarkDenominator,
    bool? practiceEnabled,
    int? practiceAttemptLimit,
  }) => ExamDraft(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    title: title ?? this.title,
    type: type ?? this.type,
    questionCount: questionCount ?? this.questionCount,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    opensAt: opensAt ?? this.opensAt,
    closesAt: closesAt ?? this.closesAt,
    isPersisted: isPersisted ?? this.isPersisted,
    published: published ?? this.published,
    bookletFileId: bookletFileId ?? this.bookletFileId,
    scheduleLabel: scheduleLabel ?? this.scheduleLabel,
    negativeMarkNumerator: negativeMarkNumerator ?? this.negativeMarkNumerator,
    negativeMarkDenominator:
        negativeMarkDenominator ?? this.negativeMarkDenominator,
    practiceEnabled: practiceEnabled ?? this.practiceEnabled,
    practiceAttemptLimit: practiceAttemptLimit ?? this.practiceAttemptLimit,
  );
}
