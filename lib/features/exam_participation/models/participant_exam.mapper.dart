// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'participant_exam.dart';

class ParticipantExamMapper extends ClassMapperBase<ParticipantExam> {
  ParticipantExamMapper._();

  static ParticipantExamMapper? _instance;
  static ParticipantExamMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ParticipantExamMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'ParticipantExam';

  static String _$id(ParticipantExam v) => v.id;
  static const Field<ParticipantExam, String> _f$id = Field('id', _$id);
  static String _$code(ParticipantExam v) => v.code;
  static const Field<ParticipantExam, String> _f$code = Field('code', _$code);
  static String _$title(ParticipantExam v) => v.title;
  static const Field<ParticipantExam, String> _f$title = Field(
    'title',
    _$title,
  );
  static int _$questionCount(ParticipantExam v) => v.questionCount;
  static const Field<ParticipantExam, int> _f$questionCount = Field(
    'questionCount',
    _$questionCount,
  );
  static int _$durationSeconds(ParticipantExam v) => v.durationSeconds;
  static const Field<ParticipantExam, int> _f$durationSeconds = Field(
    'durationSeconds',
    _$durationSeconds,
  );
  static String? _$examOwnerId(ParticipantExam v) => v.examOwnerId;
  static const Field<ParticipantExam, String> _f$examOwnerId = Field(
    'examOwnerId',
    _$examOwnerId,
    opt: true,
  );
  static String? _$bookletFileId(ParticipantExam v) => v.bookletFileId;
  static const Field<ParticipantExam, String> _f$bookletFileId = Field(
    'bookletFileId',
    _$bookletFileId,
    opt: true,
  );
  static bool _$isDescriptive(ParticipantExam v) => v.isDescriptive;
  static const Field<ParticipantExam, bool> _f$isDescriptive = Field(
    'isDescriptive',
    _$isDescriptive,
    opt: true,
    def: false,
  );
  static bool _$practiceEnabled(ParticipantExam v) => v.practiceEnabled;
  static const Field<ParticipantExam, bool> _f$practiceEnabled = Field(
    'practiceEnabled',
    _$practiceEnabled,
    opt: true,
    def: false,
  );
  static int _$practiceAttemptLimit(ParticipantExam v) =>
      v.practiceAttemptLimit;
  static const Field<ParticipantExam, int> _f$practiceAttemptLimit = Field(
    'practiceAttemptLimit',
    _$practiceAttemptLimit,
    opt: true,
    def: 0,
  );

  @override
  final MappableFields<ParticipantExam> fields = const {
    #id: _f$id,
    #code: _f$code,
    #title: _f$title,
    #questionCount: _f$questionCount,
    #durationSeconds: _f$durationSeconds,
    #examOwnerId: _f$examOwnerId,
    #bookletFileId: _f$bookletFileId,
    #isDescriptive: _f$isDescriptive,
    #practiceEnabled: _f$practiceEnabled,
    #practiceAttemptLimit: _f$practiceAttemptLimit,
  };

  static ParticipantExam _instantiate(DecodingData data) {
    return ParticipantExam(
      id: data.dec(_f$id),
      code: data.dec(_f$code),
      title: data.dec(_f$title),
      questionCount: data.dec(_f$questionCount),
      durationSeconds: data.dec(_f$durationSeconds),
      examOwnerId: data.dec(_f$examOwnerId),
      bookletFileId: data.dec(_f$bookletFileId),
      isDescriptive: data.dec(_f$isDescriptive),
      practiceEnabled: data.dec(_f$practiceEnabled),
      practiceAttemptLimit: data.dec(_f$practiceAttemptLimit),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ParticipantExam fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ParticipantExam>(map);
  }

  static ParticipantExam fromJson(String json) {
    return ensureInitialized().decodeJson<ParticipantExam>(json);
  }
}

mixin ParticipantExamMappable {
  String toJson() {
    return ParticipantExamMapper.ensureInitialized()
        .encodeJson<ParticipantExam>(this as ParticipantExam);
  }

  Map<String, dynamic> toMap() {
    return ParticipantExamMapper.ensureInitialized().encodeMap<ParticipantExam>(
      this as ParticipantExam,
    );
  }

  ParticipantExamCopyWith<ParticipantExam, ParticipantExam, ParticipantExam>
  get copyWith =>
      _ParticipantExamCopyWithImpl<ParticipantExam, ParticipantExam>(
        this as ParticipantExam,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ParticipantExamMapper.ensureInitialized().stringifyValue(
      this as ParticipantExam,
    );
  }

  @override
  bool operator ==(Object other) {
    return ParticipantExamMapper.ensureInitialized().equalsValue(
      this as ParticipantExam,
      other,
    );
  }

  @override
  int get hashCode {
    return ParticipantExamMapper.ensureInitialized().hashValue(
      this as ParticipantExam,
    );
  }
}

extension ParticipantExamValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ParticipantExam, $Out> {
  ParticipantExamCopyWith<$R, ParticipantExam, $Out> get $asParticipantExam =>
      $base.as((v, t, t2) => _ParticipantExamCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ParticipantExamCopyWith<$R, $In extends ParticipantExam, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? id,
    String? code,
    String? title,
    int? questionCount,
    int? durationSeconds,
    String? examOwnerId,
    String? bookletFileId,
    bool? isDescriptive,
    bool? practiceEnabled,
    int? practiceAttemptLimit,
  });
  ParticipantExamCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ParticipantExamCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ParticipantExam, $Out>
    implements ParticipantExamCopyWith<$R, ParticipantExam, $Out> {
  _ParticipantExamCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ParticipantExam> $mapper =
      ParticipantExamMapper.ensureInitialized();
  @override
  $R call({
    String? id,
    String? code,
    String? title,
    int? questionCount,
    int? durationSeconds,
    Object? examOwnerId = $none,
    Object? bookletFileId = $none,
    bool? isDescriptive,
    bool? practiceEnabled,
    int? practiceAttemptLimit,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (code != null) #code: code,
      if (title != null) #title: title,
      if (questionCount != null) #questionCount: questionCount,
      if (durationSeconds != null) #durationSeconds: durationSeconds,
      if (examOwnerId != $none) #examOwnerId: examOwnerId,
      if (bookletFileId != $none) #bookletFileId: bookletFileId,
      if (isDescriptive != null) #isDescriptive: isDescriptive,
      if (practiceEnabled != null) #practiceEnabled: practiceEnabled,
      if (practiceAttemptLimit != null)
        #practiceAttemptLimit: practiceAttemptLimit,
    }),
  );
  @override
  ParticipantExam $make(CopyWithData data) => ParticipantExam(
    id: data.get(#id, or: $value.id),
    code: data.get(#code, or: $value.code),
    title: data.get(#title, or: $value.title),
    questionCount: data.get(#questionCount, or: $value.questionCount),
    durationSeconds: data.get(#durationSeconds, or: $value.durationSeconds),
    examOwnerId: data.get(#examOwnerId, or: $value.examOwnerId),
    bookletFileId: data.get(#bookletFileId, or: $value.bookletFileId),
    isDescriptive: data.get(#isDescriptive, or: $value.isDescriptive),
    practiceEnabled: data.get(#practiceEnabled, or: $value.practiceEnabled),
    practiceAttemptLimit: data.get(
      #practiceAttemptLimit,
      or: $value.practiceAttemptLimit,
    ),
  );

  @override
  ParticipantExamCopyWith<$R2, ParticipantExam, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ParticipantExamCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

