// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'dashboard_cubit.dart';

class DashboardStateMapper extends ClassMapperBase<DashboardState> {
  DashboardStateMapper._();

  static DashboardStateMapper? _instance;
  static DashboardStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DashboardStateMapper._());
      DashboardSummaryMapper.ensureInitialized();
      DashboardExamMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'DashboardState';

  static DashboardStatus _$status(DashboardState v) => v.status;
  static const Field<DashboardState, DashboardStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: DashboardStatus.initial,
  );
  static DashboardSummary? _$summary(DashboardState v) => v.summary;
  static const Field<DashboardState, DashboardSummary> _f$summary = Field(
    'summary',
    _$summary,
    opt: true,
  );
  static String? _$pendingExamId(DashboardState v) => v.pendingExamId;
  static const Field<DashboardState, String> _f$pendingExamId = Field(
    'pendingExamId',
    _$pendingExamId,
    opt: true,
  );
  static List<DashboardExam> _$exams(DashboardState v) => v.exams;
  static const Field<DashboardState, List<DashboardExam>> _f$exams = Field(
    'exams',
    _$exams,
    opt: true,
    def: const [],
  );
  static List<StudentDashboardAttempt> _$studentAttempts(DashboardState v) =>
      v.studentAttempts;
  static const Field<DashboardState, List<StudentDashboardAttempt>>
  _f$studentAttempts = Field(
    'studentAttempts',
    _$studentAttempts,
    opt: true,
    def: const [],
  );
  static String? _$errorMessage(DashboardState v) => v.errorMessage;
  static const Field<DashboardState, String> _f$errorMessage = Field(
    'errorMessage',
    _$errorMessage,
    opt: true,
  );

  @override
  final MappableFields<DashboardState> fields = const {
    #status: _f$status,
    #summary: _f$summary,
    #pendingExamId: _f$pendingExamId,
    #exams: _f$exams,
    #studentAttempts: _f$studentAttempts,
    #errorMessage: _f$errorMessage,
  };

  static DashboardState _instantiate(DecodingData data) {
    return DashboardState(
      status: data.dec(_f$status),
      summary: data.dec(_f$summary),
      pendingExamId: data.dec(_f$pendingExamId),
      exams: data.dec(_f$exams),
      studentAttempts: data.dec(_f$studentAttempts),
      errorMessage: data.dec(_f$errorMessage),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DashboardState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DashboardState>(map);
  }

  static DashboardState fromJson(String json) {
    return ensureInitialized().decodeJson<DashboardState>(json);
  }
}

mixin DashboardStateMappable {
  String toJson() {
    return DashboardStateMapper.ensureInitialized().encodeJson<DashboardState>(
      this as DashboardState,
    );
  }

  Map<String, dynamic> toMap() {
    return DashboardStateMapper.ensureInitialized().encodeMap<DashboardState>(
      this as DashboardState,
    );
  }

  DashboardStateCopyWith<DashboardState, DashboardState, DashboardState>
  get copyWith => _DashboardStateCopyWithImpl<DashboardState, DashboardState>(
    this as DashboardState,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return DashboardStateMapper.ensureInitialized().stringifyValue(
      this as DashboardState,
    );
  }

  @override
  bool operator ==(Object other) {
    return DashboardStateMapper.ensureInitialized().equalsValue(
      this as DashboardState,
      other,
    );
  }

  @override
  int get hashCode {
    return DashboardStateMapper.ensureInitialized().hashValue(
      this as DashboardState,
    );
  }
}

extension DashboardStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DashboardState, $Out> {
  DashboardStateCopyWith<$R, DashboardState, $Out> get $asDashboardState =>
      $base.as((v, t, t2) => _DashboardStateCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DashboardStateCopyWith<$R, $In extends DashboardState, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  DashboardSummaryCopyWith<$R, DashboardSummary, DashboardSummary>? get summary;
  ListCopyWith<
    $R,
    DashboardExam,
    DashboardExamCopyWith<$R, DashboardExam, DashboardExam>
  >
  get exams;
  ListCopyWith<
    $R,
    StudentDashboardAttempt,
    ObjectCopyWith<$R, StudentDashboardAttempt, StudentDashboardAttempt>
  >
  get studentAttempts;
  $R call({
    DashboardStatus? status,
    DashboardSummary? summary,
    String? pendingExamId,
    List<DashboardExam>? exams,
    List<StudentDashboardAttempt>? studentAttempts,
    String? errorMessage,
  });
  DashboardStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _DashboardStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DashboardState, $Out>
    implements DashboardStateCopyWith<$R, DashboardState, $Out> {
  _DashboardStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DashboardState> $mapper =
      DashboardStateMapper.ensureInitialized();
  @override
  DashboardSummaryCopyWith<$R, DashboardSummary, DashboardSummary>?
  get summary => $value.summary?.copyWith.$chain((v) => call(summary: v));
  @override
  ListCopyWith<
    $R,
    DashboardExam,
    DashboardExamCopyWith<$R, DashboardExam, DashboardExam>
  >
  get exams => ListCopyWith(
    $value.exams,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(exams: v),
  );
  @override
  ListCopyWith<
    $R,
    StudentDashboardAttempt,
    ObjectCopyWith<$R, StudentDashboardAttempt, StudentDashboardAttempt>
  >
  get studentAttempts => ListCopyWith(
    $value.studentAttempts,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(studentAttempts: v),
  );
  @override
  $R call({
    DashboardStatus? status,
    Object? summary = $none,
    Object? pendingExamId = $none,
    List<DashboardExam>? exams,
    List<StudentDashboardAttempt>? studentAttempts,
    Object? errorMessage = $none,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (summary != $none) #summary: summary,
      if (pendingExamId != $none) #pendingExamId: pendingExamId,
      if (exams != null) #exams: exams,
      if (studentAttempts != null) #studentAttempts: studentAttempts,
      if (errorMessage != $none) #errorMessage: errorMessage,
    }),
  );
  @override
  DashboardState $make(CopyWithData data) => DashboardState(
    status: data.get(#status, or: $value.status),
    summary: data.get(#summary, or: $value.summary),
    pendingExamId: data.get(#pendingExamId, or: $value.pendingExamId),
    exams: data.get(#exams, or: $value.exams),
    studentAttempts: data.get(#studentAttempts, or: $value.studentAttempts),
    errorMessage: data.get(#errorMessage, or: $value.errorMessage),
  );

  @override
  DashboardStateCopyWith<$R2, DashboardState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DashboardStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
