// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'exam_access_cubit.dart';

class ExamAccessStateMapper extends ClassMapperBase<ExamAccessState> {
  ExamAccessStateMapper._();

  static ExamAccessStateMapper? _instance;
  static ExamAccessStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ExamAccessStateMapper._());
      ParticipantExamMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ExamAccessState';

  static ExamAccessStatus _$status(ExamAccessState v) => v.status;
  static const Field<ExamAccessState, ExamAccessStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: ExamAccessStatus.initial,
  );
  static ParticipantExam? _$exam(ExamAccessState v) => v.exam;
  static const Field<ExamAccessState, ParticipantExam> _f$exam = Field(
    'exam',
    _$exam,
    opt: true,
  );
  static String? _$errorCode(ExamAccessState v) => v.errorCode;
  static const Field<ExamAccessState, String> _f$errorCode = Field(
    'errorCode',
    _$errorCode,
    opt: true,
  );

  @override
  final MappableFields<ExamAccessState> fields = const {
    #status: _f$status,
    #exam: _f$exam,
    #errorCode: _f$errorCode,
  };

  static ExamAccessState _instantiate(DecodingData data) {
    return ExamAccessState(
      status: data.dec(_f$status),
      exam: data.dec(_f$exam),
      errorCode: data.dec(_f$errorCode),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ExamAccessState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ExamAccessState>(map);
  }

  static ExamAccessState fromJson(String json) {
    return ensureInitialized().decodeJson<ExamAccessState>(json);
  }
}

mixin ExamAccessStateMappable {
  String toJson() {
    return ExamAccessStateMapper.ensureInitialized()
        .encodeJson<ExamAccessState>(this as ExamAccessState);
  }

  Map<String, dynamic> toMap() {
    return ExamAccessStateMapper.ensureInitialized().encodeMap<ExamAccessState>(
      this as ExamAccessState,
    );
  }

  ExamAccessStateCopyWith<ExamAccessState, ExamAccessState, ExamAccessState>
  get copyWith =>
      _ExamAccessStateCopyWithImpl<ExamAccessState, ExamAccessState>(
        this as ExamAccessState,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ExamAccessStateMapper.ensureInitialized().stringifyValue(
      this as ExamAccessState,
    );
  }

  @override
  bool operator ==(Object other) {
    return ExamAccessStateMapper.ensureInitialized().equalsValue(
      this as ExamAccessState,
      other,
    );
  }

  @override
  int get hashCode {
    return ExamAccessStateMapper.ensureInitialized().hashValue(
      this as ExamAccessState,
    );
  }
}

extension ExamAccessStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ExamAccessState, $Out> {
  ExamAccessStateCopyWith<$R, ExamAccessState, $Out> get $asExamAccessState =>
      $base.as((v, t, t2) => _ExamAccessStateCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ExamAccessStateCopyWith<$R, $In extends ExamAccessState, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ParticipantExamCopyWith<$R, ParticipantExam, ParticipantExam>? get exam;
  $R call({ExamAccessStatus? status, ParticipantExam? exam, String? errorCode});
  ExamAccessStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ExamAccessStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ExamAccessState, $Out>
    implements ExamAccessStateCopyWith<$R, ExamAccessState, $Out> {
  _ExamAccessStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ExamAccessState> $mapper =
      ExamAccessStateMapper.ensureInitialized();
  @override
  ParticipantExamCopyWith<$R, ParticipantExam, ParticipantExam>? get exam =>
      $value.exam?.copyWith.$chain((v) => call(exam: v));
  @override
  $R call({
    ExamAccessStatus? status,
    Object? exam = $none,
    Object? errorCode = $none,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (exam != $none) #exam: exam,
      if (errorCode != $none) #errorCode: errorCode,
    }),
  );
  @override
  ExamAccessState $make(CopyWithData data) => ExamAccessState(
    status: data.get(#status, or: $value.status),
    exam: data.get(#exam, or: $value.exam),
    errorCode: data.get(#errorCode, or: $value.errorCode),
  );

  @override
  ExamAccessStateCopyWith<$R2, ExamAccessState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ExamAccessStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

