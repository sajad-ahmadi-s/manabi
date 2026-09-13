// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'result_entry.dart';

class ResultEntryMapper extends ClassMapperBase<ResultEntry> {
  ResultEntryMapper._();

  static ResultEntryMapper? _instance;
  static ResultEntryMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ResultEntryMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'ResultEntry';

  static String _$attemptId(ResultEntry v) => v.attemptId;
  static const Field<ResultEntry, String> _f$attemptId = Field(
    'attemptId',
    _$attemptId,
  );
  static String _$studentId(ResultEntry v) => v.studentId;
  static const Field<ResultEntry, String> _f$studentId = Field(
    'studentId',
    _$studentId,
  );
  static String _$studentDisplayName(ResultEntry v) => v.studentDisplayName;
  static const Field<ResultEntry, String> _f$studentDisplayName = Field(
    'studentDisplayName',
    _$studentDisplayName,
  );
  static double _$score(ResultEntry v) => v.score;
  static const Field<ResultEntry, double> _f$score = Field('score', _$score);
  static double _$maxScore(ResultEntry v) => v.maxScore;
  static const Field<ResultEntry, double> _f$maxScore = Field(
    'maxScore',
    _$maxScore,
  );
  static double _$percentage(ResultEntry v) => v.percentage;
  static const Field<ResultEntry, double> _f$percentage = Field(
    'percentage',
    _$percentage,
  );
  static int _$correctCount(ResultEntry v) => v.correctCount;
  static const Field<ResultEntry, int> _f$correctCount = Field(
    'correctCount',
    _$correctCount,
  );
  static int _$wrongCount(ResultEntry v) => v.wrongCount;
  static const Field<ResultEntry, int> _f$wrongCount = Field(
    'wrongCount',
    _$wrongCount,
  );
  static int _$unansweredCount(ResultEntry v) => v.unansweredCount;
  static const Field<ResultEntry, int> _f$unansweredCount = Field(
    'unansweredCount',
    _$unansweredCount,
  );
  static int _$rank(ResultEntry v) => v.rank;
  static const Field<ResultEntry, int> _f$rank = Field('rank', _$rank);

  @override
  final MappableFields<ResultEntry> fields = const {
    #attemptId: _f$attemptId,
    #studentId: _f$studentId,
    #studentDisplayName: _f$studentDisplayName,
    #score: _f$score,
    #maxScore: _f$maxScore,
    #percentage: _f$percentage,
    #correctCount: _f$correctCount,
    #wrongCount: _f$wrongCount,
    #unansweredCount: _f$unansweredCount,
    #rank: _f$rank,
  };

  static ResultEntry _instantiate(DecodingData data) {
    return ResultEntry(
      attemptId: data.dec(_f$attemptId),
      studentId: data.dec(_f$studentId),
      studentDisplayName: data.dec(_f$studentDisplayName),
      score: data.dec(_f$score),
      maxScore: data.dec(_f$maxScore),
      percentage: data.dec(_f$percentage),
      correctCount: data.dec(_f$correctCount),
      wrongCount: data.dec(_f$wrongCount),
      unansweredCount: data.dec(_f$unansweredCount),
      rank: data.dec(_f$rank),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ResultEntry fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ResultEntry>(map);
  }

  static ResultEntry fromJson(String json) {
    return ensureInitialized().decodeJson<ResultEntry>(json);
  }
}

mixin ResultEntryMappable {
  String toJson() {
    return ResultEntryMapper.ensureInitialized().encodeJson<ResultEntry>(
      this as ResultEntry,
    );
  }

  Map<String, dynamic> toMap() {
    return ResultEntryMapper.ensureInitialized().encodeMap<ResultEntry>(
      this as ResultEntry,
    );
  }

  ResultEntryCopyWith<ResultEntry, ResultEntry, ResultEntry> get copyWith =>
      _ResultEntryCopyWithImpl<ResultEntry, ResultEntry>(
        this as ResultEntry,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ResultEntryMapper.ensureInitialized().stringifyValue(
      this as ResultEntry,
    );
  }

  @override
  bool operator ==(Object other) {
    return ResultEntryMapper.ensureInitialized().equalsValue(
      this as ResultEntry,
      other,
    );
  }

  @override
  int get hashCode {
    return ResultEntryMapper.ensureInitialized().hashValue(this as ResultEntry);
  }
}

extension ResultEntryValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ResultEntry, $Out> {
  ResultEntryCopyWith<$R, ResultEntry, $Out> get $asResultEntry =>
      $base.as((v, t, t2) => _ResultEntryCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ResultEntryCopyWith<$R, $In extends ResultEntry, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? attemptId,
    String? studentId,
    String? studentDisplayName,
    double? score,
    double? maxScore,
    double? percentage,
    int? correctCount,
    int? wrongCount,
    int? unansweredCount,
    int? rank,
  });
  ResultEntryCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ResultEntryCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ResultEntry, $Out>
    implements ResultEntryCopyWith<$R, ResultEntry, $Out> {
  _ResultEntryCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ResultEntry> $mapper =
      ResultEntryMapper.ensureInitialized();
  @override
  $R call({
    String? attemptId,
    String? studentId,
    String? studentDisplayName,
    double? score,
    double? maxScore,
    double? percentage,
    int? correctCount,
    int? wrongCount,
    int? unansweredCount,
    int? rank,
  }) => $apply(
    FieldCopyWithData({
      if (attemptId != null) #attemptId: attemptId,
      if (studentId != null) #studentId: studentId,
      if (studentDisplayName != null) #studentDisplayName: studentDisplayName,
      if (score != null) #score: score,
      if (maxScore != null) #maxScore: maxScore,
      if (percentage != null) #percentage: percentage,
      if (correctCount != null) #correctCount: correctCount,
      if (wrongCount != null) #wrongCount: wrongCount,
      if (unansweredCount != null) #unansweredCount: unansweredCount,
      if (rank != null) #rank: rank,
    }),
  );
  @override
  ResultEntry $make(CopyWithData data) => ResultEntry(
    attemptId: data.get(#attemptId, or: $value.attemptId),
    studentId: data.get(#studentId, or: $value.studentId),
    studentDisplayName: data.get(
      #studentDisplayName,
      or: $value.studentDisplayName,
    ),
    score: data.get(#score, or: $value.score),
    maxScore: data.get(#maxScore, or: $value.maxScore),
    percentage: data.get(#percentage, or: $value.percentage),
    correctCount: data.get(#correctCount, or: $value.correctCount),
    wrongCount: data.get(#wrongCount, or: $value.wrongCount),
    unansweredCount: data.get(#unansweredCount, or: $value.unansweredCount),
    rank: data.get(#rank, or: $value.rank),
  );

  @override
  ResultEntryCopyWith<$R2, ResultEntry, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ResultEntryCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

