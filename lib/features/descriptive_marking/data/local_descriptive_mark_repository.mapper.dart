// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'local_descriptive_mark_repository.dart';

class LocalDescriptiveMarkMapper extends ClassMapperBase<LocalDescriptiveMark> {
  LocalDescriptiveMarkMapper._();

  static LocalDescriptiveMarkMapper? _instance;
  static LocalDescriptiveMarkMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = LocalDescriptiveMarkMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'LocalDescriptiveMark';

  static String _$examId(LocalDescriptiveMark v) => v.examId;
  static const Field<LocalDescriptiveMark, String> _f$examId = Field(
    'examId',
    _$examId,
  );
  static String _$organizerId(LocalDescriptiveMark v) => v.organizerId;
  static const Field<LocalDescriptiveMark, String> _f$organizerId = Field(
    'organizerId',
    _$organizerId,
  );
  static String _$participantId(LocalDescriptiveMark v) => v.participantId;
  static const Field<LocalDescriptiveMark, String> _f$participantId = Field(
    'participantId',
    _$participantId,
  );
  static double _$score(LocalDescriptiveMark v) => v.score;
  static const Field<LocalDescriptiveMark, double> _f$score = Field(
    'score',
    _$score,
  );
  static String _$feedback(LocalDescriptiveMark v) => v.feedback;
  static const Field<LocalDescriptiveMark, String> _f$feedback = Field(
    'feedback',
    _$feedback,
  );
  static bool _$released(LocalDescriptiveMark v) => v.released;
  static const Field<LocalDescriptiveMark, bool> _f$released = Field(
    'released',
    _$released,
  );

  @override
  final MappableFields<LocalDescriptiveMark> fields = const {
    #examId: _f$examId,
    #organizerId: _f$organizerId,
    #participantId: _f$participantId,
    #score: _f$score,
    #feedback: _f$feedback,
    #released: _f$released,
  };

  static LocalDescriptiveMark _instantiate(DecodingData data) {
    return LocalDescriptiveMark(
      examId: data.dec(_f$examId),
      organizerId: data.dec(_f$organizerId),
      participantId: data.dec(_f$participantId),
      score: data.dec(_f$score),
      feedback: data.dec(_f$feedback),
      released: data.dec(_f$released),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static LocalDescriptiveMark fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LocalDescriptiveMark>(map);
  }

  static LocalDescriptiveMark fromJson(String json) {
    return ensureInitialized().decodeJson<LocalDescriptiveMark>(json);
  }
}

mixin LocalDescriptiveMarkMappable {
  String toJson() {
    return LocalDescriptiveMarkMapper.ensureInitialized()
        .encodeJson<LocalDescriptiveMark>(this as LocalDescriptiveMark);
  }

  Map<String, dynamic> toMap() {
    return LocalDescriptiveMarkMapper.ensureInitialized()
        .encodeMap<LocalDescriptiveMark>(this as LocalDescriptiveMark);
  }

  LocalDescriptiveMarkCopyWith<
    LocalDescriptiveMark,
    LocalDescriptiveMark,
    LocalDescriptiveMark
  >
  get copyWith =>
      _LocalDescriptiveMarkCopyWithImpl<
        LocalDescriptiveMark,
        LocalDescriptiveMark
      >(this as LocalDescriptiveMark, $identity, $identity);
  @override
  String toString() {
    return LocalDescriptiveMarkMapper.ensureInitialized().stringifyValue(
      this as LocalDescriptiveMark,
    );
  }

  @override
  bool operator ==(Object other) {
    return LocalDescriptiveMarkMapper.ensureInitialized().equalsValue(
      this as LocalDescriptiveMark,
      other,
    );
  }

  @override
  int get hashCode {
    return LocalDescriptiveMarkMapper.ensureInitialized().hashValue(
      this as LocalDescriptiveMark,
    );
  }
}

extension LocalDescriptiveMarkValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LocalDescriptiveMark, $Out> {
  LocalDescriptiveMarkCopyWith<$R, LocalDescriptiveMark, $Out>
  get $asLocalDescriptiveMark => $base.as(
    (v, t, t2) => _LocalDescriptiveMarkCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class LocalDescriptiveMarkCopyWith<
  $R,
  $In extends LocalDescriptiveMark,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? examId,
    String? organizerId,
    String? participantId,
    double? score,
    String? feedback,
    bool? released,
  });
  LocalDescriptiveMarkCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _LocalDescriptiveMarkCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LocalDescriptiveMark, $Out>
    implements LocalDescriptiveMarkCopyWith<$R, LocalDescriptiveMark, $Out> {
  _LocalDescriptiveMarkCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LocalDescriptiveMark> $mapper =
      LocalDescriptiveMarkMapper.ensureInitialized();
  @override
  $R call({
    String? examId,
    String? organizerId,
    String? participantId,
    double? score,
    String? feedback,
    bool? released,
  }) => $apply(
    FieldCopyWithData({
      if (examId != null) #examId: examId,
      if (organizerId != null) #organizerId: organizerId,
      if (participantId != null) #participantId: participantId,
      if (score != null) #score: score,
      if (feedback != null) #feedback: feedback,
      if (released != null) #released: released,
    }),
  );
  @override
  LocalDescriptiveMark $make(CopyWithData data) => LocalDescriptiveMark(
    examId: data.get(#examId, or: $value.examId),
    organizerId: data.get(#organizerId, or: $value.organizerId),
    participantId: data.get(#participantId, or: $value.participantId),
    score: data.get(#score, or: $value.score),
    feedback: data.get(#feedback, or: $value.feedback),
    released: data.get(#released, or: $value.released),
  );

  @override
  LocalDescriptiveMarkCopyWith<$R2, LocalDescriptiveMark, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _LocalDescriptiveMarkCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class LocalDescriptiveMarksMapper
    extends ClassMapperBase<LocalDescriptiveMarks> {
  LocalDescriptiveMarksMapper._();

  static LocalDescriptiveMarksMapper? _instance;
  static LocalDescriptiveMarksMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = LocalDescriptiveMarksMapper._());
      LocalDescriptiveMarkMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'LocalDescriptiveMarks';

  static List<LocalDescriptiveMark> _$marks(LocalDescriptiveMarks v) => v.marks;
  static const Field<LocalDescriptiveMarks, List<LocalDescriptiveMark>>
  _f$marks = Field('marks', _$marks, opt: true, def: const []);

  @override
  final MappableFields<LocalDescriptiveMarks> fields = const {#marks: _f$marks};

  static LocalDescriptiveMarks _instantiate(DecodingData data) {
    return LocalDescriptiveMarks(marks: data.dec(_f$marks));
  }

  @override
  final Function instantiate = _instantiate;

  static LocalDescriptiveMarks fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LocalDescriptiveMarks>(map);
  }

  static LocalDescriptiveMarks fromJson(String json) {
    return ensureInitialized().decodeJson<LocalDescriptiveMarks>(json);
  }
}

mixin LocalDescriptiveMarksMappable {
  String toJson() {
    return LocalDescriptiveMarksMapper.ensureInitialized()
        .encodeJson<LocalDescriptiveMarks>(this as LocalDescriptiveMarks);
  }

  Map<String, dynamic> toMap() {
    return LocalDescriptiveMarksMapper.ensureInitialized()
        .encodeMap<LocalDescriptiveMarks>(this as LocalDescriptiveMarks);
  }

  LocalDescriptiveMarksCopyWith<
    LocalDescriptiveMarks,
    LocalDescriptiveMarks,
    LocalDescriptiveMarks
  >
  get copyWith =>
      _LocalDescriptiveMarksCopyWithImpl<
        LocalDescriptiveMarks,
        LocalDescriptiveMarks
      >(this as LocalDescriptiveMarks, $identity, $identity);
  @override
  String toString() {
    return LocalDescriptiveMarksMapper.ensureInitialized().stringifyValue(
      this as LocalDescriptiveMarks,
    );
  }

  @override
  bool operator ==(Object other) {
    return LocalDescriptiveMarksMapper.ensureInitialized().equalsValue(
      this as LocalDescriptiveMarks,
      other,
    );
  }

  @override
  int get hashCode {
    return LocalDescriptiveMarksMapper.ensureInitialized().hashValue(
      this as LocalDescriptiveMarks,
    );
  }
}

extension LocalDescriptiveMarksValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LocalDescriptiveMarks, $Out> {
  LocalDescriptiveMarksCopyWith<$R, LocalDescriptiveMarks, $Out>
  get $asLocalDescriptiveMarks => $base.as(
    (v, t, t2) => _LocalDescriptiveMarksCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class LocalDescriptiveMarksCopyWith<
  $R,
  $In extends LocalDescriptiveMarks,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    LocalDescriptiveMark,
    LocalDescriptiveMarkCopyWith<$R, LocalDescriptiveMark, LocalDescriptiveMark>
  >
  get marks;
  $R call({List<LocalDescriptiveMark>? marks});
  LocalDescriptiveMarksCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _LocalDescriptiveMarksCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LocalDescriptiveMarks, $Out>
    implements LocalDescriptiveMarksCopyWith<$R, LocalDescriptiveMarks, $Out> {
  _LocalDescriptiveMarksCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LocalDescriptiveMarks> $mapper =
      LocalDescriptiveMarksMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    LocalDescriptiveMark,
    LocalDescriptiveMarkCopyWith<$R, LocalDescriptiveMark, LocalDescriptiveMark>
  >
  get marks => ListCopyWith(
    $value.marks,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(marks: v),
  );
  @override
  $R call({List<LocalDescriptiveMark>? marks}) =>
      $apply(FieldCopyWithData({if (marks != null) #marks: marks}));
  @override
  LocalDescriptiveMarks $make(CopyWithData data) =>
      LocalDescriptiveMarks(marks: data.get(#marks, or: $value.marks));

  @override
  LocalDescriptiveMarksCopyWith<$R2, LocalDescriptiveMarks, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _LocalDescriptiveMarksCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

