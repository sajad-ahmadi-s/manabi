// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'local_exam_record.dart';

class LocalExamRecordMapper extends ClassMapperBase<LocalExamRecord> {
  LocalExamRecordMapper._();

  static LocalExamRecordMapper? _instance;
  static LocalExamRecordMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = LocalExamRecordMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'LocalExamRecord';

  static String _$id(LocalExamRecord v) => v.id;
  static const Field<LocalExamRecord, String> _f$id = Field('id', _$id);
  static String _$ownerId(LocalExamRecord v) => v.ownerId;
  static const Field<LocalExamRecord, String> _f$ownerId = Field(
    'ownerId',
    _$ownerId,
  );
  static String _$title(LocalExamRecord v) => v.title;
  static const Field<LocalExamRecord, String> _f$title = Field(
    'title',
    _$title,
  );
  static String _$type(LocalExamRecord v) => v.type;
  static const Field<LocalExamRecord, String> _f$type = Field('type', _$type);
  static int _$questionCount(LocalExamRecord v) => v.questionCount;
  static const Field<LocalExamRecord, int> _f$questionCount = Field(
    'questionCount',
    _$questionCount,
  );
  static int _$durationMinutes(LocalExamRecord v) => v.durationMinutes;
  static const Field<LocalExamRecord, int> _f$durationMinutes = Field(
    'durationMinutes',
    _$durationMinutes,
  );
  static bool _$published(LocalExamRecord v) => v.published;
  static const Field<LocalExamRecord, bool> _f$published = Field(
    'published',
    _$published,
    opt: true,
    def: false,
  );
  static String? _$bookletFileId(LocalExamRecord v) => v.bookletFileId;
  static const Field<LocalExamRecord, String> _f$bookletFileId = Field(
    'bookletFileId',
    _$bookletFileId,
    opt: true,
  );
  static String? _$scheduleLabel(LocalExamRecord v) => v.scheduleLabel;
  static const Field<LocalExamRecord, String> _f$scheduleLabel = Field(
    'scheduleLabel',
    _$scheduleLabel,
    opt: true,
  );
  static DateTime? _$opensAt(LocalExamRecord v) => v.opensAt;
  static const Field<LocalExamRecord, DateTime> _f$opensAt = Field(
    'opensAt',
    _$opensAt,
    opt: true,
  );
  static DateTime? _$closesAt(LocalExamRecord v) => v.closesAt;
  static const Field<LocalExamRecord, DateTime> _f$closesAt = Field(
    'closesAt',
    _$closesAt,
    opt: true,
  );
  static int _$negativeMarkNumerator(LocalExamRecord v) =>
      v.negativeMarkNumerator;
  static const Field<LocalExamRecord, int> _f$negativeMarkNumerator = Field(
    'negativeMarkNumerator',
    _$negativeMarkNumerator,
    opt: true,
    def: 0,
  );
  static int _$negativeMarkDenominator(LocalExamRecord v) =>
      v.negativeMarkDenominator;
  static const Field<LocalExamRecord, int> _f$negativeMarkDenominator = Field(
    'negativeMarkDenominator',
    _$negativeMarkDenominator,
    opt: true,
    def: 1,
  );
  static bool _$practiceEnabled(LocalExamRecord v) => v.practiceEnabled;
  static const Field<LocalExamRecord, bool> _f$practiceEnabled = Field(
    'practiceEnabled',
    _$practiceEnabled,
    opt: true,
    def: false,
  );
  static int _$practiceAttemptLimit(LocalExamRecord v) =>
      v.practiceAttemptLimit;
  static const Field<LocalExamRecord, int> _f$practiceAttemptLimit = Field(
    'practiceAttemptLimit',
    _$practiceAttemptLimit,
    opt: true,
    def: 0,
  );

  @override
  final MappableFields<LocalExamRecord> fields = const {
    #id: _f$id,
    #ownerId: _f$ownerId,
    #title: _f$title,
    #type: _f$type,
    #questionCount: _f$questionCount,
    #durationMinutes: _f$durationMinutes,
    #published: _f$published,
    #bookletFileId: _f$bookletFileId,
    #scheduleLabel: _f$scheduleLabel,
    #opensAt: _f$opensAt,
    #closesAt: _f$closesAt,
    #negativeMarkNumerator: _f$negativeMarkNumerator,
    #negativeMarkDenominator: _f$negativeMarkDenominator,
    #practiceEnabled: _f$practiceEnabled,
    #practiceAttemptLimit: _f$practiceAttemptLimit,
  };

  static LocalExamRecord _instantiate(DecodingData data) {
    return LocalExamRecord(
      id: data.dec(_f$id),
      ownerId: data.dec(_f$ownerId),
      title: data.dec(_f$title),
      type: data.dec(_f$type),
      questionCount: data.dec(_f$questionCount),
      durationMinutes: data.dec(_f$durationMinutes),
      published: data.dec(_f$published),
      bookletFileId: data.dec(_f$bookletFileId),
      scheduleLabel: data.dec(_f$scheduleLabel),
      opensAt: data.dec(_f$opensAt),
      closesAt: data.dec(_f$closesAt),
      negativeMarkNumerator: data.dec(_f$negativeMarkNumerator),
      negativeMarkDenominator: data.dec(_f$negativeMarkDenominator),
      practiceEnabled: data.dec(_f$practiceEnabled),
      practiceAttemptLimit: data.dec(_f$practiceAttemptLimit),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static LocalExamRecord fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LocalExamRecord>(map);
  }

  static LocalExamRecord fromJson(String json) {
    return ensureInitialized().decodeJson<LocalExamRecord>(json);
  }
}

mixin LocalExamRecordMappable {
  String toJson() {
    return LocalExamRecordMapper.ensureInitialized()
        .encodeJson<LocalExamRecord>(this as LocalExamRecord);
  }

  Map<String, dynamic> toMap() {
    return LocalExamRecordMapper.ensureInitialized().encodeMap<LocalExamRecord>(
      this as LocalExamRecord,
    );
  }

  LocalExamRecordCopyWith<LocalExamRecord, LocalExamRecord, LocalExamRecord>
  get copyWith =>
      _LocalExamRecordCopyWithImpl<LocalExamRecord, LocalExamRecord>(
        this as LocalExamRecord,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return LocalExamRecordMapper.ensureInitialized().stringifyValue(
      this as LocalExamRecord,
    );
  }

  @override
  bool operator ==(Object other) {
    return LocalExamRecordMapper.ensureInitialized().equalsValue(
      this as LocalExamRecord,
      other,
    );
  }

  @override
  int get hashCode {
    return LocalExamRecordMapper.ensureInitialized().hashValue(
      this as LocalExamRecord,
    );
  }
}

extension LocalExamRecordValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LocalExamRecord, $Out> {
  LocalExamRecordCopyWith<$R, LocalExamRecord, $Out> get $asLocalExamRecord =>
      $base.as((v, t, t2) => _LocalExamRecordCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class LocalExamRecordCopyWith<$R, $In extends LocalExamRecord, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? id,
    String? ownerId,
    String? title,
    String? type,
    int? questionCount,
    int? durationMinutes,
    bool? published,
    String? bookletFileId,
    String? scheduleLabel,
    DateTime? opensAt,
    DateTime? closesAt,
    int? negativeMarkNumerator,
    int? negativeMarkDenominator,
    bool? practiceEnabled,
    int? practiceAttemptLimit,
  });
  LocalExamRecordCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _LocalExamRecordCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LocalExamRecord, $Out>
    implements LocalExamRecordCopyWith<$R, LocalExamRecord, $Out> {
  _LocalExamRecordCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LocalExamRecord> $mapper =
      LocalExamRecordMapper.ensureInitialized();
  @override
  $R call({
    String? id,
    String? ownerId,
    String? title,
    String? type,
    int? questionCount,
    int? durationMinutes,
    bool? published,
    Object? bookletFileId = $none,
    Object? scheduleLabel = $none,
    Object? opensAt = $none,
    Object? closesAt = $none,
    int? negativeMarkNumerator,
    int? negativeMarkDenominator,
    bool? practiceEnabled,
    int? practiceAttemptLimit,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (ownerId != null) #ownerId: ownerId,
      if (title != null) #title: title,
      if (type != null) #type: type,
      if (questionCount != null) #questionCount: questionCount,
      if (durationMinutes != null) #durationMinutes: durationMinutes,
      if (published != null) #published: published,
      if (bookletFileId != $none) #bookletFileId: bookletFileId,
      if (scheduleLabel != $none) #scheduleLabel: scheduleLabel,
      if (opensAt != $none) #opensAt: opensAt,
      if (closesAt != $none) #closesAt: closesAt,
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
  LocalExamRecord $make(CopyWithData data) => LocalExamRecord(
    id: data.get(#id, or: $value.id),
    ownerId: data.get(#ownerId, or: $value.ownerId),
    title: data.get(#title, or: $value.title),
    type: data.get(#type, or: $value.type),
    questionCount: data.get(#questionCount, or: $value.questionCount),
    durationMinutes: data.get(#durationMinutes, or: $value.durationMinutes),
    published: data.get(#published, or: $value.published),
    bookletFileId: data.get(#bookletFileId, or: $value.bookletFileId),
    scheduleLabel: data.get(#scheduleLabel, or: $value.scheduleLabel),
    opensAt: data.get(#opensAt, or: $value.opensAt),
    closesAt: data.get(#closesAt, or: $value.closesAt),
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
  LocalExamRecordCopyWith<$R2, LocalExamRecord, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _LocalExamRecordCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class LocalExamRecordsMapper extends ClassMapperBase<LocalExamRecords> {
  LocalExamRecordsMapper._();

  static LocalExamRecordsMapper? _instance;
  static LocalExamRecordsMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = LocalExamRecordsMapper._());
      LocalExamRecordMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'LocalExamRecords';

  static List<LocalExamRecord> _$records(LocalExamRecords v) => v.records;
  static const Field<LocalExamRecords, List<LocalExamRecord>> _f$records =
      Field('records', _$records, opt: true, def: const []);

  @override
  final MappableFields<LocalExamRecords> fields = const {#records: _f$records};

  static LocalExamRecords _instantiate(DecodingData data) {
    return LocalExamRecords(records: data.dec(_f$records));
  }

  @override
  final Function instantiate = _instantiate;

  static LocalExamRecords fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LocalExamRecords>(map);
  }

  static LocalExamRecords fromJson(String json) {
    return ensureInitialized().decodeJson<LocalExamRecords>(json);
  }
}

mixin LocalExamRecordsMappable {
  String toJson() {
    return LocalExamRecordsMapper.ensureInitialized()
        .encodeJson<LocalExamRecords>(this as LocalExamRecords);
  }

  Map<String, dynamic> toMap() {
    return LocalExamRecordsMapper.ensureInitialized()
        .encodeMap<LocalExamRecords>(this as LocalExamRecords);
  }

  LocalExamRecordsCopyWith<LocalExamRecords, LocalExamRecords, LocalExamRecords>
  get copyWith =>
      _LocalExamRecordsCopyWithImpl<LocalExamRecords, LocalExamRecords>(
        this as LocalExamRecords,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return LocalExamRecordsMapper.ensureInitialized().stringifyValue(
      this as LocalExamRecords,
    );
  }

  @override
  bool operator ==(Object other) {
    return LocalExamRecordsMapper.ensureInitialized().equalsValue(
      this as LocalExamRecords,
      other,
    );
  }

  @override
  int get hashCode {
    return LocalExamRecordsMapper.ensureInitialized().hashValue(
      this as LocalExamRecords,
    );
  }
}

extension LocalExamRecordsValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LocalExamRecords, $Out> {
  LocalExamRecordsCopyWith<$R, LocalExamRecords, $Out>
  get $asLocalExamRecords =>
      $base.as((v, t, t2) => _LocalExamRecordsCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class LocalExamRecordsCopyWith<$R, $In extends LocalExamRecords, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    LocalExamRecord,
    LocalExamRecordCopyWith<$R, LocalExamRecord, LocalExamRecord>
  >
  get records;
  $R call({List<LocalExamRecord>? records});
  LocalExamRecordsCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _LocalExamRecordsCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LocalExamRecords, $Out>
    implements LocalExamRecordsCopyWith<$R, LocalExamRecords, $Out> {
  _LocalExamRecordsCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LocalExamRecords> $mapper =
      LocalExamRecordsMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    LocalExamRecord,
    LocalExamRecordCopyWith<$R, LocalExamRecord, LocalExamRecord>
  >
  get records => ListCopyWith(
    $value.records,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(records: v),
  );
  @override
  $R call({List<LocalExamRecord>? records}) =>
      $apply(FieldCopyWithData({if (records != null) #records: records}));
  @override
  LocalExamRecords $make(CopyWithData data) =>
      LocalExamRecords(records: data.get(#records, or: $value.records));

  @override
  LocalExamRecordsCopyWith<$R2, LocalExamRecords, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _LocalExamRecordsCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

