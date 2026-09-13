// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'organizer_exam_results.dart';

class OrganizerExamResultsMapper extends ClassMapperBase<OrganizerExamResults> {
  OrganizerExamResultsMapper._();

  static OrganizerExamResultsMapper? _instance;
  static OrganizerExamResultsMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = OrganizerExamResultsMapper._());
      ResultEntryMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'OrganizerExamResults';

  static String _$examId(OrganizerExamResults v) => v.examId;
  static const Field<OrganizerExamResults, String> _f$examId = Field(
    'examId',
    _$examId,
  );
  static String _$examTitle(OrganizerExamResults v) => v.examTitle;
  static const Field<OrganizerExamResults, String> _f$examTitle = Field(
    'examTitle',
    _$examTitle,
  );
  static bool _$released(OrganizerExamResults v) => v.released;
  static const Field<OrganizerExamResults, bool> _f$released = Field(
    'released',
    _$released,
  );
  static List<ResultEntry> _$attempts(OrganizerExamResults v) => v.attempts;
  static const Field<OrganizerExamResults, List<ResultEntry>> _f$attempts =
      Field('attempts', _$attempts);
  static DateTime? _$finalizedAt(OrganizerExamResults v) => v.finalizedAt;
  static const Field<OrganizerExamResults, DateTime> _f$finalizedAt = Field(
    'finalizedAt',
    _$finalizedAt,
    opt: true,
  );

  @override
  final MappableFields<OrganizerExamResults> fields = const {
    #examId: _f$examId,
    #examTitle: _f$examTitle,
    #released: _f$released,
    #attempts: _f$attempts,
    #finalizedAt: _f$finalizedAt,
  };

  static OrganizerExamResults _instantiate(DecodingData data) {
    return OrganizerExamResults(
      examId: data.dec(_f$examId),
      examTitle: data.dec(_f$examTitle),
      released: data.dec(_f$released),
      attempts: data.dec(_f$attempts),
      finalizedAt: data.dec(_f$finalizedAt),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static OrganizerExamResults fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<OrganizerExamResults>(map);
  }

  static OrganizerExamResults fromJson(String json) {
    return ensureInitialized().decodeJson<OrganizerExamResults>(json);
  }
}

mixin OrganizerExamResultsMappable {
  String toJson() {
    return OrganizerExamResultsMapper.ensureInitialized()
        .encodeJson<OrganizerExamResults>(this as OrganizerExamResults);
  }

  Map<String, dynamic> toMap() {
    return OrganizerExamResultsMapper.ensureInitialized()
        .encodeMap<OrganizerExamResults>(this as OrganizerExamResults);
  }

  OrganizerExamResultsCopyWith<
    OrganizerExamResults,
    OrganizerExamResults,
    OrganizerExamResults
  >
  get copyWith =>
      _OrganizerExamResultsCopyWithImpl<
        OrganizerExamResults,
        OrganizerExamResults
      >(this as OrganizerExamResults, $identity, $identity);
  @override
  String toString() {
    return OrganizerExamResultsMapper.ensureInitialized().stringifyValue(
      this as OrganizerExamResults,
    );
  }

  @override
  bool operator ==(Object other) {
    return OrganizerExamResultsMapper.ensureInitialized().equalsValue(
      this as OrganizerExamResults,
      other,
    );
  }

  @override
  int get hashCode {
    return OrganizerExamResultsMapper.ensureInitialized().hashValue(
      this as OrganizerExamResults,
    );
  }
}

extension OrganizerExamResultsValueCopy<$R, $Out>
    on ObjectCopyWith<$R, OrganizerExamResults, $Out> {
  OrganizerExamResultsCopyWith<$R, OrganizerExamResults, $Out>
  get $asOrganizerExamResults => $base.as(
    (v, t, t2) => _OrganizerExamResultsCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class OrganizerExamResultsCopyWith<
  $R,
  $In extends OrganizerExamResults,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    ResultEntry,
    ResultEntryCopyWith<$R, ResultEntry, ResultEntry>
  >
  get attempts;
  $R call({
    String? examId,
    String? examTitle,
    bool? released,
    List<ResultEntry>? attempts,
    DateTime? finalizedAt,
  });
  OrganizerExamResultsCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _OrganizerExamResultsCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, OrganizerExamResults, $Out>
    implements OrganizerExamResultsCopyWith<$R, OrganizerExamResults, $Out> {
  _OrganizerExamResultsCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<OrganizerExamResults> $mapper =
      OrganizerExamResultsMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    ResultEntry,
    ResultEntryCopyWith<$R, ResultEntry, ResultEntry>
  >
  get attempts => ListCopyWith(
    $value.attempts,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(attempts: v),
  );
  @override
  $R call({
    String? examId,
    String? examTitle,
    bool? released,
    List<ResultEntry>? attempts,
    Object? finalizedAt = $none,
  }) => $apply(
    FieldCopyWithData({
      if (examId != null) #examId: examId,
      if (examTitle != null) #examTitle: examTitle,
      if (released != null) #released: released,
      if (attempts != null) #attempts: attempts,
      if (finalizedAt != $none) #finalizedAt: finalizedAt,
    }),
  );
  @override
  OrganizerExamResults $make(CopyWithData data) => OrganizerExamResults(
    examId: data.get(#examId, or: $value.examId),
    examTitle: data.get(#examTitle, or: $value.examTitle),
    released: data.get(#released, or: $value.released),
    attempts: data.get(#attempts, or: $value.attempts),
    finalizedAt: data.get(#finalizedAt, or: $value.finalizedAt),
  );

  @override
  OrganizerExamResultsCopyWith<$R2, OrganizerExamResults, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _OrganizerExamResultsCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

