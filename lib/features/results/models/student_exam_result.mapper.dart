// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'student_exam_result.dart';

class StudentExamResultMapper extends ClassMapperBase<StudentExamResult> {
  StudentExamResultMapper._();

  static StudentExamResultMapper? _instance;
  static StudentExamResultMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = StudentExamResultMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'StudentExamResult';

  static String _$examId(StudentExamResult v) => v.examId;
  static const Field<StudentExamResult, String> _f$examId = Field(
    'examId',
    _$examId,
  );
  static String? _$examTitle(StudentExamResult v) => v.examTitle;
  static const Field<StudentExamResult, String> _f$examTitle = Field(
    'examTitle',
    _$examTitle,
    opt: true,
  );
  static bool _$released(StudentExamResult v) => v.released;
  static const Field<StudentExamResult, bool> _f$released = Field(
    'released',
    _$released,
    mode: FieldMode.member,
  );
  static DateTime? _$finalizedAt(StudentExamResult v) => v.finalizedAt;
  static const Field<StudentExamResult, DateTime> _f$finalizedAt = Field(
    'finalizedAt',
    _$finalizedAt,
    mode: FieldMode.member,
  );
  static ResultEntry? _$result(StudentExamResult v) => v.result;
  static const Field<StudentExamResult, ResultEntry> _f$result = Field(
    'result',
    _$result,
    mode: FieldMode.member,
  );

  @override
  final MappableFields<StudentExamResult> fields = const {
    #examId: _f$examId,
    #examTitle: _f$examTitle,
    #released: _f$released,
    #finalizedAt: _f$finalizedAt,
    #result: _f$result,
  };

  static StudentExamResult _instantiate(DecodingData data) {
    return StudentExamResult.pending(
      examId: data.dec(_f$examId),
      examTitle: data.dec(_f$examTitle),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static StudentExamResult fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<StudentExamResult>(map);
  }

  static StudentExamResult fromJson(String json) {
    return ensureInitialized().decodeJson<StudentExamResult>(json);
  }
}

mixin StudentExamResultMappable {
  String toJson() {
    return StudentExamResultMapper.ensureInitialized()
        .encodeJson<StudentExamResult>(this as StudentExamResult);
  }

  Map<String, dynamic> toMap() {
    return StudentExamResultMapper.ensureInitialized()
        .encodeMap<StudentExamResult>(this as StudentExamResult);
  }

  StudentExamResultCopyWith<
    StudentExamResult,
    StudentExamResult,
    StudentExamResult
  >
  get copyWith =>
      _StudentExamResultCopyWithImpl<StudentExamResult, StudentExamResult>(
        this as StudentExamResult,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return StudentExamResultMapper.ensureInitialized().stringifyValue(
      this as StudentExamResult,
    );
  }

  @override
  bool operator ==(Object other) {
    return StudentExamResultMapper.ensureInitialized().equalsValue(
      this as StudentExamResult,
      other,
    );
  }

  @override
  int get hashCode {
    return StudentExamResultMapper.ensureInitialized().hashValue(
      this as StudentExamResult,
    );
  }
}

extension StudentExamResultValueCopy<$R, $Out>
    on ObjectCopyWith<$R, StudentExamResult, $Out> {
  StudentExamResultCopyWith<$R, StudentExamResult, $Out>
  get $asStudentExamResult => $base.as(
    (v, t, t2) => _StudentExamResultCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class StudentExamResultCopyWith<
  $R,
  $In extends StudentExamResult,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? examId, String? examTitle});
  StudentExamResultCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _StudentExamResultCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, StudentExamResult, $Out>
    implements StudentExamResultCopyWith<$R, StudentExamResult, $Out> {
  _StudentExamResultCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<StudentExamResult> $mapper =
      StudentExamResultMapper.ensureInitialized();
  @override
  $R call({String? examId, Object? examTitle = $none}) => $apply(
    FieldCopyWithData({
      if (examId != null) #examId: examId,
      if (examTitle != $none) #examTitle: examTitle,
    }),
  );
  @override
  StudentExamResult $make(CopyWithData data) => StudentExamResult.pending(
    examId: data.get(#examId, or: $value.examId),
    examTitle: data.get(#examTitle, or: $value.examTitle),
  );

  @override
  StudentExamResultCopyWith<$R2, StudentExamResult, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _StudentExamResultCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

