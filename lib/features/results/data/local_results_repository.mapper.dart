// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'local_results_repository.dart';

class LocalExamResultMapper extends ClassMapperBase<LocalExamResult> {
  LocalExamResultMapper._();

  static LocalExamResultMapper? _instance;
  static LocalExamResultMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = LocalExamResultMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'LocalExamResult';

  static String _$ownerId(LocalExamResult v) => v.ownerId;
  static const Field<LocalExamResult, String> _f$ownerId = Field(
    'ownerId',
    _$ownerId,
  );
  static String _$examOwnerId(LocalExamResult v) => v.examOwnerId;
  static const Field<LocalExamResult, String> _f$examOwnerId = Field(
    'examOwnerId',
    _$examOwnerId,
  );
  static String _$examId(LocalExamResult v) => v.examId;
  static const Field<LocalExamResult, String> _f$examId = Field(
    'examId',
    _$examId,
  );
  static int _$correct(LocalExamResult v) => v.correct;
  static const Field<LocalExamResult, int> _f$correct = Field(
    'correct',
    _$correct,
  );
  static int _$wrong(LocalExamResult v) => v.wrong;
  static const Field<LocalExamResult, int> _f$wrong = Field('wrong', _$wrong);
  static int _$unanswered(LocalExamResult v) => v.unanswered;
  static const Field<LocalExamResult, int> _f$unanswered = Field(
    'unanswered',
    _$unanswered,
  );
  static double _$score(LocalExamResult v) => v.score;
  static const Field<LocalExamResult, double> _f$score = Field(
    'score',
    _$score,
  );
  static double _$maxScore(LocalExamResult v) => v.maxScore;
  static const Field<LocalExamResult, double> _f$maxScore = Field(
    'maxScore',
    _$maxScore,
  );
  static double _$percentage(LocalExamResult v) => v.percentage;
  static const Field<LocalExamResult, double> _f$percentage = Field(
    'percentage',
    _$percentage,
  );
  static bool _$released(LocalExamResult v) => v.released;
  static const Field<LocalExamResult, bool> _f$released = Field(
    'released',
    _$released,
  );

  @override
  final MappableFields<LocalExamResult> fields = const {
    #ownerId: _f$ownerId,
    #examOwnerId: _f$examOwnerId,
    #examId: _f$examId,
    #correct: _f$correct,
    #wrong: _f$wrong,
    #unanswered: _f$unanswered,
    #score: _f$score,
    #maxScore: _f$maxScore,
    #percentage: _f$percentage,
    #released: _f$released,
  };

  static LocalExamResult _instantiate(DecodingData data) {
    return LocalExamResult(
      ownerId: data.dec(_f$ownerId),
      examOwnerId: data.dec(_f$examOwnerId),
      examId: data.dec(_f$examId),
      correct: data.dec(_f$correct),
      wrong: data.dec(_f$wrong),
      unanswered: data.dec(_f$unanswered),
      score: data.dec(_f$score),
      maxScore: data.dec(_f$maxScore),
      percentage: data.dec(_f$percentage),
      released: data.dec(_f$released),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static LocalExamResult fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LocalExamResult>(map);
  }

  static LocalExamResult fromJson(String json) {
    return ensureInitialized().decodeJson<LocalExamResult>(json);
  }
}

mixin LocalExamResultMappable {
  String toJson() {
    return LocalExamResultMapper.ensureInitialized()
        .encodeJson<LocalExamResult>(this as LocalExamResult);
  }

  Map<String, dynamic> toMap() {
    return LocalExamResultMapper.ensureInitialized().encodeMap<LocalExamResult>(
      this as LocalExamResult,
    );
  }

  LocalExamResultCopyWith<LocalExamResult, LocalExamResult, LocalExamResult>
  get copyWith =>
      _LocalExamResultCopyWithImpl<LocalExamResult, LocalExamResult>(
        this as LocalExamResult,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return LocalExamResultMapper.ensureInitialized().stringifyValue(
      this as LocalExamResult,
    );
  }

  @override
  bool operator ==(Object other) {
    return LocalExamResultMapper.ensureInitialized().equalsValue(
      this as LocalExamResult,
      other,
    );
  }

  @override
  int get hashCode {
    return LocalExamResultMapper.ensureInitialized().hashValue(
      this as LocalExamResult,
    );
  }
}

extension LocalExamResultValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LocalExamResult, $Out> {
  LocalExamResultCopyWith<$R, LocalExamResult, $Out> get $asLocalExamResult =>
      $base.as((v, t, t2) => _LocalExamResultCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class LocalExamResultCopyWith<$R, $In extends LocalExamResult, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? ownerId,
    String? examOwnerId,
    String? examId,
    int? correct,
    int? wrong,
    int? unanswered,
    double? score,
    double? maxScore,
    double? percentage,
    bool? released,
  });
  LocalExamResultCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _LocalExamResultCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LocalExamResult, $Out>
    implements LocalExamResultCopyWith<$R, LocalExamResult, $Out> {
  _LocalExamResultCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LocalExamResult> $mapper =
      LocalExamResultMapper.ensureInitialized();
  @override
  $R call({
    String? ownerId,
    String? examOwnerId,
    String? examId,
    int? correct,
    int? wrong,
    int? unanswered,
    double? score,
    double? maxScore,
    double? percentage,
    bool? released,
  }) => $apply(
    FieldCopyWithData({
      if (ownerId != null) #ownerId: ownerId,
      if (examOwnerId != null) #examOwnerId: examOwnerId,
      if (examId != null) #examId: examId,
      if (correct != null) #correct: correct,
      if (wrong != null) #wrong: wrong,
      if (unanswered != null) #unanswered: unanswered,
      if (score != null) #score: score,
      if (maxScore != null) #maxScore: maxScore,
      if (percentage != null) #percentage: percentage,
      if (released != null) #released: released,
    }),
  );
  @override
  LocalExamResult $make(CopyWithData data) => LocalExamResult(
    ownerId: data.get(#ownerId, or: $value.ownerId),
    examOwnerId: data.get(#examOwnerId, or: $value.examOwnerId),
    examId: data.get(#examId, or: $value.examId),
    correct: data.get(#correct, or: $value.correct),
    wrong: data.get(#wrong, or: $value.wrong),
    unanswered: data.get(#unanswered, or: $value.unanswered),
    score: data.get(#score, or: $value.score),
    maxScore: data.get(#maxScore, or: $value.maxScore),
    percentage: data.get(#percentage, or: $value.percentage),
    released: data.get(#released, or: $value.released),
  );

  @override
  LocalExamResultCopyWith<$R2, LocalExamResult, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _LocalExamResultCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class LocalExamResultsMapper extends ClassMapperBase<LocalExamResults> {
  LocalExamResultsMapper._();

  static LocalExamResultsMapper? _instance;
  static LocalExamResultsMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = LocalExamResultsMapper._());
      LocalExamResultMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'LocalExamResults';

  static List<LocalExamResult> _$results(LocalExamResults v) => v.results;
  static const Field<LocalExamResults, List<LocalExamResult>> _f$results =
      Field('results', _$results, opt: true, def: const []);

  @override
  final MappableFields<LocalExamResults> fields = const {#results: _f$results};

  static LocalExamResults _instantiate(DecodingData data) {
    return LocalExamResults(results: data.dec(_f$results));
  }

  @override
  final Function instantiate = _instantiate;

  static LocalExamResults fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LocalExamResults>(map);
  }

  static LocalExamResults fromJson(String json) {
    return ensureInitialized().decodeJson<LocalExamResults>(json);
  }
}

mixin LocalExamResultsMappable {
  String toJson() {
    return LocalExamResultsMapper.ensureInitialized()
        .encodeJson<LocalExamResults>(this as LocalExamResults);
  }

  Map<String, dynamic> toMap() {
    return LocalExamResultsMapper.ensureInitialized()
        .encodeMap<LocalExamResults>(this as LocalExamResults);
  }

  LocalExamResultsCopyWith<LocalExamResults, LocalExamResults, LocalExamResults>
  get copyWith =>
      _LocalExamResultsCopyWithImpl<LocalExamResults, LocalExamResults>(
        this as LocalExamResults,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return LocalExamResultsMapper.ensureInitialized().stringifyValue(
      this as LocalExamResults,
    );
  }

  @override
  bool operator ==(Object other) {
    return LocalExamResultsMapper.ensureInitialized().equalsValue(
      this as LocalExamResults,
      other,
    );
  }

  @override
  int get hashCode {
    return LocalExamResultsMapper.ensureInitialized().hashValue(
      this as LocalExamResults,
    );
  }
}

extension LocalExamResultsValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LocalExamResults, $Out> {
  LocalExamResultsCopyWith<$R, LocalExamResults, $Out>
  get $asLocalExamResults =>
      $base.as((v, t, t2) => _LocalExamResultsCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class LocalExamResultsCopyWith<$R, $In extends LocalExamResults, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    LocalExamResult,
    LocalExamResultCopyWith<$R, LocalExamResult, LocalExamResult>
  >
  get results;
  $R call({List<LocalExamResult>? results});
  LocalExamResultsCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _LocalExamResultsCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LocalExamResults, $Out>
    implements LocalExamResultsCopyWith<$R, LocalExamResults, $Out> {
  _LocalExamResultsCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LocalExamResults> $mapper =
      LocalExamResultsMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    LocalExamResult,
    LocalExamResultCopyWith<$R, LocalExamResult, LocalExamResult>
  >
  get results => ListCopyWith(
    $value.results,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(results: v),
  );
  @override
  $R call({List<LocalExamResult>? results}) =>
      $apply(FieldCopyWithData({if (results != null) #results: results}));
  @override
  LocalExamResults $make(CopyWithData data) =>
      LocalExamResults(results: data.get(#results, or: $value.results));

  @override
  LocalExamResultsCopyWith<$R2, LocalExamResults, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _LocalExamResultsCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

