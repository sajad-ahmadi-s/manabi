// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'local_descriptive_repository.dart';

class LocalAnswerImageMapper extends ClassMapperBase<LocalAnswerImage> {
  LocalAnswerImageMapper._();

  static LocalAnswerImageMapper? _instance;
  static LocalAnswerImageMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = LocalAnswerImageMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'LocalAnswerImage';

  static String _$id(LocalAnswerImage v) => v.id;
  static const Field<LocalAnswerImage, String> _f$id = Field('id', _$id);
  static String _$name(LocalAnswerImage v) => v.name;
  static const Field<LocalAnswerImage, String> _f$name = Field('name', _$name);
  static String _$mimeType(LocalAnswerImage v) => v.mimeType;
  static const Field<LocalAnswerImage, String> _f$mimeType = Field(
    'mimeType',
    _$mimeType,
  );
  static int _$sizeBytes(LocalAnswerImage v) => v.sizeBytes;
  static const Field<LocalAnswerImage, int> _f$sizeBytes = Field(
    'sizeBytes',
    _$sizeBytes,
  );
  static String _$content(LocalAnswerImage v) => v.content;
  static const Field<LocalAnswerImage, String> _f$content = Field(
    'content',
    _$content,
  );

  @override
  final MappableFields<LocalAnswerImage> fields = const {
    #id: _f$id,
    #name: _f$name,
    #mimeType: _f$mimeType,
    #sizeBytes: _f$sizeBytes,
    #content: _f$content,
  };

  static LocalAnswerImage _instantiate(DecodingData data) {
    return LocalAnswerImage(
      id: data.dec(_f$id),
      name: data.dec(_f$name),
      mimeType: data.dec(_f$mimeType),
      sizeBytes: data.dec(_f$sizeBytes),
      content: data.dec(_f$content),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static LocalAnswerImage fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LocalAnswerImage>(map);
  }

  static LocalAnswerImage fromJson(String json) {
    return ensureInitialized().decodeJson<LocalAnswerImage>(json);
  }
}

mixin LocalAnswerImageMappable {
  String toJson() {
    return LocalAnswerImageMapper.ensureInitialized()
        .encodeJson<LocalAnswerImage>(this as LocalAnswerImage);
  }

  Map<String, dynamic> toMap() {
    return LocalAnswerImageMapper.ensureInitialized()
        .encodeMap<LocalAnswerImage>(this as LocalAnswerImage);
  }

  LocalAnswerImageCopyWith<LocalAnswerImage, LocalAnswerImage, LocalAnswerImage>
  get copyWith =>
      _LocalAnswerImageCopyWithImpl<LocalAnswerImage, LocalAnswerImage>(
        this as LocalAnswerImage,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return LocalAnswerImageMapper.ensureInitialized().stringifyValue(
      this as LocalAnswerImage,
    );
  }

  @override
  bool operator ==(Object other) {
    return LocalAnswerImageMapper.ensureInitialized().equalsValue(
      this as LocalAnswerImage,
      other,
    );
  }

  @override
  int get hashCode {
    return LocalAnswerImageMapper.ensureInitialized().hashValue(
      this as LocalAnswerImage,
    );
  }
}

extension LocalAnswerImageValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LocalAnswerImage, $Out> {
  LocalAnswerImageCopyWith<$R, LocalAnswerImage, $Out>
  get $asLocalAnswerImage =>
      $base.as((v, t, t2) => _LocalAnswerImageCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class LocalAnswerImageCopyWith<$R, $In extends LocalAnswerImage, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? id,
    String? name,
    String? mimeType,
    int? sizeBytes,
    String? content,
  });
  LocalAnswerImageCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _LocalAnswerImageCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LocalAnswerImage, $Out>
    implements LocalAnswerImageCopyWith<$R, LocalAnswerImage, $Out> {
  _LocalAnswerImageCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LocalAnswerImage> $mapper =
      LocalAnswerImageMapper.ensureInitialized();
  @override
  $R call({
    String? id,
    String? name,
    String? mimeType,
    int? sizeBytes,
    String? content,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (name != null) #name: name,
      if (mimeType != null) #mimeType: mimeType,
      if (sizeBytes != null) #sizeBytes: sizeBytes,
      if (content != null) #content: content,
    }),
  );
  @override
  LocalAnswerImage $make(CopyWithData data) => LocalAnswerImage(
    id: data.get(#id, or: $value.id),
    name: data.get(#name, or: $value.name),
    mimeType: data.get(#mimeType, or: $value.mimeType),
    sizeBytes: data.get(#sizeBytes, or: $value.sizeBytes),
    content: data.get(#content, or: $value.content),
  );

  @override
  LocalAnswerImageCopyWith<$R2, LocalAnswerImage, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _LocalAnswerImageCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class LocalDescriptiveAttemptMapper
    extends ClassMapperBase<LocalDescriptiveAttempt> {
  LocalDescriptiveAttemptMapper._();

  static LocalDescriptiveAttemptMapper? _instance;
  static LocalDescriptiveAttemptMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(
        _instance = LocalDescriptiveAttemptMapper._(),
      );
      LocalAnswerImageMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'LocalDescriptiveAttempt';

  static String _$ownerId(LocalDescriptiveAttempt v) => v.ownerId;
  static const Field<LocalDescriptiveAttempt, String> _f$ownerId = Field(
    'ownerId',
    _$ownerId,
  );
  static String _$examId(LocalDescriptiveAttempt v) => v.examId;
  static const Field<LocalDescriptiveAttempt, String> _f$examId = Field(
    'examId',
    _$examId,
  );
  static List<LocalAnswerImage> _$pages(LocalDescriptiveAttempt v) => v.pages;
  static const Field<LocalDescriptiveAttempt, List<LocalAnswerImage>> _f$pages =
      Field('pages', _$pages);
  static bool _$submitted(LocalDescriptiveAttempt v) => v.submitted;
  static const Field<LocalDescriptiveAttempt, bool> _f$submitted = Field(
    'submitted',
    _$submitted,
  );
  static String? _$attemptId(LocalDescriptiveAttempt v) => v.attemptId;
  static const Field<LocalDescriptiveAttempt, String> _f$attemptId = Field(
    'attemptId',
    _$attemptId,
    opt: true,
  );
  static DateTime? _$deadline(LocalDescriptiveAttempt v) => v.deadline;
  static const Field<LocalDescriptiveAttempt, DateTime> _f$deadline = Field(
    'deadline',
    _$deadline,
    opt: true,
  );
  static DateTime? _$serverTime(LocalDescriptiveAttempt v) => v.serverTime;
  static const Field<LocalDescriptiveAttempt, DateTime> _f$serverTime = Field(
    'serverTime',
    _$serverTime,
    opt: true,
  );
  static bool _$expired(LocalDescriptiveAttempt v) => v.expired;
  static const Field<LocalDescriptiveAttempt, bool> _f$expired = Field(
    'expired',
    _$expired,
    opt: true,
    def: false,
  );

  @override
  final MappableFields<LocalDescriptiveAttempt> fields = const {
    #ownerId: _f$ownerId,
    #examId: _f$examId,
    #pages: _f$pages,
    #submitted: _f$submitted,
    #attemptId: _f$attemptId,
    #deadline: _f$deadline,
    #serverTime: _f$serverTime,
    #expired: _f$expired,
  };

  static LocalDescriptiveAttempt _instantiate(DecodingData data) {
    return LocalDescriptiveAttempt(
      ownerId: data.dec(_f$ownerId),
      examId: data.dec(_f$examId),
      pages: data.dec(_f$pages),
      submitted: data.dec(_f$submitted),
      attemptId: data.dec(_f$attemptId),
      deadline: data.dec(_f$deadline),
      serverTime: data.dec(_f$serverTime),
      expired: data.dec(_f$expired),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static LocalDescriptiveAttempt fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LocalDescriptiveAttempt>(map);
  }

  static LocalDescriptiveAttempt fromJson(String json) {
    return ensureInitialized().decodeJson<LocalDescriptiveAttempt>(json);
  }
}

mixin LocalDescriptiveAttemptMappable {
  String toJson() {
    return LocalDescriptiveAttemptMapper.ensureInitialized()
        .encodeJson<LocalDescriptiveAttempt>(this as LocalDescriptiveAttempt);
  }

  Map<String, dynamic> toMap() {
    return LocalDescriptiveAttemptMapper.ensureInitialized()
        .encodeMap<LocalDescriptiveAttempt>(this as LocalDescriptiveAttempt);
  }

  LocalDescriptiveAttemptCopyWith<
    LocalDescriptiveAttempt,
    LocalDescriptiveAttempt,
    LocalDescriptiveAttempt
  >
  get copyWith =>
      _LocalDescriptiveAttemptCopyWithImpl<
        LocalDescriptiveAttempt,
        LocalDescriptiveAttempt
      >(this as LocalDescriptiveAttempt, $identity, $identity);
  @override
  String toString() {
    return LocalDescriptiveAttemptMapper.ensureInitialized().stringifyValue(
      this as LocalDescriptiveAttempt,
    );
  }

  @override
  bool operator ==(Object other) {
    return LocalDescriptiveAttemptMapper.ensureInitialized().equalsValue(
      this as LocalDescriptiveAttempt,
      other,
    );
  }

  @override
  int get hashCode {
    return LocalDescriptiveAttemptMapper.ensureInitialized().hashValue(
      this as LocalDescriptiveAttempt,
    );
  }
}

extension LocalDescriptiveAttemptValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LocalDescriptiveAttempt, $Out> {
  LocalDescriptiveAttemptCopyWith<$R, LocalDescriptiveAttempt, $Out>
  get $asLocalDescriptiveAttempt => $base.as(
    (v, t, t2) => _LocalDescriptiveAttemptCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class LocalDescriptiveAttemptCopyWith<
  $R,
  $In extends LocalDescriptiveAttempt,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    LocalAnswerImage,
    LocalAnswerImageCopyWith<$R, LocalAnswerImage, LocalAnswerImage>
  >
  get pages;
  $R call({
    String? ownerId,
    String? examId,
    List<LocalAnswerImage>? pages,
    bool? submitted,
    String? attemptId,
    DateTime? deadline,
    DateTime? serverTime,
    bool? expired,
  });
  LocalDescriptiveAttemptCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _LocalDescriptiveAttemptCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LocalDescriptiveAttempt, $Out>
    implements
        LocalDescriptiveAttemptCopyWith<$R, LocalDescriptiveAttempt, $Out> {
  _LocalDescriptiveAttemptCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LocalDescriptiveAttempt> $mapper =
      LocalDescriptiveAttemptMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    LocalAnswerImage,
    LocalAnswerImageCopyWith<$R, LocalAnswerImage, LocalAnswerImage>
  >
  get pages => ListCopyWith(
    $value.pages,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(pages: v),
  );
  @override
  $R call({
    String? ownerId,
    String? examId,
    List<LocalAnswerImage>? pages,
    bool? submitted,
    Object? attemptId = $none,
    Object? deadline = $none,
    Object? serverTime = $none,
    bool? expired,
  }) => $apply(
    FieldCopyWithData({
      if (ownerId != null) #ownerId: ownerId,
      if (examId != null) #examId: examId,
      if (pages != null) #pages: pages,
      if (submitted != null) #submitted: submitted,
      if (attemptId != $none) #attemptId: attemptId,
      if (deadline != $none) #deadline: deadline,
      if (serverTime != $none) #serverTime: serverTime,
      if (expired != null) #expired: expired,
    }),
  );
  @override
  LocalDescriptiveAttempt $make(CopyWithData data) => LocalDescriptiveAttempt(
    ownerId: data.get(#ownerId, or: $value.ownerId),
    examId: data.get(#examId, or: $value.examId),
    pages: data.get(#pages, or: $value.pages),
    submitted: data.get(#submitted, or: $value.submitted),
    attemptId: data.get(#attemptId, or: $value.attemptId),
    deadline: data.get(#deadline, or: $value.deadline),
    serverTime: data.get(#serverTime, or: $value.serverTime),
    expired: data.get(#expired, or: $value.expired),
  );

  @override
  LocalDescriptiveAttemptCopyWith<$R2, LocalDescriptiveAttempt, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _LocalDescriptiveAttemptCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class LocalDescriptiveAttemptsMapper
    extends ClassMapperBase<LocalDescriptiveAttempts> {
  LocalDescriptiveAttemptsMapper._();

  static LocalDescriptiveAttemptsMapper? _instance;
  static LocalDescriptiveAttemptsMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(
        _instance = LocalDescriptiveAttemptsMapper._(),
      );
      LocalDescriptiveAttemptMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'LocalDescriptiveAttempts';

  static List<LocalDescriptiveAttempt> _$attempts(LocalDescriptiveAttempts v) =>
      v.attempts;
  static const Field<LocalDescriptiveAttempts, List<LocalDescriptiveAttempt>>
  _f$attempts = Field('attempts', _$attempts, opt: true, def: const []);

  @override
  final MappableFields<LocalDescriptiveAttempts> fields = const {
    #attempts: _f$attempts,
  };

  static LocalDescriptiveAttempts _instantiate(DecodingData data) {
    return LocalDescriptiveAttempts(attempts: data.dec(_f$attempts));
  }

  @override
  final Function instantiate = _instantiate;

  static LocalDescriptiveAttempts fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<LocalDescriptiveAttempts>(map);
  }

  static LocalDescriptiveAttempts fromJson(String json) {
    return ensureInitialized().decodeJson<LocalDescriptiveAttempts>(json);
  }
}

mixin LocalDescriptiveAttemptsMappable {
  String toJson() {
    return LocalDescriptiveAttemptsMapper.ensureInitialized()
        .encodeJson<LocalDescriptiveAttempts>(this as LocalDescriptiveAttempts);
  }

  Map<String, dynamic> toMap() {
    return LocalDescriptiveAttemptsMapper.ensureInitialized()
        .encodeMap<LocalDescriptiveAttempts>(this as LocalDescriptiveAttempts);
  }

  LocalDescriptiveAttemptsCopyWith<
    LocalDescriptiveAttempts,
    LocalDescriptiveAttempts,
    LocalDescriptiveAttempts
  >
  get copyWith =>
      _LocalDescriptiveAttemptsCopyWithImpl<
        LocalDescriptiveAttempts,
        LocalDescriptiveAttempts
      >(this as LocalDescriptiveAttempts, $identity, $identity);
  @override
  String toString() {
    return LocalDescriptiveAttemptsMapper.ensureInitialized().stringifyValue(
      this as LocalDescriptiveAttempts,
    );
  }

  @override
  bool operator ==(Object other) {
    return LocalDescriptiveAttemptsMapper.ensureInitialized().equalsValue(
      this as LocalDescriptiveAttempts,
      other,
    );
  }

  @override
  int get hashCode {
    return LocalDescriptiveAttemptsMapper.ensureInitialized().hashValue(
      this as LocalDescriptiveAttempts,
    );
  }
}

extension LocalDescriptiveAttemptsValueCopy<$R, $Out>
    on ObjectCopyWith<$R, LocalDescriptiveAttempts, $Out> {
  LocalDescriptiveAttemptsCopyWith<$R, LocalDescriptiveAttempts, $Out>
  get $asLocalDescriptiveAttempts => $base.as(
    (v, t, t2) => _LocalDescriptiveAttemptsCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class LocalDescriptiveAttemptsCopyWith<
  $R,
  $In extends LocalDescriptiveAttempts,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    LocalDescriptiveAttempt,
    LocalDescriptiveAttemptCopyWith<
      $R,
      LocalDescriptiveAttempt,
      LocalDescriptiveAttempt
    >
  >
  get attempts;
  $R call({List<LocalDescriptiveAttempt>? attempts});
  LocalDescriptiveAttemptsCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _LocalDescriptiveAttemptsCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, LocalDescriptiveAttempts, $Out>
    implements
        LocalDescriptiveAttemptsCopyWith<$R, LocalDescriptiveAttempts, $Out> {
  _LocalDescriptiveAttemptsCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<LocalDescriptiveAttempts> $mapper =
      LocalDescriptiveAttemptsMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    LocalDescriptiveAttempt,
    LocalDescriptiveAttemptCopyWith<
      $R,
      LocalDescriptiveAttempt,
      LocalDescriptiveAttempt
    >
  >
  get attempts => ListCopyWith(
    $value.attempts,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(attempts: v),
  );
  @override
  $R call({List<LocalDescriptiveAttempt>? attempts}) =>
      $apply(FieldCopyWithData({if (attempts != null) #attempts: attempts}));
  @override
  LocalDescriptiveAttempts $make(CopyWithData data) => LocalDescriptiveAttempts(
    attempts: data.get(#attempts, or: $value.attempts),
  );

  @override
  LocalDescriptiveAttemptsCopyWith<$R2, LocalDescriptiveAttempts, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _LocalDescriptiveAttemptsCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

