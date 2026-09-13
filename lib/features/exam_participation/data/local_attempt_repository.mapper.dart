// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'local_attempt_repository.dart';

class LocalAttemptStatusMapper extends EnumMapper<LocalAttemptStatus> {
  LocalAttemptStatusMapper._();

  static LocalAttemptStatusMapper? _instance;
  static LocalAttemptStatusMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = LocalAttemptStatusMapper._());
    }
    return _instance!;
  }

  static LocalAttemptStatus fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  LocalAttemptStatus decode(dynamic value) {
    switch (value) {
      case r'inProgress':
        return LocalAttemptStatus.inProgress;
      case r'submitted':
        return LocalAttemptStatus.submitted;
      case r'timedOut':
        return LocalAttemptStatus.timedOut;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(LocalAttemptStatus self) {
    switch (self) {
      case LocalAttemptStatus.inProgress:
        return r'inProgress';
      case LocalAttemptStatus.submitted:
        return r'submitted';
      case LocalAttemptStatus.timedOut:
        return r'timedOut';
    }
  }
}

extension LocalAttemptStatusMapperExtension on LocalAttemptStatus {
  String toValue() {
    LocalAttemptStatusMapper.ensureInitialized();
    return MapperContainer.globals.toValue<LocalAttemptStatus>(this) as String;
  }
}

class LocalAttemptRecordMapper extends ClassMapperBase<LocalAttemptRecord> {
  LocalAttemptRecordMapper._();

  static LocalAttemptRecordMapper? _instance;
  static LocalAttemptRecordMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = LocalAttemptRecordMapper._());
      LocalAttemptStatusMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'LocalAttemptRecord';

  static String _$id(LocalAttemptRecord v) => v.id;
  static const Field<LocalAttemptRecord, String> _f$id = Field('id', _$id);
  static String _$ownerId(LocalAttemptRecord v) => v.ownerId;
  static const Field<LocalAttemptRecord, String> _f$ownerId = Field(
    'ownerId',
    _$ownerId,
  );
  static String _$examId(LocalAttemptRecord v) => v.examId;
  static const Field<LocalAttemptRecord, String> _f$examId = Field(
    'examId',
    _$examId,
  );
  static DateTime _$deadlineAt(LocalAttemptRecord v) => v.deadlineAt;
  static const Field<LocalAttemptRecord, DateTime> _f$deadlineAt = Field(
    'deadlineAt',
    _$deadlineAt,
  );
  static LocalAttemptStatus _$status(LocalAttemptRecord v) => v.status;
  static const Field<LocalAttemptRecord, LocalAttemptStatus> _f$status = Field(
    'status',
    _$status,
  );
  static int _$revision(LocalAttemptRecord v) => v.revision;
  static const Field<LocalAttemptRecord, int> _f$revision = Field(
    'revision',
    _$revision,
    opt: true,
    def: 0,
  );
  static Map<String, int> _$answers(LocalAttemptRecord v) => v.answers;
  static const Field<LocalAttemptRecord, Map<String, int>> _f$answers = Field(
    'answers',
    _$answers,
    opt: true,
    def: const {},
  );

  @override
  final MappableFields<LocalAttemptRecord> fields = const {
    #id: _f$id,
    #ownerId: _f$ownerId,
    #examId: _f$examId,
    #deadlineAt: _f$deadlineAt,
    #status: _f$status,
    #revision: _f$revision,
    #answers: _f$answers,
  };

  static LocalAttemptRecord _instantiate(DecodingData data) {
    return LocalAttemptRecord(
      id: data.dec(_f$id),
      ownerId: data.dec(_f$ownerId),
      examId: data.dec(_f$examId),
      deadlineAt: data.dec(_f$deadlineAt),
      status: data.dec(_f$status),
      revision: data.dec(_f$revision),
      answers: data.dec(_f$answers),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static LocalAttemptRecord fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LocalAttemptRecord>(map);
  }

  static LocalAttemptRecord fromJson(String json) {
    return ensureInitialized().decodeJson<LocalAttemptRecord>(json);
  }
}

mixin LocalAttemptRecordMappable {
  String toJson() {
    return LocalAttemptRecordMapper.ensureInitialized()
        .encodeJson<LocalAttemptRecord>(this as LocalAttemptRecord);
  }

  Map<String, dynamic> toMap() {
    return LocalAttemptRecordMapper.ensureInitialized()
        .encodeMap<LocalAttemptRecord>(this as LocalAttemptRecord);
  }

  LocalAttemptRecordCopyWith<
    LocalAttemptRecord,
    LocalAttemptRecord,
    LocalAttemptRecord
  >
  get copyWith =>
      _LocalAttemptRecordCopyWithImpl<LocalAttemptRecord, LocalAttemptRecord>(
        this as LocalAttemptRecord,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return LocalAttemptRecordMapper.ensureInitialized().stringifyValue(
      this as LocalAttemptRecord,
    );
  }

  @override
  bool operator ==(Object other) {
    return LocalAttemptRecordMapper.ensureInitialized().equalsValue(
      this as LocalAttemptRecord,
      other,
    );
  }

  @override
  int get hashCode {
    return LocalAttemptRecordMapper.ensureInitialized().hashValue(
      this as LocalAttemptRecord,
    );
  }
}

extension LocalAttemptRecordValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LocalAttemptRecord, $Out> {
  LocalAttemptRecordCopyWith<$R, LocalAttemptRecord, $Out>
  get $asLocalAttemptRecord => $base.as(
    (v, t, t2) => _LocalAttemptRecordCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class LocalAttemptRecordCopyWith<
  $R,
  $In extends LocalAttemptRecord,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  MapCopyWith<$R, String, int, ObjectCopyWith<$R, int, int>> get answers;
  $R call({
    String? id,
    String? ownerId,
    String? examId,
    DateTime? deadlineAt,
    LocalAttemptStatus? status,
    int? revision,
    Map<String, int>? answers,
  });
  LocalAttemptRecordCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _LocalAttemptRecordCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LocalAttemptRecord, $Out>
    implements LocalAttemptRecordCopyWith<$R, LocalAttemptRecord, $Out> {
  _LocalAttemptRecordCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LocalAttemptRecord> $mapper =
      LocalAttemptRecordMapper.ensureInitialized();
  @override
  MapCopyWith<$R, String, int, ObjectCopyWith<$R, int, int>> get answers =>
      MapCopyWith(
        $value.answers,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(answers: v),
      );
  @override
  $R call({
    String? id,
    String? ownerId,
    String? examId,
    DateTime? deadlineAt,
    LocalAttemptStatus? status,
    int? revision,
    Map<String, int>? answers,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (ownerId != null) #ownerId: ownerId,
      if (examId != null) #examId: examId,
      if (deadlineAt != null) #deadlineAt: deadlineAt,
      if (status != null) #status: status,
      if (revision != null) #revision: revision,
      if (answers != null) #answers: answers,
    }),
  );
  @override
  LocalAttemptRecord $make(CopyWithData data) => LocalAttemptRecord(
    id: data.get(#id, or: $value.id),
    ownerId: data.get(#ownerId, or: $value.ownerId),
    examId: data.get(#examId, or: $value.examId),
    deadlineAt: data.get(#deadlineAt, or: $value.deadlineAt),
    status: data.get(#status, or: $value.status),
    revision: data.get(#revision, or: $value.revision),
    answers: data.get(#answers, or: $value.answers),
  );

  @override
  LocalAttemptRecordCopyWith<$R2, LocalAttemptRecord, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _LocalAttemptRecordCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class LocalAttemptRecordsMapper extends ClassMapperBase<LocalAttemptRecords> {
  LocalAttemptRecordsMapper._();

  static LocalAttemptRecordsMapper? _instance;
  static LocalAttemptRecordsMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = LocalAttemptRecordsMapper._());
      LocalAttemptRecordMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'LocalAttemptRecords';

  static List<LocalAttemptRecord> _$records(LocalAttemptRecords v) => v.records;
  static const Field<LocalAttemptRecords, List<LocalAttemptRecord>> _f$records =
      Field('records', _$records, opt: true, def: const []);

  @override
  final MappableFields<LocalAttemptRecords> fields = const {
    #records: _f$records,
  };

  static LocalAttemptRecords _instantiate(DecodingData data) {
    return LocalAttemptRecords(records: data.dec(_f$records));
  }

  @override
  final Function instantiate = _instantiate;

  static LocalAttemptRecords fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LocalAttemptRecords>(map);
  }

  static LocalAttemptRecords fromJson(String json) {
    return ensureInitialized().decodeJson<LocalAttemptRecords>(json);
  }
}

mixin LocalAttemptRecordsMappable {
  String toJson() {
    return LocalAttemptRecordsMapper.ensureInitialized()
        .encodeJson<LocalAttemptRecords>(this as LocalAttemptRecords);
  }

  Map<String, dynamic> toMap() {
    return LocalAttemptRecordsMapper.ensureInitialized()
        .encodeMap<LocalAttemptRecords>(this as LocalAttemptRecords);
  }

  LocalAttemptRecordsCopyWith<
    LocalAttemptRecords,
    LocalAttemptRecords,
    LocalAttemptRecords
  >
  get copyWith =>
      _LocalAttemptRecordsCopyWithImpl<
        LocalAttemptRecords,
        LocalAttemptRecords
      >(this as LocalAttemptRecords, $identity, $identity);
  @override
  String toString() {
    return LocalAttemptRecordsMapper.ensureInitialized().stringifyValue(
      this as LocalAttemptRecords,
    );
  }

  @override
  bool operator ==(Object other) {
    return LocalAttemptRecordsMapper.ensureInitialized().equalsValue(
      this as LocalAttemptRecords,
      other,
    );
  }

  @override
  int get hashCode {
    return LocalAttemptRecordsMapper.ensureInitialized().hashValue(
      this as LocalAttemptRecords,
    );
  }
}

extension LocalAttemptRecordsValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LocalAttemptRecords, $Out> {
  LocalAttemptRecordsCopyWith<$R, LocalAttemptRecords, $Out>
  get $asLocalAttemptRecords => $base.as(
    (v, t, t2) => _LocalAttemptRecordsCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class LocalAttemptRecordsCopyWith<
  $R,
  $In extends LocalAttemptRecords,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    LocalAttemptRecord,
    LocalAttemptRecordCopyWith<$R, LocalAttemptRecord, LocalAttemptRecord>
  >
  get records;
  $R call({List<LocalAttemptRecord>? records});
  LocalAttemptRecordsCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _LocalAttemptRecordsCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LocalAttemptRecords, $Out>
    implements LocalAttemptRecordsCopyWith<$R, LocalAttemptRecords, $Out> {
  _LocalAttemptRecordsCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LocalAttemptRecords> $mapper =
      LocalAttemptRecordsMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    LocalAttemptRecord,
    LocalAttemptRecordCopyWith<$R, LocalAttemptRecord, LocalAttemptRecord>
  >
  get records => ListCopyWith(
    $value.records,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(records: v),
  );
  @override
  $R call({List<LocalAttemptRecord>? records}) =>
      $apply(FieldCopyWithData({if (records != null) #records: records}));
  @override
  LocalAttemptRecords $make(CopyWithData data) =>
      LocalAttemptRecords(records: data.get(#records, or: $value.records));

  @override
  LocalAttemptRecordsCopyWith<$R2, LocalAttemptRecords, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _LocalAttemptRecordsCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

