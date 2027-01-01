// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'results_cubit.dart';

class ResultsStateMapper extends ClassMapperBase<ResultsState> {
  ResultsStateMapper._();

  static ResultsStateMapper? _instance;
  static ResultsStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ResultsStateMapper._());
      OrganizerExamResultsMapper.ensureInitialized();
      StudentExamResultMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ResultsState';

  static ResultsStatus _$status(ResultsState v) => v.status;
  static const Field<ResultsState, ResultsStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: ResultsStatus.initial,
  );
  static ResultsView _$view(ResultsState v) => v.view;
  static const Field<ResultsState, ResultsView> _f$view = Field(
    'view',
    _$view,
    opt: true,
    def: ResultsView.student,
  );
  static OrganizerExamResults? _$organizerResults(ResultsState v) =>
      v.organizerResults;
  static const Field<ResultsState, OrganizerExamResults> _f$organizerResults =
      Field('organizerResults', _$organizerResults, opt: true);
  static StudentExamResult? _$studentResult(ResultsState v) => v.studentResult;
  static const Field<ResultsState, StudentExamResult> _f$studentResult = Field(
    'studentResult',
    _$studentResult,
    opt: true,
  );
  static String? _$errorCode(ResultsState v) => v.errorCode;
  static const Field<ResultsState, String> _f$errorCode = Field(
    'errorCode',
    _$errorCode,
    opt: true,
  );
  static bool _$isReleasing(ResultsState v) => v.isReleasing;
  static const Field<ResultsState, bool> _f$isReleasing = Field(
    'isReleasing',
    _$isReleasing,
    opt: true,
    def: false,
  );
  static ExportStatus _$exportStatus(ResultsState v) => v.exportStatus;
  static const Field<ResultsState, ExportStatus> _f$exportStatus = Field(
    'exportStatus',
    _$exportStatus,
    opt: true,
    def: ExportStatus.idle,
  );
  static String? _$exportFormat(ResultsState v) => v.exportFormat;
  static const Field<ResultsState, String> _f$exportFormat = Field(
    'exportFormat',
    _$exportFormat,
    opt: true,
  );
  static bool _$busy(ResultsState v) => v.busy;
  static const Field<ResultsState, bool> _f$busy = Field(
    'busy',
    _$busy,
    mode: FieldMode.member,
  );

  @override
  final MappableFields<ResultsState> fields = const {
    #status: _f$status,
    #view: _f$view,
    #organizerResults: _f$organizerResults,
    #studentResult: _f$studentResult,
    #errorCode: _f$errorCode,
    #isReleasing: _f$isReleasing,
    #exportStatus: _f$exportStatus,
    #exportFormat: _f$exportFormat,
    #busy: _f$busy,
  };

  static ResultsState _instantiate(DecodingData data) {
    return ResultsState(
      status: data.dec(_f$status),
      view: data.dec(_f$view),
      organizerResults: data.dec(_f$organizerResults),
      studentResult: data.dec(_f$studentResult),
      errorCode: data.dec(_f$errorCode),
      isReleasing: data.dec(_f$isReleasing),
      exportStatus: data.dec(_f$exportStatus),
      exportFormat: data.dec(_f$exportFormat),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ResultsState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ResultsState>(map);
  }

  static ResultsState fromJson(String json) {
    return ensureInitialized().decodeJson<ResultsState>(json);
  }
}

mixin ResultsStateMappable {
  String toJson() {
    return ResultsStateMapper.ensureInitialized().encodeJson<ResultsState>(
      this as ResultsState,
    );
  }

  Map<String, dynamic> toMap() {
    return ResultsStateMapper.ensureInitialized().encodeMap<ResultsState>(
      this as ResultsState,
    );
  }

  ResultsStateCopyWith<ResultsState, ResultsState, ResultsState> get copyWith =>
      _ResultsStateCopyWithImpl<ResultsState, ResultsState>(
        this as ResultsState,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ResultsStateMapper.ensureInitialized().stringifyValue(
      this as ResultsState,
    );
  }

  @override
  bool operator ==(Object other) {
    return ResultsStateMapper.ensureInitialized().equalsValue(
      this as ResultsState,
      other,
    );
  }

  @override
  int get hashCode {
    return ResultsStateMapper.ensureInitialized().hashValue(
      this as ResultsState,
    );
  }
}

extension ResultsStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ResultsState, $Out> {
  ResultsStateCopyWith<$R, ResultsState, $Out> get $asResultsState =>
      $base.as((v, t, t2) => _ResultsStateCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ResultsStateCopyWith<$R, $In extends ResultsState, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  OrganizerExamResultsCopyWith<$R, OrganizerExamResults, OrganizerExamResults>?
  get organizerResults;
  StudentExamResultCopyWith<$R, StudentExamResult, StudentExamResult>?
  get studentResult;
  $R call({
    ResultsStatus? status,
    ResultsView? view,
    OrganizerExamResults? organizerResults,
    StudentExamResult? studentResult,
    String? errorCode,
    bool? isReleasing,
    ExportStatus? exportStatus,
    String? exportFormat,
  });
  ResultsStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ResultsStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ResultsState, $Out>
    implements ResultsStateCopyWith<$R, ResultsState, $Out> {
  _ResultsStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ResultsState> $mapper =
      ResultsStateMapper.ensureInitialized();
  @override
  OrganizerExamResultsCopyWith<$R, OrganizerExamResults, OrganizerExamResults>?
  get organizerResults => $value.organizerResults?.copyWith.$chain(
    (v) => call(organizerResults: v),
  );
  @override
  StudentExamResultCopyWith<$R, StudentExamResult, StudentExamResult>?
  get studentResult =>
      $value.studentResult?.copyWith.$chain((v) => call(studentResult: v));
  @override
  $R call({
    ResultsStatus? status,
    ResultsView? view,
    Object? organizerResults = $none,
    Object? studentResult = $none,
    Object? errorCode = $none,
    bool? isReleasing,
    ExportStatus? exportStatus,
    Object? exportFormat = $none,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (view != null) #view: view,
      if (organizerResults != $none) #organizerResults: organizerResults,
      if (studentResult != $none) #studentResult: studentResult,
      if (errorCode != $none) #errorCode: errorCode,
      if (isReleasing != null) #isReleasing: isReleasing,
      if (exportStatus != null) #exportStatus: exportStatus,
      if (exportFormat != $none) #exportFormat: exportFormat,
    }),
  );
  @override
  ResultsState $make(CopyWithData data) => ResultsState(
    status: data.get(#status, or: $value.status),
    view: data.get(#view, or: $value.view),
    organizerResults: data.get(#organizerResults, or: $value.organizerResults),
    studentResult: data.get(#studentResult, or: $value.studentResult),
    errorCode: data.get(#errorCode, or: $value.errorCode),
    isReleasing: data.get(#isReleasing, or: $value.isReleasing),
    exportStatus: data.get(#exportStatus, or: $value.exportStatus),
    exportFormat: data.get(#exportFormat, or: $value.exportFormat),
  );

  @override
  ResultsStateCopyWith<$R2, ResultsState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ResultsStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
