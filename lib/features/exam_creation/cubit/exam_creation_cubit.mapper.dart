// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'exam_creation_cubit.dart';

class ExamCreationStateMapper extends ClassMapperBase<ExamCreationState> {
  ExamCreationStateMapper._();

  static ExamCreationStateMapper? _instance;
  static ExamCreationStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ExamCreationStateMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'ExamCreationState';

  static String _$id(ExamCreationState v) => v.id;
  static const Field<ExamCreationState, String> _f$id = Field('id', _$id);
  static DateTime _$opensAt(ExamCreationState v) => v.opensAt;
  static const Field<ExamCreationState, DateTime> _f$opensAt = Field(
    'opensAt',
    _$opensAt,
  );
  static DateTime _$closesAt(ExamCreationState v) => v.closesAt;
  static const Field<ExamCreationState, DateTime> _f$closesAt = Field(
    'closesAt',
    _$closesAt,
  );
  static String _$title(ExamCreationState v) => v.title;
  static const Field<ExamCreationState, String> _f$title = Field(
    'title',
    _$title,
    opt: true,
    def: '',
  );
  static ExamCreationType _$type(ExamCreationState v) => v.type;
  static const Field<ExamCreationState, ExamCreationType> _f$type = Field(
    'type',
    _$type,
    opt: true,
    def: ExamCreationType.multipleChoice,
  );
  static int _$questionCount(ExamCreationState v) => v.questionCount;
  static const Field<ExamCreationState, int> _f$questionCount = Field(
    'questionCount',
    _$questionCount,
    opt: true,
    def: 20,
  );
  static int _$durationMinutes(ExamCreationState v) => v.durationMinutes;
  static const Field<ExamCreationState, int> _f$durationMinutes = Field(
    'durationMinutes',
    _$durationMinutes,
    opt: true,
    def: 60,
  );
  static bool _$isPersisted(ExamCreationState v) => v.isPersisted;
  static const Field<ExamCreationState, bool> _f$isPersisted = Field(
    'isPersisted',
    _$isPersisted,
    opt: true,
    def: false,
  );
  static String? _$bookletFileId(ExamCreationState v) => v.bookletFileId;
  static const Field<ExamCreationState, String> _f$bookletFileId = Field(
    'bookletFileId',
    _$bookletFileId,
    opt: true,
  );
  static int _$negativeMarkNumerator(ExamCreationState v) =>
      v.negativeMarkNumerator;
  static const Field<ExamCreationState, int> _f$negativeMarkNumerator = Field(
    'negativeMarkNumerator',
    _$negativeMarkNumerator,
    opt: true,
    def: 0,
  );
  static int _$negativeMarkDenominator(ExamCreationState v) =>
      v.negativeMarkDenominator;
  static const Field<ExamCreationState, int> _f$negativeMarkDenominator = Field(
    'negativeMarkDenominator',
    _$negativeMarkDenominator,
    opt: true,
    def: 1,
  );
  static bool _$practiceEnabled(ExamCreationState v) => v.practiceEnabled;
  static const Field<ExamCreationState, bool> _f$practiceEnabled = Field(
    'practiceEnabled',
    _$practiceEnabled,
    opt: true,
    def: false,
  );
  static int _$practiceAttemptLimit(ExamCreationState v) =>
      v.practiceAttemptLimit;
  static const Field<ExamCreationState, int> _f$practiceAttemptLimit = Field(
    'practiceAttemptLimit',
    _$practiceAttemptLimit,
    opt: true,
    def: 0,
  );

  @override
  final MappableFields<ExamCreationState> fields = const {
    #id: _f$id,
    #opensAt: _f$opensAt,
    #closesAt: _f$closesAt,
    #title: _f$title,
    #type: _f$type,
    #questionCount: _f$questionCount,
    #durationMinutes: _f$durationMinutes,
    #isPersisted: _f$isPersisted,
    #bookletFileId: _f$bookletFileId,
    #negativeMarkNumerator: _f$negativeMarkNumerator,
    #negativeMarkDenominator: _f$negativeMarkDenominator,
    #practiceEnabled: _f$practiceEnabled,
    #practiceAttemptLimit: _f$practiceAttemptLimit,
  };

  static ExamCreationState _instantiate(DecodingData data) {
    return ExamCreationState(
      id: data.dec(_f$id),
      opensAt: data.dec(_f$opensAt),
      closesAt: data.dec(_f$closesAt),
      title: data.dec(_f$title),
      type: data.dec(_f$type),
      questionCount: data.dec(_f$questionCount),
      durationMinutes: data.dec(_f$durationMinutes),
      isPersisted: data.dec(_f$isPersisted),
      bookletFileId: data.dec(_f$bookletFileId),
      negativeMarkNumerator: data.dec(_f$negativeMarkNumerator),
      negativeMarkDenominator: data.dec(_f$negativeMarkDenominator),
      practiceEnabled: data.dec(_f$practiceEnabled),
      practiceAttemptLimit: data.dec(_f$practiceAttemptLimit),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ExamCreationState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ExamCreationState>(map);
  }

  static ExamCreationState fromJson(String json) {
    return ensureInitialized().decodeJson<ExamCreationState>(json);
  }
}

mixin ExamCreationStateMappable {
  String toJson() {
    return ExamCreationStateMapper.ensureInitialized()
        .encodeJson<ExamCreationState>(this as ExamCreationState);
  }

  Map<String, dynamic> toMap() {
    return ExamCreationStateMapper.ensureInitialized()
        .encodeMap<ExamCreationState>(this as ExamCreationState);
  }

  ExamCreationStateCopyWith<
    ExamCreationState,
    ExamCreationState,
    ExamCreationState
  >
  get copyWith =>
      _ExamCreationStateCopyWithImpl<ExamCreationState, ExamCreationState>(
        this as ExamCreationState,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ExamCreationStateMapper.ensureInitialized().stringifyValue(
      this as ExamCreationState,
    );
  }

  @override
  bool operator ==(Object other) {
    return ExamCreationStateMapper.ensureInitialized().equalsValue(
      this as ExamCreationState,
      other,
    );
  }

  @override
  int get hashCode {
    return ExamCreationStateMapper.ensureInitialized().hashValue(
      this as ExamCreationState,
    );
  }
}

extension ExamCreationStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ExamCreationState, $Out> {
  ExamCreationStateCopyWith<$R, ExamCreationState, $Out>
  get $asExamCreationState => $base.as(
    (v, t, t2) => _ExamCreationStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class ExamCreationStateCopyWith<
  $R,
  $In extends ExamCreationState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? id,
    DateTime? opensAt,
    DateTime? closesAt,
    String? title,
    ExamCreationType? type,
    int? questionCount,
    int? durationMinutes,
    bool? isPersisted,
    String? bookletFileId,
    int? negativeMarkNumerator,
    int? negativeMarkDenominator,
    bool? practiceEnabled,
    int? practiceAttemptLimit,
  });
  ExamCreationStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ExamCreationStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ExamCreationState, $Out>
    implements ExamCreationStateCopyWith<$R, ExamCreationState, $Out> {
  _ExamCreationStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ExamCreationState> $mapper =
      ExamCreationStateMapper.ensureInitialized();
  @override
  $R call({
    String? id,
    DateTime? opensAt,
    DateTime? closesAt,
    String? title,
    ExamCreationType? type,
    int? questionCount,
    int? durationMinutes,
    bool? isPersisted,
    Object? bookletFileId = $none,
    int? negativeMarkNumerator,
    int? negativeMarkDenominator,
    bool? practiceEnabled,
    int? practiceAttemptLimit,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (opensAt != null) #opensAt: opensAt,
      if (closesAt != null) #closesAt: closesAt,
      if (title != null) #title: title,
      if (type != null) #type: type,
      if (questionCount != null) #questionCount: questionCount,
      if (durationMinutes != null) #durationMinutes: durationMinutes,
      if (isPersisted != null) #isPersisted: isPersisted,
      if (bookletFileId != $none) #bookletFileId: bookletFileId,
      if (negativeMarkNumerator != null)
        #negativeMarkNumerator: negativeMarkNumerator,
      if (negativeMarkDenominator != null)
        #negativeMarkDenominator: negativeMarkDenominator,
      if (practiceEnabled != null) #practiceEnabled: practiceEnabled,
      if (practiceAttemptLimit != null)
        #practiceAttemptLimit: practiceAttemptLimit,
    }),
  );
  @override
  ExamCreationState $make(CopyWithData data) => ExamCreationState(
    id: data.get(#id, or: $value.id),
    opensAt: data.get(#opensAt, or: $value.opensAt),
    closesAt: data.get(#closesAt, or: $value.closesAt),
    title: data.get(#title, or: $value.title),
    type: data.get(#type, or: $value.type),
    questionCount: data.get(#questionCount, or: $value.questionCount),
    durationMinutes: data.get(#durationMinutes, or: $value.durationMinutes),
    isPersisted: data.get(#isPersisted, or: $value.isPersisted),
    bookletFileId: data.get(#bookletFileId, or: $value.bookletFileId),
    negativeMarkNumerator: data.get(
      #negativeMarkNumerator,
      or: $value.negativeMarkNumerator,
    ),
    negativeMarkDenominator: data.get(
      #negativeMarkDenominator,
      or: $value.negativeMarkDenominator,
    ),
    practiceEnabled: data.get(#practiceEnabled, or: $value.practiceEnabled),
    practiceAttemptLimit: data.get(
      #practiceAttemptLimit,
      or: $value.practiceAttemptLimit,
    ),
  );

  @override
  ExamCreationStateCopyWith<$R2, ExamCreationState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ExamCreationStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

