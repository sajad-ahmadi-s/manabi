// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'local_answer_key.dart';

class LocalAnswerKeyMapper extends ClassMapperBase<LocalAnswerKey> {
  LocalAnswerKeyMapper._();

  static LocalAnswerKeyMapper? _instance;
  static LocalAnswerKeyMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = LocalAnswerKeyMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'LocalAnswerKey';

  static String _$ownerId(LocalAnswerKey v) => v.ownerId;
  static const Field<LocalAnswerKey, String> _f$ownerId = Field(
    'ownerId',
    _$ownerId,
  );
  static String _$examId(LocalAnswerKey v) => v.examId;
  static const Field<LocalAnswerKey, String> _f$examId = Field(
    'examId',
    _$examId,
  );
  static Map<String, int> _$answers(LocalAnswerKey v) => v.answers;
  static const Field<LocalAnswerKey, Map<String, int>> _f$answers = Field(
    'answers',
    _$answers,
  );

  @override
  final MappableFields<LocalAnswerKey> fields = const {
    #ownerId: _f$ownerId,
    #examId: _f$examId,
    #answers: _f$answers,
  };

  static LocalAnswerKey _instantiate(DecodingData data) {
    return LocalAnswerKey(
      ownerId: data.dec(_f$ownerId),
      examId: data.dec(_f$examId),
      answers: data.dec(_f$answers),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static LocalAnswerKey fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LocalAnswerKey>(map);
  }

  static LocalAnswerKey fromJson(String json) {
    return ensureInitialized().decodeJson<LocalAnswerKey>(json);
  }
}

mixin LocalAnswerKeyMappable {
  String toJson() {
    return LocalAnswerKeyMapper.ensureInitialized().encodeJson<LocalAnswerKey>(
      this as LocalAnswerKey,
    );
  }

  Map<String, dynamic> toMap() {
    return LocalAnswerKeyMapper.ensureInitialized().encodeMap<LocalAnswerKey>(
      this as LocalAnswerKey,
    );
  }

  LocalAnswerKeyCopyWith<LocalAnswerKey, LocalAnswerKey, LocalAnswerKey>
  get copyWith => _LocalAnswerKeyCopyWithImpl<LocalAnswerKey, LocalAnswerKey>(
    this as LocalAnswerKey,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return LocalAnswerKeyMapper.ensureInitialized().stringifyValue(
      this as LocalAnswerKey,
    );
  }

  @override
  bool operator ==(Object other) {
    return LocalAnswerKeyMapper.ensureInitialized().equalsValue(
      this as LocalAnswerKey,
      other,
    );
  }

  @override
  int get hashCode {
    return LocalAnswerKeyMapper.ensureInitialized().hashValue(
      this as LocalAnswerKey,
    );
  }
}

extension LocalAnswerKeyValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LocalAnswerKey, $Out> {
  LocalAnswerKeyCopyWith<$R, LocalAnswerKey, $Out> get $asLocalAnswerKey =>
      $base.as((v, t, t2) => _LocalAnswerKeyCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class LocalAnswerKeyCopyWith<$R, $In extends LocalAnswerKey, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  MapCopyWith<$R, String, int, ObjectCopyWith<$R, int, int>> get answers;
  $R call({String? ownerId, String? examId, Map<String, int>? answers});
  LocalAnswerKeyCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _LocalAnswerKeyCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LocalAnswerKey, $Out>
    implements LocalAnswerKeyCopyWith<$R, LocalAnswerKey, $Out> {
  _LocalAnswerKeyCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LocalAnswerKey> $mapper =
      LocalAnswerKeyMapper.ensureInitialized();
  @override
  MapCopyWith<$R, String, int, ObjectCopyWith<$R, int, int>> get answers =>
      MapCopyWith(
        $value.answers,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(answers: v),
      );
  @override
  $R call({String? ownerId, String? examId, Map<String, int>? answers}) =>
      $apply(
        FieldCopyWithData({
          if (ownerId != null) #ownerId: ownerId,
          if (examId != null) #examId: examId,
          if (answers != null) #answers: answers,
        }),
      );
  @override
  LocalAnswerKey $make(CopyWithData data) => LocalAnswerKey(
    ownerId: data.get(#ownerId, or: $value.ownerId),
    examId: data.get(#examId, or: $value.examId),
    answers: data.get(#answers, or: $value.answers),
  );

  @override
  LocalAnswerKeyCopyWith<$R2, LocalAnswerKey, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _LocalAnswerKeyCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class LocalAnswerKeysMapper extends ClassMapperBase<LocalAnswerKeys> {
  LocalAnswerKeysMapper._();

  static LocalAnswerKeysMapper? _instance;
  static LocalAnswerKeysMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = LocalAnswerKeysMapper._());
      LocalAnswerKeyMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'LocalAnswerKeys';

  static List<LocalAnswerKey> _$keys(LocalAnswerKeys v) => v.keys;
  static const Field<LocalAnswerKeys, List<LocalAnswerKey>> _f$keys = Field(
    'keys',
    _$keys,
    opt: true,
    def: const [],
  );

  @override
  final MappableFields<LocalAnswerKeys> fields = const {#keys: _f$keys};

  static LocalAnswerKeys _instantiate(DecodingData data) {
    return LocalAnswerKeys(keys: data.dec(_f$keys));
  }

  @override
  final Function instantiate = _instantiate;

  static LocalAnswerKeys fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LocalAnswerKeys>(map);
  }

  static LocalAnswerKeys fromJson(String json) {
    return ensureInitialized().decodeJson<LocalAnswerKeys>(json);
  }
}

mixin LocalAnswerKeysMappable {
  String toJson() {
    return LocalAnswerKeysMapper.ensureInitialized()
        .encodeJson<LocalAnswerKeys>(this as LocalAnswerKeys);
  }

  Map<String, dynamic> toMap() {
    return LocalAnswerKeysMapper.ensureInitialized().encodeMap<LocalAnswerKeys>(
      this as LocalAnswerKeys,
    );
  }

  LocalAnswerKeysCopyWith<LocalAnswerKeys, LocalAnswerKeys, LocalAnswerKeys>
  get copyWith =>
      _LocalAnswerKeysCopyWithImpl<LocalAnswerKeys, LocalAnswerKeys>(
        this as LocalAnswerKeys,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return LocalAnswerKeysMapper.ensureInitialized().stringifyValue(
      this as LocalAnswerKeys,
    );
  }

  @override
  bool operator ==(Object other) {
    return LocalAnswerKeysMapper.ensureInitialized().equalsValue(
      this as LocalAnswerKeys,
      other,
    );
  }

  @override
  int get hashCode {
    return LocalAnswerKeysMapper.ensureInitialized().hashValue(
      this as LocalAnswerKeys,
    );
  }
}

extension LocalAnswerKeysValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LocalAnswerKeys, $Out> {
  LocalAnswerKeysCopyWith<$R, LocalAnswerKeys, $Out> get $asLocalAnswerKeys =>
      $base.as((v, t, t2) => _LocalAnswerKeysCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class LocalAnswerKeysCopyWith<$R, $In extends LocalAnswerKeys, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    LocalAnswerKey,
    LocalAnswerKeyCopyWith<$R, LocalAnswerKey, LocalAnswerKey>
  >
  get keys;
  $R call({List<LocalAnswerKey>? keys});
  LocalAnswerKeysCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _LocalAnswerKeysCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LocalAnswerKeys, $Out>
    implements LocalAnswerKeysCopyWith<$R, LocalAnswerKeys, $Out> {
  _LocalAnswerKeysCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LocalAnswerKeys> $mapper =
      LocalAnswerKeysMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    LocalAnswerKey,
    LocalAnswerKeyCopyWith<$R, LocalAnswerKey, LocalAnswerKey>
  >
  get keys => ListCopyWith(
    $value.keys,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(keys: v),
  );
  @override
  $R call({List<LocalAnswerKey>? keys}) =>
      $apply(FieldCopyWithData({if (keys != null) #keys: keys}));
  @override
  LocalAnswerKeys $make(CopyWithData data) =>
      LocalAnswerKeys(keys: data.get(#keys, or: $value.keys));

  @override
  LocalAnswerKeysCopyWith<$R2, LocalAnswerKeys, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _LocalAnswerKeysCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

